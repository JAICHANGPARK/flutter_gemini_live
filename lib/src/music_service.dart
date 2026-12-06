// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import './platform/runtime_info_stub.dart'
    if (dart.library.io) './platform/runtime_info_io.dart'
    if (dart.library.html) './platform/runtime_info_web.dart'
    as runtime_info;
import './platform/web_socket_service_stub.dart'
    if (dart.library.io) './platform/web_socket_service_io.dart'
    if (dart.library.html) './platform/web_socket_service_web.dart'
    as ws_connector;
import 'client/api_client.dart';
import 'live_service.dart';
import 'model/models.dart';

// ============================================================================
// Live Music Callbacks
// ============================================================================

/// Callbacks for Realtime Music (Lyria Live) events.
class LiveMusicCallbacks {
  /// Called when the WebSocket connection is established.
  final void Function()? onOpen;

  /// Called when a message is received from the server.
  final void Function(LiveMusicServerMessage message)? onMessage;

  /// Called when a connection or decoding error occurs.
  final void Function(Object error, StackTrace stackTrace)? onError;

  /// Called when the WebSocket connection closes.
  final void Function(int? closeCode, String? closeReason)? onClose;

  /// Creates a container of callbacks for Realtime Music events.
  LiveMusicCallbacks({
    this.onOpen,
    this.onMessage,
    this.onError,
    this.onClose,
  });
}

// ============================================================================
// Live Music Connect Parameters
// ============================================================================

/// Parameters for establishing a Realtime Music generation session.
class LiveMusicConnectParameters {
  /// The model resource name. Defaults to [LiveMusicModels.lyriaRealtimeExp].
  final String model;

  /// Event callbacks.
  final LiveMusicCallbacks callbacks;

  /// Creates parameters for connecting to the Realtime Music service.
  LiveMusicConnectParameters({
    this.model = LiveMusicModels.lyriaRealtimeExp,
    required this.callbacks,
  });
}

// ============================================================================
// Live Music Session
// ============================================================================

/// Represents an active Realtime Music generation session via WebSocket.
class LiveMusicSession {
  final WebSocketChannel _channel;
  final void Function(String message)? _logger;
  final StreamController<LiveMusicServerMessage> _messageController =
      StreamController<LiveMusicServerMessage>.broadcast(sync: true);

  StreamSubscription? _subscription;

  /// The setup confirmation message received from the server, if any.
  LiveMusicServerSetupComplete? setupComplete;

  /// Broadcast stream of all [LiveMusicServerMessage] events received on this session.
  Stream<LiveMusicServerMessage> get messages => _messageController.stream;

  LiveMusicSession._(
    this._channel, {
    void Function(String message)? logger,
  }) : _logger = logger;

  void _emitServerMessage(LiveMusicServerMessage message) {
    if (!_messageController.isClosed) {
      _messageController.add(message);
    }
  }

  void _emitError(Object error, StackTrace stackTrace) {
    if (!_messageController.isClosed) {
      _messageController.addError(error, stackTrace);
    }
  }

  Future<void> _closeMessageController() async {
    if (!_messageController.isClosed) {
      await _messageController.close();
    }
  }

  /// Receives music server messages as an async stream.
  ///
  /// Mirrors `AsyncMusicSession.receive()` in the upstream Python SDK.
  Stream<LiveMusicServerMessage> receive() => _messageController.stream;

  /// Sets or updates the weighted text prompts to steer music generation.
  ///
  /// Accepts a `List<WeightedPrompt>`, a
  /// [LiveMusicSetWeightedPromptsParameters] instance, or a
  /// `Map<String, dynamic>` (matching both the JS and Python reference SDKs).
  /// At least one prompt is required. The server automatically normalizes
  /// weights across prompts.
  void setWeightedPrompts(Object promptsOrParams) {
    final List<WeightedPrompt> resolved;
    if (promptsOrParams is List<WeightedPrompt>) {
      resolved = promptsOrParams;
    } else if (promptsOrParams is LiveMusicSetWeightedPromptsParameters) {
      resolved = promptsOrParams.weightedPrompts;
    } else if (promptsOrParams is Map<String, dynamic>) {
      resolved = LiveMusicSetWeightedPromptsParameters.fromJson(
        promptsOrParams,
      ).weightedPrompts;
    } else {
      throw ArgumentError.value(
        promptsOrParams,
        'promptsOrParams',
        'Must be a List<WeightedPrompt>, LiveMusicSetWeightedPromptsParameters, or Map<String, dynamic>.',
      );
    }
    if (resolved.isEmpty) {
      throw ArgumentError(
        'Weighted prompts must be set and contain at least one entry.',
      );
    }
    _send(
      LiveMusicClientMessage(
        clientContent: LiveMusicClientContent(weightedPrompts: resolved),
      ),
    );
  }

