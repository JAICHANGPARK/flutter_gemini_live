// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import './platform/web_socket_service_stub.dart'
    if (dart.library.io) './platform/web_socket_service_io.dart'
    if (dart.library.html) './platform/web_socket_service_web.dart'
    as ws_connector;
import 'auth_tokens_service.dart';
import 'client/api_client.dart';
import 'live_service.dart';
import 'model/models.dart';

/// Exception thrown when a Live Interactions WebSocket connection or frame fails.
class ApiWebSocketError implements Exception {
  /// Human-readable description of the WebSocket failure.
  final String message;

  /// WebSocket close code when the connection closed with a close frame or
  /// abnormal closure.
  final int? closeCode;

  /// HTTP status code when the WebSocket upgrade handshake or auth setup failed.
  final int? httpStatus;

  /// Sanitized upstream server error code, when reported.
  final String? serverCode;

  /// Creates an [ApiWebSocketError].
  ApiWebSocketError({
    this.message = 'WebSocket connection error.',
    this.closeCode,
    this.httpStatus,
    this.serverCode,
  });

  @override
  String toString() {
    final details = <String>[
      if (closeCode != null) 'closeCode: $closeCode',
      if (httpStatus != null) 'httpStatus: $httpStatus',
      if (serverCode != null) 'serverCode: $serverCode',
    ];
    if (details.isEmpty) {
      return 'ApiWebSocketError: $message';
    }
    return 'ApiWebSocketError(${details.join(', ')}): $message';
  }
}

/// FIFO async event queue with buffered-first draining before errors or EOF.
class _AsyncEventQueue<T> {
  final Queue<T> _values = Queue<T>();
  final Queue<Completer<T?>> _readers = Queue<Completer<T?>>();
  bool _ended = false;
  ApiWebSocketError? _failure;

  void push(T value) {
    if (_ended || _failure != null) return;
    if (_readers.isNotEmpty) {
      _readers.removeFirst().complete(value);
    } else {
      _values.addLast(value);
    }
  }

  void end({bool clearBuffered = false}) {
    if (_failure != null) return;
    if (clearBuffered) {
      _values.clear();
    }
    if (_ended) return;
    _ended = true;
    while (_readers.isNotEmpty) {
      _readers.removeFirst().complete(null);
    }
  }

  void fail(ApiWebSocketError error) {
    if (_ended || _failure != null) return;
    _failure = error;
    while (_readers.isNotEmpty) {
      _readers.removeFirst().completeError(error);
    }
  }

  Future<T?> next() {
    if (_values.isNotEmpty) {
      return Future<T?>.value(_values.removeFirst());
    }
    if (_failure != null) {
      return Future<T?>.error(_failure!);
    }
    if (_ended) {
      return Future<T?>.value(null);
    }
    final completer = Completer<T?>();
    _readers.addLast(completer);
    return completer.future;
  }
}

/// Active WebSocket connection to a Live Interaction session.
///
/// Mirrors `InteractionWebSocketConnection` in `@google/genai` and
/// `google-genai`.
class InteractionWebSocketConnection {
  /// Identifier of the connected interaction.
  final String id;

  final void Function(String message)? _logger;
  final _AsyncEventQueue<Map<String, dynamic>> _queue =
      _AsyncEventQueue<Map<String, dynamic>>();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  bool _detached = false;
  bool _terminal = false;
  bool _reconnectionRequested = false;
  bool _receiving = false;
  ApiWebSocketError? _connectionError;

  InteractionWebSocketConnection._(
    this.id, {
    void Function(String message)? logger,
  }) : _logger = logger;

  /// Creates an [InteractionWebSocketConnection] attached to [channel] for
  /// deterministic unit testing.
  factory InteractionWebSocketConnection.forTesting(
    String id,
    WebSocketChannel channel, {
    void Function(String message)? logger,
  }) {
    final connection = InteractionWebSocketConnection._(id, logger: logger);
    connection._attach(channel);
    return connection;
  }

  /// Whether the interaction has reached a terminal state.
  bool get isTerminal => _terminal;

  /// Whether this connection has been locally detached.
  bool get isDetached => _detached;

  /// Whether the server has requested reconnection via
  /// `interaction.requires_reconnection`.
  bool get isReconnectionRequested => _reconnectionRequested;

  /// The terminal transport or protocol error, if any.
  ApiWebSocketError? get connectionError => _connectionError;

