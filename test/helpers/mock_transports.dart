import 'dart:async';

import 'package:gemini_live/gemini_live.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

class RecordingHttpClient extends http.BaseClient {
  RecordingHttpClient({required this.responder});

  final Future<http.Response> Function(RecordedRequest request) responder;
  final List<RecordedRequest> requests = [];
  bool closeCalled = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await request.finalize().bytesToString();
    final recordedRequest = RecordedRequest(
      method: request.method,
      uri: request.url,
      headers: Map<String, String>.from(request.headers),
      body: body,
    );
    requests.add(recordedRequest);

    final response = await responder(recordedRequest);
    return http.StreamedResponse(
      Stream<List<int>>.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
      request: request,
    );
  }

  @override
  void close() {
    closeCalled = true;
  }
}

class RecordedRequest {
  RecordedRequest({
    required this.method,
    required this.uri,
    required this.headers,
    required this.body,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final String body;
}

class FakeWebSocketChannel implements WebSocketChannel {
  FakeWebSocketChannel({int? closeCode, String? closeReason})
    : _closeCode = closeCode,
      _closeReason = closeReason,
      sink = FakeWebSocketSink() {
    sink._owner = this;
  }

  final StreamController<Object?> _incomingController =
      StreamController<Object?>.broadcast(sync: true);
  final List<Object?> sentMessages = [];

  @override
  final FakeWebSocketSink sink;

  int sinkCloseCalls = 0;
  int? _closeCode;
  String? _closeReason;

  @override
  int? get closeCode => _closeCode;

  @override
  String? get closeReason => _closeReason;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future<void>.value();

  @override
  Stream<Object?> get stream => _incomingController.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  void emit(Object? data) {
    _incomingController.add(data);
  }

  void emitError(Object error) {
    _incomingController.addError(error);
  }

  Future<void> finish([int? code, String? reason]) async {
    _closeCode = code;
    _closeReason = reason;
    await _incomingController.close();
  }
}

class FakeWebSocketSink implements WebSocketSink {
  final StreamController<Object?> _outgoingController =
      StreamController<Object?>.broadcast(sync: true);

  @override
  Future<void> addStream(Stream<Object?> stream) =>
      _outgoingController.addStream(stream);

  @override
  void add(Object? data) {
    _outgoingController.add(data);
    _owner?.sentMessages.add(data);
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    _outgoingController.addError(error, stackTrace);
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    _owner?.sinkCloseCalls += 1;
    _owner?._closeCode ??= closeCode ?? 1000;
    _owner?._closeReason ??= closeReason;
    await _outgoingController.close();
  }

  @override
  Future<void> get done => _outgoingController.done;

  FakeWebSocketChannel? _owner;
}

class TestCallableTool extends CallableTool {
  @override
  FutureOr<Tool> tool() async => Tool(
    functionDeclarations: [
      FunctionDeclaration(
        name: 'callable_fn',
        description: 'A callable tool declaration',
      ),
    ],
  );

  @override
  FutureOr<List<Part>> callTool(List<FunctionCall> functionCalls) async => [
    for (final call in functionCalls)
      Part(
        functionResponse: FunctionResponse(
          id: call.id,
          name: call.name,
          response: const {'ok': true},
        ),
      ),
  ];
}