  /// Sets or updates the music generation configuration (BPM, scale, variance, etc.).
  ///
  /// Accepts either a [LiveMusicGenerationConfig], a
  /// [LiveMusicSetConfigParameters] instance, or `null` (which resets the
  /// configuration to server defaults).
  void setMusicGenerationConfig([Object? config]) {
    final LiveMusicGenerationConfig resolved;
    if (config == null) {
      resolved = LiveMusicGenerationConfig();
    } else if (config is LiveMusicGenerationConfig) {
      resolved = config;
    } else if (config is LiveMusicSetConfigParameters) {
      resolved = config.musicGenerationConfig ?? LiveMusicGenerationConfig();
    } else if (config is Map<String, dynamic>) {
      if (config.containsKey('musicGenerationConfig') ||
          config.containsKey('music_generation_config')) {
        resolved =
            LiveMusicSetConfigParameters.fromJson(
              config,
            ).musicGenerationConfig ??
            LiveMusicGenerationConfig();
      } else {
        resolved = LiveMusicGenerationConfig.fromJson(config);
      }
    } else {
      throw ArgumentError.value(
        config,
        'config',
        'Must be a LiveMusicGenerationConfig, LiveMusicSetConfigParameters, Map<String, dynamic>, or null.',
      );
    }
    _send(
      LiveMusicClientMessage(
        musicGenerationConfig: resolved,
      ),
    );
  }

  /// Sends a playback control signal to the model.
  void sendPlaybackControl(LiveMusicPlaybackControl control) {
    _send(
      LiveMusicClientMessage(
        playbackControl: control,
      ),
    );
  }

  /// Starts or resumes the music stream from the current position.
  void play() => sendPlaybackControl(LiveMusicPlaybackControl.PLAY);

  /// Temporarily halts the music stream. Use [play] to resume.
  void pause() => sendPlaybackControl(LiveMusicPlaybackControl.PAUSE);

  /// Stops the music stream and resets generation state, retaining current prompts and config.
  void stop() => sendPlaybackControl(LiveMusicPlaybackControl.STOP);

  /// Resets the context of the music generation without stopping playback.
  void resetContext() =>
      sendPlaybackControl(LiveMusicPlaybackControl.RESET_CONTEXT);

  void _send(LiveMusicClientMessage message) {
    final jsonStr = jsonEncode(message.toJson());
    _logger?.call('LiveMusic -> $jsonStr');
    _channel.sink.add(jsonStr);
  }

  /// Terminates the music generation WebSocket session.
  Future<void> close() async {
    await _closeMessageController();
    await _subscription?.cancel();
    await _channel.sink.close();
  }
}

// ============================================================================
// Live Music Service
// ============================================================================

/// Service for connecting to Gemini Realtime Music generation (Lyria Live).
class LiveMusicService {
  static const _sdkVersion = '3.7.0';

  /// The Gemini API key used for authentication.
  final String apiKey;

  /// The Gemini API version string (e.g. 'v1alpha').
  final String apiVersion;

  /// Optional HTTP and WebSocket transport options (`baseUrl`, `apiVersion`,
  /// `headers`) forwarded to the music WebSocket handshake.
  final HttpOptions? httpOptions;

  /// Optional bearer token and quota project credentials resolved per connection.
  final GenAICredentials? credentials;

  /// Optional logging sink for debugging WebSocket messages.
  final void Function(String message)? logger;
  final WebSocketConnector _connector;
  final Duration _setupTimeout;
  final String Function() _dartVersionProvider;

  /// Creates a Realtime Music service client.
  LiveMusicService({
    required this.apiKey,
    String? apiVersion,
    this.httpOptions,
    this.credentials,
    this.logger,
    WebSocketConnector? connector,
    Duration setupTimeout = const Duration(seconds: 10),
    String Function()? dartVersionProvider,
  }) : apiVersion = httpOptions?.apiVersion ?? apiVersion ?? 'v1alpha',
       _connector = connector ?? ws_connector.connect,
       _setupTimeout = setupTimeout,
       _dartVersionProvider = dartVersionProvider ?? runtime_info.dartVersion;

  void _handleWebSocketData(
    dynamic data,
    LiveMusicCallbacks callbacks, {
    void Function(LiveMusicServerMessage message)? onMessage,
  }) {
    String jsonData;
    if (data is String) {
      jsonData = data;
    } else if (data is List<int>) {
      jsonData = utf8.decode(data);
    } else {
      callbacks.onError?.call(
        Exception('Received unexpected data type: ${data.runtimeType}'),
        StackTrace.current,
      );
      return;
    }

    try {
      final json = jsonDecode(jsonData) as Map<String, dynamic>;
      logger?.call('LiveMusic <- $jsonData');
      final message = LiveMusicServerMessage.fromJson(json);
      final dispatch = onMessage ?? callbacks.onMessage; // coverage:ignore-line
      dispatch?.call(message);
    } catch (e, st) {
      logger?.call('LiveMusic parse error: $e');
      callbacks.onError?.call(e, st);
    }
  }