  void _attach(WebSocketChannel channel) {
    _channel = channel;
    _subscription = channel.stream.listen(
      handleMessage,
      onError: (Object error, StackTrace stackTrace) {
        _logger?.call('LiveInteractions WebSocket error: $error');
        handleTransportError();
      },
      onDone: () {
        _logger?.call(
          'LiveInteractions WebSocket closed (code: ${channel.closeCode}, reason: ${channel.closeReason})',
        );
        handleClose(channel.closeCode);
      },
      cancelOnError: false,
    );
  }

  void _closeSocket() {
    final channel = _channel;
    final sub = _subscription;
    _channel = null;
    _subscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    if (channel != null) {
      try {
        unawaited(channel.sink.close());
      } catch (_) {
        // Transport teardown failures are not actionable.
      }
    }
  }

  void _markTerminal() {
    _terminal = true;
    _queue.end();
  }

  void _finishTerminal() {
    _markTerminal();
    _closeSocket();
  }

  void _failProtocol(String message) {
    final error = ApiWebSocketError(message: message);
    _connectionError = error;
    _queue.fail(error);
    unawaited(detach());
  }

  List<dynamic>? _decodeFrameEvents(dynamic data) {
    final String text;
    if (data is String) {
      text = data;
    } else if (data is List<int>) {
      try {
        text = utf8.decode(data);
      } on FormatException {
        _failProtocol(
          'Live interaction server frames must contain UTF-8 JSON text.',
        );
        return null;
      }
    } else {
      _failProtocol(
        'Live interaction server frames must contain UTF-8 JSON text.',
      );
      return null;
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      _failProtocol(
        'Live interaction server frames must contain valid JSON.',
      );
      return null;
    }

    if (decoded is Map && decoded['events'] is List) {
      return decoded['events'] as List<dynamic>;
    }
    return <dynamic>[decoded];
  }

  /// Processes a raw incoming WebSocket frame from the server.
  void handleMessage(dynamic data) {
    if (_detached || _terminal || _connectionError != null) return;
    final candidates = _decodeFrameEvents(data);
    if (candidates == null) return;

    for (final candidate in candidates) {
      if (candidate is! Map) {
        _failProtocol(
          'Live interaction server events must have an event_type.',
        );
        return;
      }
      final event = Map<String, dynamic>.from(candidate);
      final eventType = event['event_type'];
      if (eventType is! String || eventType.isEmpty) {
        _failProtocol(
          'Live interaction server events must have an event_type.',
        );
        return;
      }
      if (eventType == LiveInteractionEventTypes.interactionRequiresReconnection) {
        _reconnectionRequested = true;
      }
      _queue.push(event);
      if (LiveInteractionEventTypes.isTerminalServerEvent(eventType)) {
        _finishTerminal();
        return;
      }
    }
  }

  /// Handles a mid-stream WebSocket transport error.
  void handleTransportError() {
    if (_detached || _terminal || _connectionError != null) return;
    final error = ApiWebSocketError(
      message: 'The live interaction connection closed with code 1006.',
      closeCode: 1006,
    );
    _connectionError = error;
    _queue.fail(error);
    _closeSocket();
  }

  /// Handles WebSocket close events, distinguishing clean server-requested
  /// reconnection closes (`code == 1000` after `interaction.requires_reconnection`)
  /// from unexpected closures.
  void handleClose([int? closeCode]) {
    final code = closeCode ?? 1006;
    if (_detached || _terminal) {
      _queue.end();
    } else if (LiveInteractionEventTypes.isReconnectionCleanClose(
      reconnectionRequested: _reconnectionRequested,
      closeCode: code,
      connectionError: _connectionError,
    )) {
      _markTerminal();
    } else if (_connectionError == null) {
      final error = ApiWebSocketError(
        message: 'The live interaction connection closed with code $code.',
        closeCode: code,
      );
      _connectionError = error;
      _queue.fail(error);
    }
    _closeSocket();
  }

  WebSocketChannel _ensureWritable() {
    if (_connectionError != null) throw _connectionError!;
    if (_terminal) {
      throw StateError('This live interaction is already terminal.');
    }
    if (_detached) {
      throw StateError('This live interaction is detached.');
    }
    if (_channel == null) {
      throw StateError('This live interaction is not connected.');
    }
    return _channel!;
  }

