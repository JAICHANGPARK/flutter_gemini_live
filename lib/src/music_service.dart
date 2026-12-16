// ignore_for_file: avoid_print, deprecated_member_use_from_same_package

import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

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
@Deprecated('Live music generation is no longer supported.')
class LiveMusicSession {
  final WebSocketChannel _channel;
  final void Function(String message)? _logger;
  final StreamController<LiveMusicServerMessage> _messageController =
      StreamController<LiveMusicServerMessage>.broadcast(sync: true);

  /// The setup confirmation message received from the server, if any.
  LiveMusicServerSetupComplete? setupComplete;

  /// Broadcast stream of all [LiveMusicServerMessage] events received on this session.
  Stream<LiveMusicServerMessage> get messages => _messageController.stream;

  /// Creates a [LiveMusicSession] wrapping [channel].
  LiveMusicSession(
    this._channel, {
    void Function(String message)? logger,
  }) : _logger = logger;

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
    if (!_messageController.isClosed) {
      await _messageController.close();
    }
    await _channel.sink.close();
  }
}

// ============================================================================
// Live Music Service
// ============================================================================

/// Service for connecting to Gemini Realtime Music generation (Lyria Live).
@Deprecated('Live music generation is no longer supported.')
class LiveMusicService {
  /// Error message thrown when attempting to connect to the discontinued
  /// Lyria Live Music WebSocket endpoint.
  static const String unsupportedErrorMessage =
      'Live music generation is no longer supported. See '
      'https://aistudio.google.com/docs/deprecations#lyria-preview-models '
      'for more details.';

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
  }) : apiVersion = httpOptions?.apiVersion ?? apiVersion ?? 'v1alpha';

  /// Live music generation is no longer supported.
  ///
  /// Always throws [UnsupportedError] with [unsupportedErrorMessage].
  @Deprecated('Live music generation is no longer supported.')
  Future<LiveMusicSession> connect(LiveMusicConnectParameters params) async {
    throw UnsupportedError(unsupportedErrorMessage);
  }
}