  /// Establishes a WebSocket connection to the Realtime Music service.
  Future<LiveMusicSession> connect(LiveMusicConnectParameters params) async {
    final wsBaseUrl = LiveService.buildWebSocketBaseUrl(
      apiKey: apiKey,
      clientHttpOptions: httpOptions,
    );

    final Uri websocketUri;
    if (apiKey.isEmpty && httpOptions?.baseUrl != null) {
      websocketUri = Uri.parse(wsBaseUrl);
    } else {
      final baseUri = Uri.parse(wsBaseUrl);
      final basePath = baseUri.path.endsWith('/')
          ? baseUri.path.substring(0, baseUri.path.length - 1)
          : baseUri.path;
      websocketUri = baseUri.replace(
        path:
            '$basePath/ws/google.ai.generativelanguage.$apiVersion.GenerativeService.BidiGenerateMusic',
        queryParameters: {
          ...baseUri.queryParameters,
          if (apiKey.isNotEmpty) 'key': apiKey,
        },
      );
    }

    final userAgent =
        'google-genai-sdk/$_sdkVersion dart/${_dartVersionProvider()}';
    logger?.call('🔌 Connecting to LiveMusic WebSocket at $websocketUri');

    try {
      final callerHeaders = httpOptions?.headers != null
          ? Map<String, String>.from(httpOptions!.headers!)
          : null;
      if (callerHeaders != null) {
        ApiClient.collapseHeaderCaseVariants(callerHeaders, 'user-agent');
        ApiClient.collapseHeaderCaseVariants(
          callerHeaders,
          'x-goog-api-client',
        );
      }
      final headers = <String, dynamic>{
        'Content-Type': 'application/json',
        if (apiKey.isNotEmpty) 'x-goog-api-key': apiKey,
        'x-goog-api-client': userAgent,
        'user-agent': userAgent,
        ...?callerHeaders,
      };
      if (credentials != null) {
        final bearerToken = await credentials!.resolveToken();
        if (bearerToken != null &&
            bearerToken.isNotEmpty &&
            !headers.containsKey('Authorization')) {
          headers['Authorization'] = 'Bearer $bearerToken';
        }
        final quotaProject = credentials!.quotaProjectId;
        if (quotaProject != null &&
            quotaProject.isNotEmpty &&
            !headers.containsKey('x-goog-user-project')) {
          headers['x-goog-user-project'] = quotaProject;
        }
      }

      final channel = await _connector(websocketUri, headers);
      final session = LiveMusicSession._(channel, logger: logger);
      final setupCompleter = Completer<void>();

      var sessionResolved = false;
      final messageQueue = <LiveMusicServerMessage>[];

      session._subscription = channel.stream.listen(
        (data) {
          _handleWebSocketData(
            data,
            params.callbacks,
            onMessage: (message) {
              if (message.setupComplete != null &&
                  session.setupComplete == null) {
                session.setupComplete = message.setupComplete;
                if (!setupCompleter.isCompleted) {
                  setupCompleter.complete();
                }
              }
              if (sessionResolved) {
                session._emitServerMessage(message);
                params.callbacks.onMessage?.call(message);
              } else {
                messageQueue.add(message);
              }
            },
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          logger?.call('LiveMusic WebSocket Error: $error');
          try {
            session._emitError(error, stackTrace);
            params.callbacks.onError?.call(error, stackTrace);
          } finally {
            if (!setupCompleter.isCompleted) {
              setupCompleter.completeError(error, stackTrace);
            }
          }
        },
        onDone: () {
          logger?.call(
            'LiveMusic WebSocket closed: code=${channel.closeCode} reason=${channel.closeReason}',
          );
          try {
            unawaited(session._closeMessageController());
            params.callbacks.onClose?.call(
              channel.closeCode,
              channel.closeReason,
            );
          } finally {
            if (!setupCompleter.isCompleted) {
              final code = channel.closeCode ?? 1006;
              final reason =
                  (channel.closeReason != null &&
                      channel.closeReason!.isNotEmpty)
                  ? channel.closeReason!
                  : 'Abnormal closure.';
              setupCompleter.completeError(
                StateError(
                  'Live connection closed before setup completed (code $code): $reason',
                ),
              );
            }
          }
        },
        cancelOnError: false,
      );

      params.callbacks.onOpen?.call();

      final modelName = LiveService.normalizeModelName(params.model);

      final setupMessage = LiveMusicClientMessage(
        setup: LiveMusicClientSetup(model: modelName),
      );
      session._send(setupMessage);

      try {
        await setupCompleter.future.timeout(
          _setupTimeout,
          onTimeout: () {
            throw TimeoutException(
              'Timeout waiting for setupComplete message from Live Music server.',
            );
          },
        );
      } catch (e) {
        unawaited(session.close());
        rethrow;
      }

      sessionResolved = true;
      for (final msg in messageQueue) {
        session._emitServerMessage(msg);
        params.callbacks.onMessage?.call(msg);
      }
      messageQueue.clear();

      return session;
    } catch (e, st) {
      params.callbacks.onError?.call(e, st);
      rethrow;
    }
  }
}