  void _sendEvent(Map<String, dynamic> event) {
    final channel = _ensureWritable();
    final encoded = jsonEncode(event);
    _logger?.call('LiveInteractions -> $encoded');
    try {
      channel.sink.add(encoded);
    } catch (error) {
      if (error is RangeError || error is ArgumentError || error is StateError) {
        rethrow;
      }
      // Delivery is uncertain; fail closed without replaying the frame or
      // exposing transport exceptions that may retain authentication data.
      _connectionError ??= ApiWebSocketError(
        message: 'The live interaction connection closed with code 1006.',
        closeCode: 1006,
      );
      _queue.fail(_connectionError!);
      unawaited(detach());
      throw _connectionError!;
    }
  }

  static Map<String, dynamic> _normalizeClientEvent(Object event) {
    if (event is Map<String, dynamic>) {
      return event;
    }
    if (event is Map) {
      return Map<String, dynamic>.from(event);
    }
    if (event is CreateInteractionEvent) return event.toJson();
    if (event is ConnectInteractionEvent) return event.toJson();
    if (event is CompleteInteractionEvent) return event.toJson();
    if (event is CancelInteractionEvent) return event.toJson();
    if (event is DisconnectEvent) return event.toJson();
    if (event is WorldSetupEvent) return event.toJson();
    if (event is UserActionInput) return event.toJson();
    if (event is SystemInputStep) return event.toJson();
    if (event is AudioActivityStart) return event.toJson();
    if (event is AudioActivityEnd) return event.toJson();
    if (event is AudioStreamAppend) return event.toJson();
    if (event is AudioStreamStop) return event.toJson();
    if (event is VideoStreamAppend) return event.toJson();
    if (event is InputEvent) return event.toJson();
    if (event is InteractionConfigUpdate) return event.toJson();
    if (event is FunctionResultEvent) return event.toJson();
    throw ArgumentError.value(
      event,
      'input',
      'Live client events must be JSON objects or interaction event models.',
    );
  }

  /// Sends a text input string, a single client event (`Map` or typed model),
  /// or a batch (`List`) of client events over the WebSocket.
  Future<void> send(Object input) async {
    if (input is String) {
      _sendEvent(<String, dynamic>{
        'event_type': 'input',
        'content': <Map<String, dynamic>>[
          <String, dynamic>{'type': 'text', 'text': input},
        ],
      });
      return;
    }
    if (input is List) {
      if (input.isEmpty) {
        throw ArgumentError('Empty client event batch.');
      }
      final events = input
          .map((e) => _normalizeClientEvent(e as Object))
          .toList();
      _sendEvent(<String, dynamic>{'events': events});
      if (events.any(
        (e) => e['event_type'] == LiveInteractionEventTypes.interactionCancel,
      )) {
        _finishTerminal();
      }
      return;
    }

    final record = _normalizeClientEvent(input);
    final isCancel =
        record['event_type'] == LiveInteractionEventTypes.interactionCancel;
    if (isCancel && _connectionError == null && _terminal) {
      return;
    }
    _sendEvent(record);
    if (isCancel) {
      _finishTerminal();
    }
  }

  /// Yields server events continuously until the interaction terminates or detaches.
  ///
  /// Throws [StateError] if a second concurrent [receive] iterator is active
  /// on the same connection.
  Stream<Map<String, dynamic>> receive() async* {
    while (true) {
      if (_receiving) {
        throw StateError('Only one receive iterator may be active at a time.');
      }
      _receiving = true;
      final Map<String, dynamic>? nextEvent;
      try {
        nextEvent = await _queue.next();
      } finally {
        _receiving = false;
      }
      if (nextEvent == null) return;
      yield nextEvent;
    }
  }

  /// Requests completion on the server while leaving the connection open for
  /// server acknowledgement.
  Future<void> complete() async {
    if (_connectionError != null) throw _connectionError!;
    if (_terminal) return;
    _sendEvent(const CompleteInteractionEvent().toJson());
  }

  /// Cancels inference on the server, marks the connection terminal, and closes
  /// the WebSocket transport.
  Future<void> cancel() async {
    await send(const CancelInteractionEvent());
  }

  /// Gracefully detaches from the interaction locally without completing it
  /// on the server, sending a best-effort `interaction.disconnect` event.
  Future<void> detach() async {
    if (_detached) return;
    final sendDisconnect = !_terminal && _connectionError == null;
    _detached = true;
    _queue.end(clearBuffered: true);
    if (sendDisconnect && _channel != null) {
      try {
        _channel!.sink.add(
          jsonEncode(const DisconnectEvent().toJson()),
        );
      } catch (_) {
        // Best-effort disconnect frame before closing transport.
      }
    }
    _closeSocket();
  }
}

/// Service for Live Interactions WebSocket connections and interaction-scoped
/// ephemeral authentication tokens.
class InteractionsService {
  static const Duration defaultTimeout = Duration(seconds: 30);

  /// The Gemini Developer API key or ephemeral auth token.
  final String apiKey;

  /// The target API version path segment (defaults to `'v1beta'`).
  final String apiVersion;

  /// Optional client-level HTTP and WebSocket transport options.
  final HttpOptions? httpOptions;

  /// Optional bearer token and quota project credentials.
  final GenAICredentials? credentials;

  /// Auth token helper for `interactions/{id}/auth_tokens` endpoints.
  final AuthTokensService authTokens;

  /// Whether the WebSocket transport supports custom handshake HTTP headers.
  final bool supportsHeaders;

  /// Optional logger for WebSocket traffic and connection lifecycle events.
  final void Function(String message)? logger;

  final WebSocketConnector _connector;
  final String Function() _dartVersionProvider;

  /// Creates an [InteractionsService] client.
  InteractionsService({
    required this.apiKey,
    String? apiVersion,
    this.httpOptions,
    this.credentials,
    required this.authTokens,
    bool? supportsHeaders,
    this.logger,
    WebSocketConnector? connector,
    String Function()? dartVersionProvider,
  }) : apiVersion =
           httpOptions?.apiVersion ??
           apiVersion ??
           ApiClient.resolveDefaultApiVersion(),
       supportsHeaders = supportsHeaders ?? ws_connector.supportsHeaders,
       _connector = connector ?? ws_connector.connect,
       _dartVersionProvider = dartVersionProvider ?? LiveService.dartVersion;

  /// Extracts a valid HTTP status code (`100..599`) from a WebSocket upgrade or
  /// credential failure error, if present.
  static int? extractUpgradeHttpStatus(Object? error) {
    if (error == null) return null;
    if (error is ApiClientError) return error.statusCode;
    if (error is ApiServerError) return error.statusCode;
    if (error is ApiWebSocketError) return error.httpStatus;
    final text = error.toString();
    final patterns = <RegExp>[
      RegExp(r'Unexpected server response:\s*(\d{3})'),
      RegExp(r'HTTP status code:\s*(\d{3})'),
      RegExp(r'statusCode[:=]\s*(\d{3})'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final code = int.tryParse(match.group(1)!);
        if (code != null && code >= 100 && code <= 599) {
          return code;
        }
      }
    }
    return null;
  }

  /// Builds the WebSocket URI (`/{apiVersion}/interactions/live`) for Live
  /// Interactions connections.
  static Uri buildWebSocketUri({
    required String apiKey,
    required String apiVersion,
    HttpOptions? httpOptions,
    required bool supportsHeaders,
  }) {
    final rawBase =
        httpOptions?.baseUrl ?? 'https://generativelanguage.googleapis.com';
    final parsed = Uri.parse(rawBase);
    final wsScheme = switch (parsed.scheme.toLowerCase()) {
      'http' => 'ws',
      'https' => 'wss',
      'ws' => 'ws',
      'wss' => 'wss',
      _ => 'wss',
    };
    final basePath = parsed.path.replaceFirst(RegExp(r'/+$'), '');
    final queryParams = Map<String, String>.from(parsed.queryParameters);
    if (!supportsHeaders && apiKey.startsWith('auth_tokens/')) {
      queryParams['auth_token'] = apiKey;
    }
    return parsed.replace(
      scheme: wsScheme,
      path: '$basePath/$apiVersion/interactions/live',
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
  }

  /// Builds case-insensitive WebSocket handshake headers for Live Interactions.
  static Future<Map<String, String>> buildWebSocketHeaders({
    required String apiKey,
    HttpOptions? httpOptions,
    GenAICredentials? credentials,
    Map<String, String>? extraHeaders,
    String? apiRevision,
    required bool supportsHeaders,
    String sdkVersion = ApiClient.sdkVersion,
    String? dartVersion,
  }) async {
    final effectiveDartVersion = dartVersion ?? LiveService.dartVersion();
    final userAgent = 'google-genai-sdk/$sdkVersion dart/$effectiveDartVersion';
    final headers = <String, String>{
      'api-revision': ?apiRevision,
      'x-goog-api-client': userAgent,
      'user-agent': userAgent,
    };

    void setHeaderCaseInsensitive(String name, String value) {
      final lower = name.toLowerCase();
      headers.removeWhere((k, _) => k.toLowerCase() == lower);
      headers[name] = value;
    }

    void removeHeaderCaseInsensitive(String name) {
      final lower = name.toLowerCase();
      headers.removeWhere((k, _) => k.toLowerCase() == lower);
    }

    if (apiKey.isNotEmpty) {
      setHeaderCaseInsensitive('x-goog-api-key', apiKey);
    } else {
      await ApiClient.applyCredentialsHeaders(
        headers,
        credentials,
        caseInsensitive: true,
      );
    }

    if (httpOptions?.headers != null) {
      for (final entry in httpOptions!.headers!.entries) {
        setHeaderCaseInsensitive(entry.key, entry.value);
      }
    }
    if (extraHeaders != null) {
      for (final entry in extraHeaders.entries) {
        setHeaderCaseInsensitive(entry.key, entry.value);
      }
    }

    if (apiKey.startsWith('auth_tokens/')) {
      removeHeaderCaseInsensitive('authorization');
      setHeaderCaseInsensitive('x-goog-api-key', apiKey);
    }

    if (!supportsHeaders && apiKey.startsWith('auth_tokens/')) {
      removeHeaderCaseInsensitive('authorization');
      removeHeaderCaseInsensitive('x-goog-api-key');
    }

    return headers;
  }

  /// Connects to an existing Live Interaction by [id] over WebSocket and
  /// sends the initial `interaction.connect` lifecycle event.
  Future<InteractionWebSocketConnection> connect(
    String id, {
    String? apiVersion,
    Duration? timeout,
    Map<String, String>? extraHeaders,
    String? apiRevision,
  }) async {
    if (id.isEmpty) {
      throw ArgumentError('A non-empty interaction ID is required to connect.');
    }

    final effectiveTimeout =
        timeout ??
        (httpOptions?.timeout != null
            ? Duration(milliseconds: httpOptions!.timeout!)
            : defaultTimeout);
    if (effectiveTimeout <= Duration.zero) {
      throw RangeError('timeout must be positive.');
    }

    final usesQueryAuthToken = !supportsHeaders;
    if (usesQueryAuthToken) {
      if (!apiKey.startsWith('auth_tokens/')) {
        throw ArgumentError(
          'Browser WebSocket connections cannot send authentication headers; '
          'pass an auth token as apiKey to the GoogleGenAI client.',
        );
      }
      if (extraHeaders != null && extraHeaders.isNotEmpty) {
        throw ArgumentError(
          'Browser WebSocket connections cannot send extraHeaders.',
        );
      }
    }

    final effectiveVersion = apiVersion ?? this.apiVersion;
    final uri = buildWebSocketUri(
      apiKey: apiKey,
      apiVersion: effectiveVersion,
      httpOptions: httpOptions,
      supportsHeaders: supportsHeaders,
    );

    final Map<String, String> headers;
    try {
      headers = await buildWebSocketHeaders(
        apiKey: apiKey,
        httpOptions: httpOptions,
        credentials: credentials,
        extraHeaders: extraHeaders,
        apiRevision: apiRevision,
        supportsHeaders: supportsHeaders,
        dartVersion: _dartVersionProvider(),
      );
    } catch (error) {
      throw ApiWebSocketError(
        message: 'Live authentication setup failed.',
        httpStatus: extractUpgradeHttpStatus(error),
      );
    }

    logger?.call('🔌 Connecting LiveInteractions WebSocket at $uri');
    final WebSocketChannel channel;
    try {
      channel = await _connector(uri, headers).timeout(effectiveTimeout);
    } catch (error) {
      throw ApiWebSocketError(
        message: 'WebSocket upgrade failed.',
        closeCode: 1006,
        httpStatus: extractUpgradeHttpStatus(error),
      );
    }

    final connection = InteractionWebSocketConnection._(id, logger: logger);
    connection._attach(channel);

    try {
      connection._sendEvent(ConnectInteractionEvent(id: id).toJson());
      return connection;
    } catch (error) {
      await connection.detach();
      if (error is ApiWebSocketError) rethrow;
      throw ApiWebSocketError(message: 'Failed to send live setup.');
    }
  }
}
