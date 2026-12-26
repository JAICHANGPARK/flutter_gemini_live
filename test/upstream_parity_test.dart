// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';
import 'dart:async' as dart_async;
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_live/gemini_live.dart';
import 'package:gemini_live/src/client/api_client.dart';
import 'package:http/http.dart' as http;

import 'helpers/mock_transports.dart';

void main() {
  group('Upstream Header Isolation & Credentials Parity (python-genai 0584c960 & js-genai fc5ad300b)', () {
    test('buildRequestHeaders does not mutate client default headers and populates X-Server-Timeout', () async {
      final apiClient = ApiClient(
        apiKey: 'test_api_key',
        httpOptions: const HttpOptions(
          timeout: 10000,
          headers: {'x-client-default': 'keep-me'},
        ),
      );
      final headersBefore = Map<String, String>.from(
        apiClient.httpOptions.headers ?? const {},
      );

      final reqHeaders = await apiClient.buildRequestHeaders(
        const {'Content-Type': 'application/json'},
      );

      expect(reqHeaders['X-Server-Timeout'], '10');
      expect(reqHeaders['x-client-default'], 'keep-me');
      expect(apiClient.httpOptions.headers, equals(headersBefore));
      expect(apiClient.httpOptions.headers!.containsKey('X-Server-Timeout'), isFalse);
      apiClient.close();
    });

    test('per-request timeout is not overridden by earlier client-timeout request', () async {
      final apiClient = ApiClient(
        apiKey: 'test_api_key',
        httpOptions: const HttpOptions(timeout: 10000),
      );

      final firstHeaders = await apiClient.buildRequestHeaders(
        const {'Content-Type': 'application/json'},
      );
      expect(firstHeaders['X-Server-Timeout'], '10');

      final secondHeaders = await apiClient.buildRequestHeaders(
        const {'Content-Type': 'application/json'},
        const HttpOptions(timeout: 3000),
      );
      expect(secondHeaders['X-Server-Timeout'], '3');
      apiClient.close();
    });

    test('REST request does not leak Authorization or x-goog-user-project into client default headers', () async {
      final httpClient = RecordingHttpClient(
        responder: (_) async => http.Response('{}', 200),
      );
      final creds = GenAICredentials(
        token: 'token-1',
        quotaProjectId: 'test-quota-project',
      );
      final apiClient = ApiClient(
        apiKey: 'test_api_key',
        credentials: creds,
        httpClient: httpClient,
      );

      await apiClient.post('sample/path', <String, dynamic>{});

      expect(httpClient.requests, hasLength(1));
      final sentHeaders = httpClient.requests.single.headers;
      expect(sentHeaders['Authorization'], 'Bearer token-1');
      expect(sentHeaders['x-goog-user-project'], 'test-quota-project');
      expect(
        apiClient.httpOptions.headers?.containsKey('Authorization') ?? false,
        isFalse,
      );
      expect(
        apiClient.httpOptions.headers?.containsKey('x-goog-user-project') ??
            false,
        isFalse,
      );
      apiClient.close();
    });

    test('LiveService.connect uses current rotated token after REST call and sets x-goog-user-project when present', () async {
      final httpClient = RecordingHttpClient(
        responder: (_) async => http.Response('{"name":"auth_tokens/t1"}', 200),
      );
      final creds = GenAICredentials(
        token: 'token-1',
        quotaProjectId: 'test-quota-project',
      );
      final genAI = GoogleGenAI(
        apiKey: 'test_api_key',
        credentials: creds,
        httpClient: httpClient,
      );

      // 1. Issue a REST call with token-1
      await genAI.authTokens.create(CreateAuthTokenConfig());
      expect(
        httpClient.requests.single.headers['Authorization'],
        'Bearer token-1',
      );
      expect(
        httpClient.requests.single.headers['x-goog-user-project'],
        'test-quota-project',
      );

      // 2. Rotate token to token-2
      creds.token = 'token-2';

      Map<String, dynamic>? capturedWsHeaders;
      final liveService = LiveService(
        apiKey: 'test_api_key',
        credentials: creds,
        connector: (uri, headers) async {
          capturedWsHeaders = headers;
          final ch = FakeWebSocketChannel();
          unawaited(
            Future<void>.delayed(
              Duration.zero,
              () => ch.emit(jsonEncode({'setupComplete': <String, dynamic>{}})),
            ),
          );
          return ch;
        },
      );

      final session = await liveService.connect(
        LiveConnectParameters(model: 'gemini-2.5-flash'),
      );
      await session.close();

      expect(capturedWsHeaders, isNotNull);
      expect(capturedWsHeaders!['Authorization'], 'Bearer token-2');
      expect(capturedWsHeaders!['x-goog-user-project'], 'test-quota-project');

      // 3. Without quotaProjectId, x-goog-user-project is omitted
      Map<String, dynamic>? capturedNoQuotaHeaders;
      final liveNoQuota = LiveService(
        apiKey: 'test_api_key',
        credentials: GenAICredentials(token: 'token-3'),
        connector: (uri, headers) async {
          capturedNoQuotaHeaders = headers;
          final ch = FakeWebSocketChannel();
          unawaited(
            Future<void>.delayed(
              Duration.zero,
              () => ch.emit(jsonEncode({'setupComplete': <String, dynamic>{}})),
            ),
          );
          return ch;
        },
      );

      final session2 = await liveNoQuota.connect(
        LiveConnectParameters(model: 'gemini-2.5-flash'),
      );
      await session2.close();

      expect(capturedNoQuotaHeaders!['Authorization'], 'Bearer token-3');
      expect(
        capturedNoQuotaHeaders!.containsKey('x-goog-user-project'),
        isFalse,
      );
      expect(liveNoQuota.supportsHeaders, isTrue);

      genAI.close();
    });

    test('LiveService.connect rejects when WebSocket closes before setupComplete and closes channel on error', () async {
      final channel = FakeWebSocketChannel();
      int? observedCloseCode;
      String? observedCloseReason;
      final service = LiveService(
        apiKey: 'plain-key',
        connector: (uri, headers) async {
          unawaited(
            Future<void>.delayed(
              Duration.zero,
              () => channel.finish(1011, 'You exceeded your current quota.'),
            ),
          );
          return channel;
        },
      );

      await expectLater(
        () => service.connect(
          LiveConnectParameters(
            model: 'gemini-live-test',
            callbacks: LiveCallbacks(
              onClose: (code, reason) {
                observedCloseCode = code;
                observedCloseReason = reason;
              },
            ),
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('code 1011): You exceeded your current quota.'),
          ),
        ),
      );
      expect(observedCloseCode, 1011);
      expect(observedCloseReason, 'You exceeded your current quota.');
      expect(channel.sinkCloseCalls, greaterThanOrEqualTo(1));

      // Fallback when close event has no code or reason
      final fallbackChannel = FakeWebSocketChannel();
      final fallbackService = LiveService(
        apiKey: 'plain-key',
        connector: (uri, headers) async {
          unawaited(
            Future<void>.delayed(
              Duration.zero,
              () => fallbackChannel.finish(),
            ),
          );
          return fallbackChannel;
        },
      );

      await expectLater(
        () => fallbackService.connect(
          LiveConnectParameters(model: 'gemini-live-test'),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('code 1006): Abnormal closure.'),
          ),
        ),
      );
    });

    test('AudioTranscriptionConfig sourceText, SmartTranscriptionMode, and FinishReason', () {
      final transcriptionConfig = AudioTranscriptionConfig(
        languageCodes: const ['en-US', 'ko-KR'],
        wordTimestamp: true,
        diarization: false,
        mode: AudioTranscriptionConfigMode.SMART,
        sourceText: 'Original draft text',
      );
      final json = transcriptionConfig.toJson();
      expect(json['word_timestamp'], isTrue);
      expect(json['diarization'], isFalse);
      expect(json['mode'], 'SMART');
      expect(json['source_text'], 'Original draft text');

      final parsedCamel = AudioTranscriptionConfig.fromJson(const {
        'wordTimestamp': true,
        'diarization': true,
        'mode': 'SMART',
        'sourceText': 'Camel draft',
      });
      expect(parsedCamel.wordTimestamp, isTrue);
      expect(parsedCamel.diarization, isTrue);
      expect(parsedCamel.mode, AudioTranscriptionConfigMode.SMART);
      expect(parsedCamel.sourceText, 'Camel draft');

      final smartMode = SmartTranscriptionMode(sourceText: 'Rewrite this');
      expect(smartMode.toJson(), {
        'type': 'smart',
        'source_text': 'Rewrite this',
      });
      final smartFromCamel = SmartTranscriptionMode.fromJson(const {
        'sourceText': 'Edit via voice',
      });
      expect(smartFromCamel.type, 'smart');
      expect(smartFromCamel.sourceText, 'Edit via voice');

      expect(
        FinishReason.values,
        containsAll([
          FinishReason.STOP,
          FinishReason.CONTINUATION,
          FinishReason.MALFORMED_RESPONSE,
        ]),
      );
    });

    test('ApiClient resolves {api_version} placeholder and GOOGLE_GENAI_API_VERSION overrides', () async {
      expect(
        ApiClient.resolveApiVersionInPath('upload/{api_version}/files', 'v1alpha'),
        'upload/v1alpha/files',
      );
      expect(
        ApiClient.resolveApiVersionInPath('upload/{api_version}/files', ''),
        'upload/files',
      );
      expect(
        ApiClient.resolveDefaultApiVersion(
          environmentOverride: const {'GOOGLE_GENAI_API_VERSION': 'beta'},
        ),
        'v1beta',
      );
      expect(
        ApiClient.resolveDefaultApiVersion(
          environmentOverride: const {'GOOGLE_GENAI_API_VERSION': 'v1alpha'},
        ),
        'v1alpha',
      );

      ApiClient.setDefaultGoogleAiApiVersion('v1');
      try {
        expect(
          ApiClient.resolveDefaultApiVersion(environmentOverride: const {}),
          'v1',
        );
      } finally {
        ApiClient.setDefaultGoogleAiApiVersion(null);
      }

      final recorder = RecordingHttpClient(
        responder: (_) async => http.Response('{}', 200),
      );
      final client = ApiClient(
        apiKey: 'secret-key',
        apiVersion: 'v1beta',
        httpClient: recorder,
      );
      await client.post(
        'upload/{api_version}/files',
        const {'displayName': 'sample.txt'},
        httpOptions: const HttpOptions(apiVersion: 'v1alpha'),
      );
      expect(
        recorder.requests.single.uri.toString(),
        'https://generativelanguage.googleapis.com/upload/v1alpha/files?key=secret-key',
      );
      client.close();
    });

    test('FinishReason, ReinforcementTuningThinkingLevel, DocumentMimeTypes, multimodal CodeExecutionResult, ApiClientError/ApiServerError, and AFC extractCuratedHistory', () async {
      expect(
        FinishReason.values,
        containsAll([
          FinishReason.MISSING_THOUGHT_SIGNATURE,
          FinishReason.ESCALATION,
          FinishReason.PUP_LIMITED_DISABLED,
          FinishReason.MODEL_ARMOR,
        ]),
      );
      expect(
        ReinforcementTuningThinkingLevel.values,
        containsAll([
          ReinforcementTuningThinkingLevel.MINIMAL,
          ReinforcementTuningThinkingLevel.LOW,
          ReinforcementTuningThinkingLevel.MEDIUM,
          ReinforcementTuningThinkingLevel.HIGH,
        ]),
      );

      expect(DocumentMimeTypes.all.length, 12);
      expect(DocumentMimeTypes.isSupported(DocumentMimeTypes.pptx), isTrue);
      expect(DocumentMimeTypes.isSupported(DocumentMimeTypes.docx), isTrue);
      expect(DocumentMimeTypes.isSupported(DocumentMimeTypes.xlsx), isTrue);
      expect(DocumentMimeTypes.isSupported(DocumentMimeTypes.odt), isTrue);
      expect(DocumentMimeTypes.isSupported('application/octet-stream'), isFalse);

      // CodeExecutionResult text & multimodal content union
      final textExec = CodeExecutionResult.fromJson(const {
        'call_id': 'call_1',
        'is_error': false,
        'result': '42\n',
        'signature': 'sig_abc',
      });
      expect(textExec.id, 'call_1');
      expect(textExec.isError, isFalse);
      expect(textExec.output, '42\n');
      expect(textExec.result, '42\n');
      expect(textExec.signature, 'sig_abc');

      final multimodalExec = CodeExecutionResult.fromJson({
        'call_id': 'call_2',
        'result': [
          {
            'role': 'model',
            'parts': [
              {'text': 'Generated chart'},
              {
                'inlineData': {'mimeType': 'image/png', 'data': 'aGVsbG8='},
              },
            ],
          },
        ],
      });
      expect(multimodalExec.content, hasLength(1));
      expect(multimodalExec.result, isA<List<Content>>());
      expect(multimodalExec.toJson()['content'], isA<List<dynamic>>());

      // UsageMetadata snake_case traffic_type and service_tier
      final usage = UsageMetadata.fromJson(const {
        'prompt_token_count': 10,
        'candidates_token_count': 20,
        'traffic_type': 'ON_DEMAND_PRIORITY',
        'service_tier': 'priority',
      });
      expect(usage.promptTokenCount, 10);
      expect(usage.responseTokenCount, 20);
      expect(usage.trafficType, TrafficType.ON_DEMAND_PRIORITY);
      expect(usage.serviceTier, ServiceTier.PRIORITY);

      // Typed 4XX ApiClientError and 5XX ApiServerError
      final error400Client = ApiClient(
        apiKey: 'secret-key',
        httpClient: RecordingHttpClient(
          responder: (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 400,
                'message': 'Invalid model parameter',
                'status': 'INVALID_ARGUMENT',
              },
            }),
            400,
          ),
        ),
      );
      await expectLater(
        () => error400Client.get('voices'),
        throwsA(
          isA<ApiClientError>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.message, 'message', 'Invalid model parameter')
              .having((e) => e.error?.status, 'status', 'INVALID_ARGUMENT'),
        ),
      );
      error400Client.close();

      final error503Client = ApiClient(
        apiKey: 'secret-key',
        httpClient: RecordingHttpClient(
          responder: (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 503,
                'message': 'Service temporarily unavailable',
                'status': 'UNAVAILABLE',
              },
            }),
            503,
          ),
        ),
      );
      await expectLater(
        () => error503Client.post('voices', const {}),
        throwsA(
          isA<ApiServerError>()
              .having((e) => e.statusCode, 'statusCode', 503)
              .having(
                (e) => e.message,
                'message',
                'Service temporarily unavailable',
              ),
        ),
      );
      error503Client.close();

      // Curated history drops entire AFC exchange when final model turn is invalid
      final priorUser = Content(role: 'user', parts: [Part(text: 'hi')]);
      final priorModel = Content(role: 'model', parts: [Part(text: 'hello')]);
      final afcUser = Content(
        role: 'user',
        parts: [Part(text: 'what is the weather in Paris')],
      );
      final afcCall = Content(
        role: 'model',
        parts: [
          Part(
            functionCall: FunctionCall(
              name: 'get_weather',
              args: const {'city': 'Paris'},
            ),
          ),
        ],
      );
      final afcResp = Content(
        role: 'user',
        parts: [
          Part(
            functionResponse: FunctionResponse(
              name: 'get_weather',
              response: const {'result': 'sunny, 21C'},
            ),
          ),
        ],
      );
      final emptyModel = Content(role: 'model', parts: const []);

      final curated = GeminiLiveTranscriptExporter.extractCuratedHistory([
        priorUser,
        priorModel,
        afcUser,
        afcCall,
        afcResp,
        afcCall,
        afcResp,
        emptyModel,
      ]);
      expect(curated, [priorUser, priorModel]);

      // Spent-budget unanswered function call survives a rejected subsequent plain turn
      final spentBudgetHistory = [
        afcUser,
        afcCall,
        Content(role: 'user', parts: [Part(text: 'and in Rome?')]),
        emptyModel,
      ];
      expect(
        GeminiLiveTranscriptExporter.extractCuratedHistory(spentBudgetHistory),
        [afcUser, afcCall],
      );
    });

    test(
      'Upstream v3.1.0/v3.2.0 parity: ProactivityConfig.proactiveVideo, ThinkingLevel.XHIGH, InteractionModels/Agents, EnvironmentMode, and DecisionsService',
      () async {
        // 1. ProactivityConfig.proactiveVideo (snake_case & camelCase + LiveClientSetup)
        final proactivity = ProactivityConfig(
          proactiveAudio: true,
          proactiveVideo: true,
        );
        expect(proactivity.toJson(), {
          'proactive_audio': true,
          'proactive_video': true,
        });
        final fromCamel = ProactivityConfig.fromJson(const {
          'proactiveAudio': true,
          'proactiveVideo': true,
        });
        expect(fromCamel.proactiveAudio, isTrue);
        expect(fromCamel.proactiveVideo, isTrue);

        final setup = LiveClientSetup(
          model: LiveModels.gemini38Live,
          proactivity: proactivity,
        );
        expect(setup.toJson()['proactivity'], {
          'proactive_audio': true,
          'proactive_video': true,
        });

        // 2. ThinkingLevel.XHIGH & lowercase 'xhigh' normalization
        final xhighConfig = ThinkingConfig(
          includeThoughts: true,
          thinkingLevel: ThinkingLevel.XHIGH,
        );
        expect(xhighConfig.toJson(), {
          'include_thoughts': true,
          'thinking_level': 'XHIGH',
        });
        final parsedLowerXhigh = ThinkingConfig.fromJson(const {
          'includeThoughts': true,
          'thinkingBudget': 4096,
          'thinkingLevel': 'xhigh',
        });
        expect(parsedLowerXhigh.includeThoughts, isTrue);
        expect(parsedLowerXhigh.thinkingBudget, 4096);
        expect(parsedLowerXhigh.thinkingLevel, ThinkingLevel.XHIGH);

        // 3. InteractionModels, InteractionAgents, and EnvironmentMode
        expect(InteractionModels.gemini4Carbon, 'gemini-4-carbon');
        expect(InteractionModels.geminiOmni12Flash, 'gemini-omni-1.2-flash');
        expect(
          InteractionAgents.antigravityPreview092026,
          'antigravity-preview-09-2026',
        );
        expect(
          EnvironmentMode.fromJson('SELF_HOSTED'),
          EnvironmentMode.SELF_HOSTED,
        );
        expect(EnvironmentMode.ON_DEMAND.toJson(), 'on_demand');

        // 4. DecisionsService (client.decisions.create)
        late RecordedRequest capturedRequest;
        final recorder = RecordingHttpClient(
          responder: (request) async {
            capturedRequest = request;
            return http.Response(
              jsonEncode({
                'answers': {
                  'q1': {'type': 'noul', 'noul': 0.95, 'confidence': 0.95},
                  'q2': {
                    'type': 'choice',
                    'choice': 'replace',
                    'confidence': 0.88,
                    'probabilities': {'refund': 0.12, 'replace': 0.88},
                  },
                  'q3': {
                    'type': 'score',
                    'score': 1.8,
                    'confidence': 0.8,
                    'probabilities': {'0': 0.0, '1': 0.2, '2': 0.8},
                    'legend': {
                      '0': 'Poor',
                      '1': 'Acceptable',
                      '2': 'Excellent',
                    },
                  },
                },
                'prompt_feedback': {
                  'block_reason': 'safety',
                  'block_reason_message': 'none',
                },
                'usage': {'total_tokens': 42},
              }),
              200,
              headers: const {'content-type': 'application/json'},
            );
          },
        );
        final genAI = GoogleGenAI(
          apiKey: 'test-api-key',
          httpClient: recorder,
          httpOptions: const HttpOptions(
            apiVersion: 'v1beta',
            baseUrl: 'https://example.googleapis.com',
          ),
        );

        final response = await genAI.decisions.create(
          CreateDecisionRequest(
            model: 'decisions-prerelease',
            input: 'User prompt context',
            questions: {
              'q1': const NoulQuestion(
                instructions: 'Does the user want a summary?',
                criteria: NoulCriteria(
                  trueDescription: 'User asks for summary',
                  falseDescription: 'User asks for full text',
                ),
              ),
              'q2': const ChoiceQuestion(
                instructions: 'Pick action.',
                criteria: {'refund': '', 'replace': 'Ship a new unit.'},
              ),
              'q3': const {
                'type': 'score',
                'instructions': 'Rate quality.',
                'criteria': ['Poor', 'Acceptable', 'Excellent'],
              },
            },
          ),
        );

        expect(
          capturedRequest.uri.toString(),
          'https://example.googleapis.com/v1beta/decisions?key=test-api-key',
        );
        expect(capturedRequest.method, 'POST');
        final sentJson =
            jsonDecode(capturedRequest.body) as Map<String, dynamic>;
        expect(sentJson['model'], 'decisions-prerelease');
        expect(sentJson['input'], 'User prompt context');
        expect(
          (sentJson['questions'] as Map<String, dynamic>)['q2'],
          {
            'type': 'choice',
            'instructions': 'Pick action.',
            'criteria': {'refund': '', 'replace': 'Ship a new unit.'},
          },
        );

        final a1 = response.answers?['q1'];
        expect(a1, isA<NoulAnswer>());
        expect((a1 as NoulAnswer).noul, 0.95);
        expect(a1.confidence, 0.95);

        final a2 = response.answers?['q2'];
        expect(a2, isA<ChoiceAnswer>());
        expect((a2 as ChoiceAnswer).choice, 'replace');
        expect(a2.probabilities['replace'], 0.88);

        final a3 = response.answers?['q3'];
        expect(a3, isA<ScoreAnswer>());
        expect((a3 as ScoreAnswer).score, 1.8);
        expect(a3.legend['2'], 'Excellent');

        expect(
          response.promptFeedback?.blockReason,
          DecisionBlockReason.SAFETY,
        );
        expect(response.usage?['total_tokens'], 42);
        expect(
          CreateDecisionResponse.fromJson(response.toJson()).answers?.keys,
          containsAll(['q1', 'q2', 'q3']),
        );

        genAI.close();
      },
    );

    test(
      'Upstream v3.3.0 parity: InteractionModels.gemini4Hydrogen, default UTF-8 HTTP/SSE decoding, and GEMINI_API_KEY / GOOGLE_GENAI_DEBUG env helpers',
      () async {
        // 1. InteractionModels.gemini4Hydrogen and full Interactions model catalog
        expect(InteractionModels.gemini4Hydrogen, 'gemini-4-hydrogen');
        expect(InteractionModels.gemini4Carbon, 'gemini-4-carbon');
        expect(InteractionModels.gemini4Argon, 'gemini-4-argon');
        expect(InteractionModels.gemma4_26bA4bIt, 'gemma-4-26b-a4b-it');
        expect(InteractionModels.gemma4_31bIt, 'gemma-4-31b-it');
        expect(InteractionModels.geminiFlashLatest, 'gemini-flash-latest');
        expect(
          InteractionModels.geminiFlashLiteLatest,
          'gemini-flash-lite-latest',
        );
        expect(InteractionModels.geminiProLatest, 'gemini-pro-latest');
        expect(InteractionModels.gemini37Flash, 'gemini-3.7-flash');
        expect(InteractionModels.gemini36Flash, 'gemini-3.6-flash');
        expect(InteractionModels.gemini35Flash, 'gemini-3.5-flash');
        expect(InteractionModels.gemini35FlashLite, 'gemini-3.5-flash-lite');
        expect(InteractionModels.gemini38FlashTts, 'gemini-3.8-flash-tts');
        expect(
          InteractionModels.gemini38FlashLiteTts,
          'gemini-3.8-flash-lite-tts',
        );
        expect(InteractionModels.gemini35Transcribe, 'gemini-3.5-transcribe');
        expect(
          InteractionModels.geminiNanoBanana21,
          'gemini-nano-banana-2.1',
        );
        expect(
          InteractionModels.geminiRoboticsEr2Preview,
          'gemini-robotics-er-2-preview',
        );
        expect(
          InteractionModels.geminiRoboticsEr16Preview,
          'gemini-robotics-er-1.6-preview',
        );
        expect(InteractionModels.lyria35, 'lyria-3.5');
        expect(InteractionModels.lyria3ClipPreview, 'lyria-3-clip-preview');
        expect(InteractionModels.lyria3ProPreview, 'lyria-3-pro-preview');

        // 2. Default UTF-8 HTTP decoding when Content-Type omits charset
        final utf8PayloadBytes = utf8.encode(
          '{"text":"café 🎉 안녕하세요"}',
        );
        var mode = 'utf8_no_charset';
        final recorder = RecordingHttpClient(
          responder: (request) async {
            if (mode == 'utf8_no_charset') {
              return http.Response.bytes(
                utf8PayloadBytes,
                200,
                headers: const {'content-type': 'application/json'},
              );
            }
            if (mode == 'explicit_latin1') {
              return http.Response.bytes(
                latin1.encode('{"text":"café"}'),
                200,
                headers: const {
                  'content-type': 'application/json; charset=iso-8859-1',
                },
              );
            }
            return http.Response.bytes(
              utf8.encode(
                '{"error":{"code":400,"message":"잘못된 요청 café 🎉","status":"INVALID_ARGUMENT"}}',
              ),
              400,
              headers: const {'content-type': 'application/json'},
            );
          },
        );
        final client = ApiClient(apiKey: 'test-key', httpClient: recorder);

        final utf8Result = await client.get('models');
        expect(utf8Result['text'], 'café 🎉 안녕하세요');

        // Explicit non-UTF-8 charset is still respected
        mode = 'explicit_latin1';
        final latin1Result = await client.get('models');
        expect(latin1Result['text'], 'café');

        // Error envelopes without charset also decode multi-byte UTF-8 cleanly
        mode = 'utf8_error';
        await expectLater(
          () => client.get('models'),
          throwsA(
            isA<ApiClientError>().having(
              (e) => e.message,
              'message',
              '잘못된 요청 café 🎉',
            ),
          ),
        );
        client.close();

        // 3. SSE stream UTF-8 decoding across chunk boundaries
        final fullSseBytes = utf8.encode(
          ': keep-alive\n\n'
          'data: {"delta":"café 🎉 안녕하세요"}\n\n'
          'data: [DONE]\n\n',
        );
        // Split right inside the 4-byte UTF-8 sequence for 🎉 (0xF0 0x9F 0x8E 0x89)
        final emojiStart = fullSseBytes.indexOf(0xF0);
        expect(emojiStart, greaterThan(0));
        final chunk1 = fullSseBytes.sublist(0, emojiStart + 2);
        final chunk2 = fullSseBytes.sublist(emojiStart + 2);
        final events = await ApiClient.decodeSseJsonStream(
          Stream<List<int>>.fromIterable([chunk1, chunk2]),
          headers: const {'content-type': 'text/event-stream'},
        ).toList();
        expect(events, [
          {'delta': 'café 🎉 안녕하세요'},
        ]);

        // 4. GEMINI_API_KEY / GOOGLE_API_KEY precedence & GOOGLE_GENAI_DEBUG
        expect(
          ApiClient.resolveDefaultApiKey(
            environmentOverride: const {
              'GEMINI_API_KEY': 'gemini-env-key',
              'GOOGLE_API_KEY': 'google-env-key',
            },
          ),
          'gemini-env-key',
        );
        expect(
          ApiClient.resolveDefaultApiKey(
            environmentOverride: const {'GOOGLE_API_KEY': '  google-env-key  '},
          ),
          'google-env-key',
        );
        expect(
          ApiClient.resolveDefaultApiKey(environmentOverride: const {}),
          '',
        );

        for (final truthy in ['true', 'TRUE', '1', 'yes', 'Yes', 'on', ' ON ']) {
          expect(
            ApiClient.isDebugEnabled(
              environmentOverride: {'GOOGLE_GENAI_DEBUG': truthy},
            ),
            isTrue,
            reason: 'Expected "$truthy" to enable debug mode',
          );
        }
        for (final falsy in ['false', '0', 'no', 'off', '']) {
          expect(
            ApiClient.isDebugEnabled(
              environmentOverride: {'GOOGLE_GENAI_DEBUG': falsy},
            ),
            isFalse,
            reason: 'Expected "$falsy" not to enable debug mode',
          );
        }
        expect(ApiClient.isDebugEnabled(environmentOverride: const {}), isFalse);

        // GoogleGenAI() can be constructed without an explicit apiKey
        final keylessGenAI = GoogleGenAI(
          credentials: GenAICredentials(token: 'bearer-token'),
        );
        expect(keylessGenAI.apiKey, isA<String>());
        keylessGenAI.close();
      },
    );

    test(
      'Upstream 2026-11-16 parity: FunctionResponsePart Files API URIs, header case-variant merging, SSE CR/LF/CRLF & RawJsonLineBuffer, static media processing, ToolSearch, and recursive union schemas',
      () async {
        // 1. FunctionResponsePart.fromBytes / fromUri displayName, auto MIME, and Files API URIs
        final bytesPart = FunctionResponsePart.fromBytes(
          data: const [1, 2, 3],
          mimeType: 'image/png',
          displayName: 'chart.png',
        );
        expect(bytesPart.inlineData?.displayName, 'chart.png');

        final gcsPart = FunctionResponsePart.fromUri(
          fileUri: 'gs://generativeai-downloads/images/scones.jpg',
          displayName: 'scones.jpg',
        );
        expect(gcsPart.fileData?.mimeType, 'image/jpeg');
        expect(gcsPart.fileData?.displayName, 'scones.jpg');

        for (final filesUri in const [
          'https://generativelanguage.googleapis.com/v1beta/files/abc123',
          'https://autopush-generativelanguage.sandbox.googleapis.com/v1beta/files/abc123',
          'https://generativelanguage.googleapis.com/v1beta/files/abc123:download?alt=media',
        ]) {
          final filesPart = FunctionResponsePart.fromUri(fileUri: filesUri);
          expect(filesPart.fileData?.fileUri, filesUri);
          expect(filesPart.fileData?.mimeType, isNull);
        }

        for (final invalidUri in const [
          'gs://bucket/no_extension',
          'files/abc123',
          'https://example.com/v1beta/files/abc123',
          'https://generativelanguage.googleapis.com/v1beta/models/x?q=/files/a.jpg',
        ]) {
          expect(
            () => FunctionResponsePart.fromUri(fileUri: invalidUri),
            throwsArgumentError,
            reason: 'Expected unknown MIME error for $invalidUri',
          );
        }

        // 2. Collapse & merge User-Agent and x-goog-api-client case variants
        final mixedHeaders = <String, String>{
          'User-Agent': 'first/1',
          'user-agent': 'second/2',
          'USER-AGENT': 'first/1',
          'X-Goog-Api-Client': 'custom-sdk/1.0',
        };
        ApiClient.appendLibraryVersionHeaders(mixedHeaders);
        expect(
          mixedHeaders.keys.where((k) => k.toLowerCase() == 'user-agent'),
          ['user-agent'],
        );
        expect(
          mixedHeaders.keys
              .where((k) => k.toLowerCase() == 'x-goog-api-client'),
          ['x-goog-api-client'],
        );
        expect(mixedHeaders['user-agent'], contains('first/1 second/2'));
        expect(mixedHeaders['user-agent'], contains('google-genai-sdk/3.12.0'));
        expect(
          'first/1'.allMatches(mixedHeaders['user-agent']!).length,
          1,
        );
        final snapshotUa = mixedHeaders['user-agent'];
        ApiClient.appendLibraryVersionHeaders(mixedHeaders);
        expect(mixedHeaders['user-agent'], snapshotUa);

        final apiClient = ApiClient(
          apiKey: 'test-key',
          headers: const {'User-Agent': 'client-agent/1.0'},
        );
        final builtHeaders = await apiClient.buildRequestHeaders(
          const {},
          const HttpOptions(
            headers: {
              'user-agent': 'request-agent/2.0',
              'X-Goog-Api-Client': 'custom-client/3.0',
            },
          ),
        );
        expect(
          builtHeaders.keys.where((k) => k.toLowerCase() == 'user-agent'),
          ['user-agent'],
        );
        expect(
          builtHeaders['user-agent'],
          'client-agent/1.0 request-agent/2.0',
        );
        expect(
          builtHeaders.keys
              .where((k) => k.toLowerCase() == 'x-goog-api-client'),
          ['x-goog-api-client'],
        );
        expect(builtHeaders['x-goog-api-client'], 'custom-client/3.0');
        apiClient.close();

        // 3. SSE line splitting on CR/LF/CRLF only (ignoring U+2028/U+2029/U+0085)
        //    and RawJsonLineBuffer ignoring braces inside JSON strings
        final ssePayload =
            'data: {"text":"line1\u2028line2\u2029line3\u0085end"}\r\n'
            '\r\n';
        final sseBytes = utf8.encode(ssePayload);
        final crIndex = sseBytes.indexOf(0x0D);
        // Split right between \r and \n to verify CRLF across chunk boundaries
        final sseChunks = [
          sseBytes.sublist(0, crIndex + 1),
          sseBytes.sublist(crIndex + 1),
        ];
        final decodedSse = await ApiClient.decodeSseJsonStream(
          Stream<List<int>>.fromIterable(sseChunks),
        ).toList();
        expect(decodedSse, [
          {'text': 'line1\u2028line2\u2029line3\u0085end'},
        ]);

        // Raw multi-line JSON stream with unmatched braces & escaped quotes inside strings
        final rawJsonLines = [
          '{\n',
          '  "error": {\n',
          '    "code": 400,\n',
          '    "message": "Unmatched } and \\"{\\" inside string"\n',
          '  }\n',
          '}\n',
        ];
        final rawEvents = await ApiClient.decodeSseJsonStream(
          Stream<List<int>>.fromIterable(rawJsonLines.map(utf8.encode)),
        ).toList();
        expect(rawEvents, [
          {
            'error': {
              'code': 400,
              'message': 'Unmatched } and "{" inside string',
            },
          },
        ]);

        // 4. Static media processing options (video, audio, document page & spreadsheet)
        const videoProc = StaticMediaProcessing(
          contentLayers: [
            VideoContentLayer.frames,
            VideoContentLayer.audio,
            VideoContentLayer.transcript,
          ],
          startOffset: '5s',
          endOffset: '25.5s',
          fps: 2.0,
        );
        expect(
          StaticMediaProcessing.fromJson(videoProc.toJson()).toJson(),
          {
            'type': 'static',
            'content_layers': ['frames', 'audio', 'transcript'],
            'start_offset': '5s',
            'end_offset': '25.5s',
            'fps': 2.0,
          },
        );

        const audioProc = AudioStaticMediaProcessing(
          startOffset: '10.5s',
          endOffset: '30s',
        );
        expect(
          AudioStaticMediaProcessing.fromJson(audioProc.toJson()).toJson(),
          {'type': 'static', 'start_offset': '10.5s', 'end_offset': '30s'},
        );

        const docProc = DocumentStaticMediaProcessing(
          pageOptions: PageProcessingOptions(
            contentLayers: [
              PageContentLayer.pageImage,
              PageContentLayer.pageText,
            ],
            startPage: 1,
            endPage: 5,
          ),
          spreadsheetOptions: SpreadsheetProcessingOptions(
            contentLayers: [
              SpreadsheetContentLayer.visual,
              SpreadsheetContentLayer.data,
              SpreadsheetContentLayer.formulas,
            ],
            sheetIndex: 2,
            visibleCells: 'A1:D10',
          ),
        );
        expect(
          DocumentStaticMediaProcessing.fromJson(docProc.toJson()).toJson(),
          {
            'type': 'static',
            'page_options': {
              'content_layers': ['page_image', 'page_text'],
              'start_page': 1,
              'end_page': 5,
            },
            'spreadsheet_options': {
              'content_layers': ['visual', 'data', 'formulas'],
              'sheet_index': 2,
              'visible_cells': 'A1:D10',
            },
          },
        );

        // 5. Interactions ToolSearch, deferred FunctionDeclaration, steps & deltas
        final deferredDecl = FunctionDeclaration(
          name: 'lookup_order',
          description: 'Looks up full order details by ID.',
          shortDescription: 'Lookup order by ID',
          deferLoading: true,
        );
        expect(FunctionDeclaration.fromJson(deferredDecl.toJson()).toJson(), {
          'description': 'Looks up full order details by ID.',
          'name': 'lookup_order',
          'defer_loading': true,
          'short_description': 'Lookup order by ID',
        });

        const toolSearch = ToolSearch(
          execution: ToolSearchExecution.client,
          name: 'search_tools',
          description: 'Searches deferred client tools',
          parameters: {'type': 'object'},
        );
        expect(ToolSearch.fromJson(toolSearch.toJson()).toJson(), {
          'type': 'tool_search',
          'execution': 'client',
          'name': 'search_tools',
          'description': 'Searches deferred client tools',
          'parameters': {'type': 'object'},
        });

        const callStep = ToolSearchCallStep(
          id: 'ts-1',
          arguments: ToolSearchCallArguments(functionNames: ['lookup_order']),
          signature: 'sig-call',
        );
        expect(ToolSearchCallStep.fromJson(callStep.toJson()).toJson(), {
          'type': 'tool_search_call',
          'id': 'ts-1',
          'arguments': {
            'function_names': ['lookup_order'],
          },
          'signature': 'sig-call',
        });

        const resultStep = ToolSearchResultStep(
          callId: 'ts-1',
          result: [
            InteractionFunction(
              name: 'lookup_order',
              description: 'Looks up full order details by ID.',
              shortDescription: 'Lookup order by ID',
              deferLoading: true,
            ),
          ],
          signature: 'sig-res',
        );
        expect(ToolSearchResultStep.fromJson(resultStep.toJson()).toJson(), {
          'type': 'tool_search_result',
          'call_id': 'ts-1',
          'result': [
            {
              'type': 'function',
              'name': 'lookup_order',
              'description': 'Looks up full order details by ID.',
              'short_description': 'Lookup order by ID',
              'defer_loading': true,
            },
          ],
          'signature': 'sig-res',
        });

        const callDelta = ToolSearchCallDelta(
          arguments: ToolSearchCallArguments(functionNames: ['lookup_order']),
          signature: 'sig-d1',
        );
        expect(ToolSearchCallDelta.fromJson(callDelta.toJson()).toJson(), {
          'type': 'tool_search_call',
          'arguments': {
            'function_names': ['lookup_order'],
          },
          'signature': 'sig-d1',
        });

        const resultDelta = ToolSearchResultDelta(
          result: [InteractionFunction(name: 'lookup_order')],
          signature: 'sig-d2',
        );
        expect(ToolSearchResultDelta.fromJson(resultDelta.toJson()).toJson(), {
          'type': 'tool_search_result',
          'result': [
            {'type': 'function', 'name': 'lookup_order'},
          ],
          'signature': 'sig-d2',
        });

        // 6. Recursive union schema $defs / $ref resolution per path
        final recursiveUnionSchema = <String, dynamic>{
          r'$ref': r'#/$defs/Root',
          r'$defs': {
            'Shared': {
              'type': 'OBJECT',
              'properties': {
                'a': {'type': 'STRING'},
                'b': {'type': 'STRING'},
              },
            },
            'A': {
              'type': 'OBJECT',
              'properties': {
                's': {r'$ref': r'#/$defs/Shared'},
                'root': {r'$ref': r'#/$defs/Root'},
              },
            },
            'B': {
              'type': 'OBJECT',
              'properties': {
                's': {r'$ref': r'#/$defs/Shared'},
              },
            },
            'Root': {
              'anyOf': [
                {r'$ref': r'#/$defs/A'},
                {r'$ref': r'#/$defs/B'},
              ],
            },
          },
        };
        JsonSchemaTransformer.processSchema(recursiveUnionSchema);
        expect(recursiveUnionSchema, {
          'anyOf': [
            {
              'type': 'OBJECT',
              'properties': {
                's': {
                  'type': 'OBJECT',
                  'properties': {
                    'a': {'type': 'STRING'},
                    'b': {'type': 'STRING'},
                  },
                  'property_ordering': ['a', 'b'],
                },
                'root': <String, dynamic>{},
              },
              'property_ordering': ['s', 'root'],
            },
            {
              'type': 'OBJECT',
              'properties': {
                's': {
                  'type': 'OBJECT',
                  'properties': {
                    'a': {'type': 'STRING'},
                    'b': {'type': 'STRING'},
                  },
                  'property_ordering': ['a', 'b'],
                },
              },
            },
          ],
        });

        final nullableSelfRefSchema = <String, dynamic>{
          r'$ref': r'#/$defs/Node',
          r'$defs': {
            'Node': {
              'type': 'OBJECT',
              'properties': {
                'value': {'type': 'INTEGER'},
                'next': {
                  'anyOf': [
                    {r'$ref': r'#/$defs/Node'},
                    {'type': 'null'},
                  ],
                  'default': null,
                },
              },
            },
          },
        };
        JsonSchemaTransformer.processSchema(nullableSelfRefSchema);
        expect(nullableSelfRefSchema, {
          'type': 'OBJECT',
          'properties': {
            'value': {'type': 'INTEGER'},
            'next': {'default': null, 'nullable': true},
          },
          'property_ordering': ['value', 'next'],
        });
        expect(() => jsonEncode(nullableSelfRefSchema), returnsNormally);
      },
    );

    test(
      'Upstream v3.4.0..v3.6.1 parity: gemini-4-neon, file processing metadata on Part & FunctionResponsePart, McpServer.deferLoading, and Live Interactions auth tokens & events',
      () async {
        // 1. InteractionModels.gemini4Neon
        expect(InteractionModels.gemini4Neon, 'gemini-4-neon');

        // 2. DocumentMetadata, SpreadsheetMetadata, AudioMetadata, and VideoMetadata.contentLayers on Part
        final mediaPart = Part(
          fileData: FileData(
            fileUri: 'gs://bucket/report.pdf',
            mimeType: DocumentMimeTypes.pdf,
          ),
          videoMetadata: VideoMetadata(
            startOffset: '2s',
            endOffset: '12s',
            fps: 1.5,
            contentLayers: const [
              VideoMetadataContentLayer.FRAMES,
              VideoMetadataContentLayer.AUDIO,
              VideoMetadataContentLayer.TRANSCRIPT,
            ],
          ),
          documentMetadata: const DocumentMetadata(
            startPage: 1,
            endPage: 4,
            contentLayers: [
              DocumentMetadataContentLayer.PAGE_IMAGE,
              DocumentMetadataContentLayer.PAGE_TEXT,
            ],
          ),
          spreadsheetMetadata: const SpreadsheetMetadata(
            visibleCells: 'A1:F20',
            sheetIndex: 2,
            contentLayers: [
              SpreadsheetMetadataContentLayer.DATA,
              SpreadsheetMetadataContentLayer.FORMULAS,
              SpreadsheetMetadataContentLayer.VISUAL,
            ],
          ),
          audioMetadata: const AudioMetadata(
            startOffset: '0s',
            endOffset: '45.5s',
          ),
        );
        final reparsedPart = Part.fromJson(
          jsonDecode(jsonEncode(mediaPart.toJson())) as Map<String, dynamic>,
        );
        expect(reparsedPart.videoMetadata?.contentLayers, [
          VideoMetadataContentLayer.FRAMES,
          VideoMetadataContentLayer.AUDIO,
          VideoMetadataContentLayer.TRANSCRIPT,
        ]);
        expect(reparsedPart.documentMetadata?.startPage, 1);
        expect(reparsedPart.documentMetadata?.endPage, 4);
        expect(reparsedPart.documentMetadata?.contentLayers, [
          DocumentMetadataContentLayer.PAGE_IMAGE,
          DocumentMetadataContentLayer.PAGE_TEXT,
        ]);
        expect(reparsedPart.spreadsheetMetadata?.visibleCells, 'A1:F20');
        expect(reparsedPart.spreadsheetMetadata?.sheetIndex, 2);
        expect(reparsedPart.spreadsheetMetadata?.contentLayers, [
          SpreadsheetMetadataContentLayer.DATA,
          SpreadsheetMetadataContentLayer.FORMULAS,
          SpreadsheetMetadataContentLayer.VISUAL,
        ]);
        expect(reparsedPart.audioMetadata?.startOffset, '0s');
        expect(reparsedPart.audioMetadata?.endOffset, '45.5s');

        // Snake-case normalization on Part.fromJson
        final snakePart = Part.fromJson(const {
          'document_metadata': {
            'start_page': 2,
            'end_page': 3,
            'content_layers': ['PAGE_TEXT'],
          },
          'spreadsheet_metadata': {
            'visible_cells': 'B2:D5',
            'sheet_index': 1,
            'content_layers': ['DATA'],
          },
          'audio_metadata': {'start_offset': '5s', 'end_offset': '15s'},
        });
        expect(snakePart.documentMetadata?.startPage, 2);
        expect(snakePart.spreadsheetMetadata?.visibleCells, 'B2:D5');
        expect(snakePart.audioMetadata?.endOffset, '15s');

        // 3. FunctionResponsePart mediaResolution & file processing metadata
        final fnRespPart = FunctionResponsePart.fromUri(
          fileUri: 'gs://bucket/deck.pdf',
          displayName: 'deck.pdf',
          mediaResolution: PartMediaResolution(
            level: PartMediaResolutionLevel.MEDIA_RESOLUTION_HIGH,
            numTokens: 512,
          ),
          documentMetadata: const DocumentMetadata(
            startPage: 1,
            endPage: 2,
            contentLayers: [DocumentMetadataContentLayer.PAGE_IMAGE],
          ),
          spreadsheetMetadata: const SpreadsheetMetadata(
            visibleCells: 'A1:C10',
            sheetIndex: 1,
          ),
          audioMetadata: const AudioMetadata(
            startOffset: '1s',
            endOffset: '9s',
          ),
          videoMetadata: VideoMetadata(
            fps: 2.0,
            contentLayers: const [VideoMetadataContentLayer.FRAMES],
          ),
        );
        final reparsedFnPart = FunctionResponsePart.fromJson(
          jsonDecode(jsonEncode(fnRespPart.toJson())) as Map<String, dynamic>,
        );
        expect(
          reparsedFnPart.mediaResolution?.level,
          PartMediaResolutionLevel.MEDIA_RESOLUTION_HIGH,
        );
        expect(reparsedFnPart.documentMetadata?.endPage, 2);
        expect(reparsedFnPart.spreadsheetMetadata?.visibleCells, 'A1:C10');
        expect(reparsedFnPart.audioMetadata?.endOffset, '9s');
        expect(reparsedFnPart.videoMetadata?.contentLayers, [
          VideoMetadataContentLayer.FRAMES,
        ]);

        // 4. McpServer.deferLoading
        const mcpServer = McpServer(
          name: 'warehouse-tools',
          streamableHttpTransport: StreamableHttpTransport(
            url: 'https://mcp.example.com',
          ),
          deferLoading: true,
        );
        final reparsedMcp = McpServer.fromJson(mcpServer.toJson());
        expect(reparsedMcp.deferLoading, isTrue);
        expect(
          McpServer.fromJson(const {
            'name': 'camel-mcp',
            'deferLoading': true,
          }).deferLoading,
          isTrue,
        );

        // 5. AuthTokensService.createForInteraction & deleteForInteraction
        final recordedRequests = <RecordedRequest>[];
        final recorder = RecordingHttpClient(
          responder: (request) async {
            recordedRequests.add(request);
            if (request.method == 'POST') {
              return http.Response(
                jsonEncode({
                  'auth_token': 'int-token-123',
                  'expires_at': '2026-11-19T15:00:00Z',
                }),
                200,
                headers: const {'content-type': 'application/json'},
              );
            }
            return http.Response('', 200);
          },
        );
        final genAI = GoogleGenAI(
          apiKey: 'test-api-key',
          httpClient: recorder,
          httpOptions: const HttpOptions(
            apiVersion: 'v1beta',
            baseUrl: 'https://example.googleapis.com',
          ),
        );
        final token = await genAI.authTokens.createForInteraction(
          'interaction-42',
          params: const InteractionAuthTokenCreateParams(
            expireTime: '2026-11-19T15:00:00Z',
          ),
        );
        expect(token.authToken, 'int-token-123');
        expect(token.expiresAt, '2026-11-19T15:00:00Z');
        expect(
          recordedRequests.first.uri.toString(),
          'https://example.googleapis.com/v1beta/interactions/interaction-42/auth_tokens?key=test-api-key',
        );
        expect(
          jsonDecode(recordedRequests.first.body),
          {'expire_time': '2026-11-19T15:00:00Z'},
        );

        await genAI.authTokens.deleteForInteraction(
          'interaction-42',
          'int-token-123',
        );
        expect(recordedRequests.last.method, 'DELETE');
        expect(
          recordedRequests.last.uri.toString(),
          'https://example.googleapis.com/v1beta/interactions/interaction-42/auth_tokens/int-token-123?key=test-api-key',
        );
        genAI.close();

        // 6. Live Interactions & World Simulation event round-trips
        const createEvent = CreateInteractionEvent(
          model: InteractionModels.gemini4Neon,
          store: true,
          systemInstruction: 'Be concise.',
        );
        expect(CreateInteractionEvent.fromJson(createEvent.toJson()).toJson(), {
          'event_type': 'interaction.create',
          'model': 'gemini-4-neon',
          'store': true,
          'system_instruction': 'Be concise.',
        });

        const connectEvent = ConnectInteractionEvent(
          id: 'int-1',
          background: true,
        );
        expect(
          ConnectInteractionEvent.fromJson(connectEvent.toJson()).toJson(),
          {
            'event_type': 'interaction.connect',
            'id': 'int-1',
            'background': true,
          },
        );
        expect(
          CompleteInteractionEvent.fromJson(
            const CompleteInteractionEvent().toJson(),
          ).eventType,
          'interaction.complete',
        );
        expect(
          CancelInteractionEvent.fromJson(
            const CancelInteractionEvent().toJson(),
          ).eventType,
          'interaction.cancel',
        );
        expect(
          DisconnectEvent.fromJson(const DisconnectEvent().toJson()).eventType,
          'interaction.disconnect',
        );
        expect(
          LiveInteractionCreatedEvent.fromJson(
            const LiveInteractionCreatedEvent(interactionId: 'int-1').toJson(),
          ).interactionId,
          'int-1',
        );
        expect(
          InteractionConnectedEvent.fromJson(
            const InteractionConnectedEvent().toJson(),
          ).eventType,
          'interaction.connected',
        );
        expect(
          LiveInteractionCompletedEvent.fromJson(
            const LiveInteractionCompletedEvent(
              created: '2026-11-19T12:00:00Z',
              usage: {'total_tokens': 100},
            ).toJson(),
          ).usage?['total_tokens'],
          100,
        );
        expect(
          InteractionCancelledEvent.fromJson(
            const InteractionCancelledEvent(usage: {'total_tokens': 5}).toJson(),
          ).usage?['total_tokens'],
          5,
        );

        const worldSetup = WorldSetupEvent(
          worldPrompt: WorldPromptContent(text: 'A sunlit coastal village'),
          referenceImage: WorldReferenceImage(
            uri: 'gs://bucket/start.png',
            mimeType: 'image/png',
          ),
        );
        expect(WorldSetupEvent.fromJson(worldSetup.toJson()).toJson(), {
          'event_type': 'world_setup',
          'reference_image': {
            'mime_type': 'image/png',
            'uri': 'gs://bucket/start.png',
          },
          'world_prompt': {'text': 'A sunlit coastal village'},
        });

        const actionInput = UserActionInput(
          action: UserActionType.keyDown,
          input: UserActionKey.keyW,
        );
        expect(UserActionInput.fromJson(actionInput.toJson()).toJson(), {
          'event_type': 'user_action',
          'action': 'key_down',
          'input': 'key_w',
        });
      },
    );

    test(
      'Upstream 2026-11-23 parity: TextNormalization on SpeechConfig & SpeakerConfig, and UTF-8 default decoding on text/* responses',
      () {
        // 1. SpeechConfig.textNormalization round-trip and camelCase/lowercase normalization
        final speech = SpeechConfig.fromLiveVoice(
          GeminiLiveVoice.puck,
          languageCode: 'en-US',
          textNormalization: TextNormalization.ENABLED,
        );
        expect(speech.toJson()['text_normalization'], 'ENABLED');

        final reparsedSpeech = SpeechConfig.fromJson(speech.toJson());
        expect(reparsedSpeech.textNormalization, TextNormalization.ENABLED);

        final lowerCamelSpeech = SpeechConfig.fromJson(const {
          'languageCode': 'ko-KR',
          'textNormalization': 'disabled',
        });
        expect(lowerCamelSpeech.languageCode, 'ko-KR');
        expect(lowerCamelSpeech.textNormalization, TextNormalization.DISABLED);

        final promptedSpeech = SpeechConfig.withPromptedVoice(
          input: 'Calm documentary narrator',
          textNormalization: TextNormalization.AUTO,
        );
        expect(promptedSpeech.textNormalization, TextNormalization.AUTO);
        expect(promptedSpeech.toJson()['text_normalization'], 'AUTO');

        // 2. SpeakerConfig with speakers & text_normalization
        final speakerConfig = SpeakerConfig(
          speakers: [speech],
          textNormalization: 'enabled',
        );
        final reparsedSpeaker = SpeakerConfig.fromJson(speakerConfig.toJson());
        expect(reparsedSpeaker.textNormalization, 'enabled');
        expect(reparsedSpeaker.speakers?.single.voice, 'Puck');
        expect(
          SpeakerConfig.fromJson(const {
            'textNormalization': TextNormalization.DISABLED,
          }).textNormalization,
          'disabled',
        );

        // 3. UTF-8 default decoding on text/* HTTP responses without explicit charset
        final textResponse = http.Response.bytes(
          utf8.encode('안녕 café 🎉'),
          200,
          headers: const {'content-type': 'text/plain'},
        );
        expect(ApiClient.decodeResponseBody(textResponse), '안녕 café 🎉');
      },
    );

    test(
      'Upstream 2026-11-24 parity: HttpRetryOptions retries timeouts, transport/credential errors, and transient HTTP status codes',
      () async {
        // 1. HttpRetryOptions defaults, zero-delay preservation, and attempts==0 -> 1
        final parsedOptions = HttpRetryOptions.fromJson(const {
          'attempts': 0,
          'initialDelay': 0.0,
          'maxDelay': 0.0,
          'expBase': 2.0,
          'jitter': 0.0,
          'httpStatusCodes': [429, 503],
        });
        expect(parsedOptions.effectiveAttempts, 1);
        expect(parsedOptions.effectiveInitialDelay, 0.0);
        expect(parsedOptions.effectiveMaxDelay, 0.0);
        expect(parsedOptions.effectiveJitter, 0.0);
        expect(parsedOptions.effectiveHttpStatusCodes, [429, 503]);
        expect(ApiClient.computeRetryDelay(parsedOptions, 0), Duration.zero);

        // 2. Retries TimeoutException, ClientException (including credential refresh), and 503
        var tokenAttempts = 0;
        var httpAttempts = 0;
        final retryRecorder = RecordingHttpClient(
          responder: (request) async {
            httpAttempts += 1;
            if (httpAttempts == 1) {
              throw dart_async.TimeoutException('request timed out');
            }
            if (httpAttempts == 2) {
              return http.Response(
                '{"error":{"code":503,"message":"unavailable"}}',
                503,
                headers: const {'content-type': 'application/json'},
              );
            }
            return http.Response(
              '{"ok":true}',
              200,
              headers: const {'content-type': 'application/json'},
            );
          },
        );
        final retryClient = ApiClient(
          apiKey: '',
          httpClient: retryRecorder,
          credentials: GenAICredentials(
            tokenProvider: () async {
              tokenAttempts += 1;
              if (tokenAttempts == 1) {
                throw http.ClientException('temporary token refresh network drop');
              }
              return 'fresh-token';
            },
          ),
          httpOptions: HttpOptions(
            retryOptions: const HttpRetryOptions(
              attempts: 5,
              initialDelay: 0.0,
              maxDelay: 0.0,
              jitter: 0.0,
            ).toJson(),
          ),
        );

        final retryResult = await retryClient.post('models', const {'ping': 1});
        expect(retryResult, {'ok': true});
        // 1 credential transport failure + 1 HTTP timeout + 1 HTTP 503 + 1 HTTP 200
        expect(tokenAttempts, 4);
        expect(httpAttempts, 3);

        // 3. Non-retryable 400 ApiClientError fails immediately without retry
        var badRequestAttempts = 0;
        final nonRetryRecorder = RecordingHttpClient(
          responder: (request) async {
            badRequestAttempts += 1;
            return http.Response(
              '{"error":{"code":400,"message":"invalid argument"}}',
              400,
              headers: const {'content-type': 'application/json'},
            );
          },
        );
        final nonRetryClient = ApiClient(
          apiKey: 'test-key',
          httpClient: nonRetryRecorder,
          httpOptions: HttpOptions(
            retryOptions: const HttpRetryOptions(
              attempts: 4,
              initialDelay: 0.0,
              jitter: 0.0,
            ).toJson(),
          ),
        );
        await expectLater(
          () => nonRetryClient.get('models'),
          throwsA(isA<ApiClientError>()),
        );
        expect(badRequestAttempts, 1);

        retryClient.close();
        nonRetryClient.close();
      },
    );

    test(
      'Upstream 2026-11-26 parity: Part.fromFunctionResponse id propagation, GeminiLiveToolRegistry call id handling, and WorldReferenceImage.fromBytes',
      () async {
        // 1. Part.fromFunctionResponse with id, multimodal parts, scheduling, willContinue
        final partWithId = Part.fromFunctionResponse(
          name: 'func',
          response: const {'response': 'value'},
          id: 'call_1',
          parts: [
            FunctionResponsePart.fromBytes(
              data: const [1, 2, 3],
              mimeType: 'image/png',
            ),
          ],
          scheduling: FunctionResponseScheduling.WHEN_IDLE,
          willContinue: true,
        );
        expect(partWithId.functionResponse?.id, 'call_1');
        expect(partWithId.functionResponse?.name, 'func');
        expect(partWithId.functionResponse?.response, {'response': 'value'});
        expect(partWithId.functionResponse?.parts?.length, 1);
        expect(
          partWithId.functionResponse?.scheduling,
          FunctionResponseScheduling.WHEN_IDLE,
        );
        expect(partWithId.functionResponse?.willContinue, isTrue);

        // 2. GeminiLiveToolRegistry preserves distinct FunctionCall.id on success & error
        final registry = GeminiLiveToolRegistry([
          GeminiLiveFunctionTool(
            name: 'func_under_test',
            description: 'Increments integer input.',
            handler: (args) {
              final a = args['a'] as int;
              if (a < 0) {
                throw StateError('negative input');
              }
              return {'result': a + 1};
            },
          ),
        ]);
        final toolParts = await registry.callTool([
          FunctionCall(id: 'call_1', name: 'func_under_test', args: {'a': 1}),
          FunctionCall(id: 'call_2', name: 'func_under_test', args: {'a': 2}),
          FunctionCall(id: 'call_err', name: 'func_under_test', args: {'a': -1}),
        ]);
        expect(toolParts.length, 3);
        expect(toolParts[0].functionResponse?.id, 'call_1');
        expect(toolParts[0].functionResponse?.name, 'func_under_test');
        expect(toolParts[0].functionResponse?.response, {'result': 2});
        expect(toolParts[1].functionResponse?.id, 'call_2');
        expect(toolParts[1].functionResponse?.response, {'result': 3});
        expect(toolParts[2].functionResponse?.id, 'call_err');
        expect(
          toolParts[2].functionResponse?.response?['error'] as String?,
          contains('negative input'),
        );

        // 3. WorldReferenceImage.fromBytes and raw byte/base64 fromJson handling
        final rawBytes = utf8.encode('fake-png-bytes');
        final expectedB64 = base64Encode(rawBytes);
        final imgFromBytes = WorldReferenceImage.fromBytes(
          bytes: rawBytes,
          mimeType: 'image/png',
        );
        expect(imgFromBytes.data, expectedB64);
        expect(imgFromBytes.mimeType, 'image/png');

        final imgFromRawJson = WorldReferenceImage.fromJson({
          'data': rawBytes,
          'mimeType': 'image/png',
        });
        expect(imgFromRawJson.data, expectedB64);
        expect(imgFromRawJson.mimeType, 'image/png');

        final imgFromB64Json = WorldReferenceImage.fromJson({
          'data': expectedB64,
          'mime_type': 'image/png',
        });
        expect(imgFromB64Json.data, expectedB64);
      },
    );

    test(
      'Upstream 2026-12-02 parity: SystemInputStep, InteractionRequiresReconnectionEvent, ToolConfig.includeServerSideToolInvocations, and ToolCall/ToolResponse camelCase toolType',
      () {
        // 1. SystemInputStep round-trip (snake_case and camelCase)
        const systemStep = SystemInputStep(
          content: [
            {'type': 'text', 'text': 'New developer rule'},
          ],
          addedTools: [
            {'type': 'retrieval'},
          ],
          removedTools: [
            {'type': 'google_search'},
          ],
        );
        expect(SystemInputStep.fromJson(systemStep.toJson()).toJson(), {
          'type': 'system_input',
          'content': [
            {'type': 'text', 'text': 'New developer rule'},
          ],
          'added_tools': [
            {'type': 'retrieval'},
          ],
          'removed_tools': [
            {'type': 'google_search'},
          ],
        });
        final camelSystemStep = SystemInputStep.fromJson(const {
          'addedTools': [
            {'type': 'code_execution'},
          ],
          'removedTools': [
            {'type': 'url_context'},
          ],
        });
        expect(camelSystemStep.type, 'system_input');
        expect(camelSystemStep.addedTools?.single['type'], 'code_execution');
        expect(camelSystemStep.removedTools?.single['type'], 'url_context');

        // 2. InteractionRequiresReconnectionEvent & LiveInteractionEventTypes
        const reqReconnect = InteractionRequiresReconnectionEvent();
        expect(
          InteractionRequiresReconnectionEvent.fromJson(
            reqReconnect.toJson(),
          ).eventType,
          'interaction.requires_reconnection',
        );
        expect(
          LiveInteractionEventTypes.isTerminalServerEvent(
            LiveInteractionEventTypes.interactionRequiresReconnection,
          ),
          isFalse,
        );
        expect(
          LiveInteractionEventTypes.isTerminalServerEvent(
            LiveInteractionEventTypes.interactionCompleted,
          ),
          isTrue,
        );
        expect(
          LiveInteractionEventTypes.isTerminalServerEvent(
            LiveInteractionEventTypes.interactionCanceled,
          ),
          isTrue,
        );
        expect(
          LiveInteractionEventTypes.isTerminalServerEvent(
            LiveInteractionEventTypes.interactionCancelled,
          ),
          isTrue,
        );
        expect(
          LiveInteractionEventTypes.isReconnectionCleanClose(
            reconnectionRequested: true,
            closeCode: 1000,
          ),
          isTrue,
        );
        expect(
          LiveInteractionEventTypes.isReconnectionCleanClose(
            reconnectionRequested: true,
            closeCode: 1006,
          ),
          isFalse,
        );
        expect(
          LiveInteractionEventTypes.isReconnectionCleanClose(
            reconnectionRequested: true,
            closeCode: 1000,
            connectionError: StateError('boom'),
          ),
          isFalse,
        );

        // 3. ToolConfig.includeServerSideToolInvocations & ToolCall/ToolResponse camelCase toolType
        const toolConfig = ToolConfig(
          functionCallingConfig: {'mode': 'AUTO'},
          retrievalConfig: {'latLng': {'latitude': 37.5, 'longitude': 127.0}},
          includeServerSideToolInvocations: true,
        );
        expect(ToolConfig.fromJson(toolConfig.toJson()).toJson(), {
          'function_calling_config': {'mode': 'AUTO'},
          'retrieval_config': {
            'latLng': {'latitude': 37.5, 'longitude': 127.0},
          },
          'include_server_side_tool_invocations': true,
        });
        expect(
          ToolConfig.fromJson(const {
            'functionCallingConfig': {'mode': 'ANY'},
            'retrievalConfig': {'languageCode': 'ko'},
            'includeServerSideToolInvocations': true,
          }).includeServerSideToolInvocations,
          isTrue,
        );

        final camelToolCall = ToolCall.fromJson(const {
          'id': 'tc-1',
          'toolType': 'GOOGLE_SEARCH_WEB',
          'args': {'query': 'flutter'},
        });
        expect(camelToolCall.toolType, ToolType.GOOGLE_SEARCH_WEB);

        final camelToolResponse = ToolResponse.fromJson(const {
          'id': 'tc-1',
          'toolType': 'GOOGLE_SEARCH_WEB',
          'response': {'results': []},
        });
        expect(camelToolResponse.toolType, ToolType.GOOGLE_SEARCH_WEB);
      },
    );

    test(
      'Upstream 2026-12-03 (v3.7.0) parity: HTTP 529 default retry & ApiServerError, GenerationConfig.streamFunctionCallArguments, and isDefaultApiVersion',
      () async {
        // 1. HTTP 529 & 429 are retried by default, and exhausted 529 throws ApiServerError
        expect(HttpRetryOptions.defaultHttpStatusCodes, containsAll([429, 529]));

        var retry529Attempts = 0;
        final retry529Recorder = RecordingHttpClient(
          responder: (request) async {
            retry529Attempts += 1;
            if (retry529Attempts == 1) {
              return http.Response(
                '{"error":{"code":529,"message":"overloaded"}}',
                529,
                headers: const {'content-type': 'application/json'},
              );
            }
            if (retry529Attempts == 2) {
              return http.Response(
                '{"error":{"code":429,"message":"rate limited"}}',
                429,
                headers: const {'content-type': 'application/json'},
              );
            }
            return http.Response(
              '{"ok":true}',
              200,
              headers: const {'content-type': 'application/json'},
            );
          },
        );
        final retry529Client = ApiClient(
          apiKey: 'test-key',
          httpClient: retry529Recorder,
          httpOptions: HttpOptions(
            retryOptions: const HttpRetryOptions(
              attempts: 4,
              initialDelay: 0.0,
              jitter: 0.0,
            ).toJson(),
          ),
        );
        expect(await retry529Client.get('models'), {'ok': true});
        expect(retry529Attempts, 3);
        retry529Client.close();

        final exhausted529Client = ApiClient(
          apiKey: 'test-key',
          httpClient: RecordingHttpClient(
            responder: (request) async => http.Response(
              '{"error":{"code":529,"message":"still overloaded"}}',
              529,
              headers: const {'content-type': 'application/json'},
            ),
          ),
          httpOptions: HttpOptions(
            retryOptions: const HttpRetryOptions(
              attempts: 2,
              initialDelay: 0.0,
              jitter: 0.0,
            ).toJson(),
          ),
        );
        await expectLater(
          () => exhausted529Client.get('models'),
          throwsA(
            isA<ApiServerError>().having(
              (e) => e.statusCode,
              'statusCode',
              529,
            ),
          ),
        );
        exhausted529Client.close();

        // 2. GenerationConfig.streamFunctionCallArguments
        final genConfig = GenerationConfig(streamFunctionCallArguments: true);
        expect(genConfig.toJson()['stream_function_call_arguments'], isTrue);
        expect(
          GenerationConfig.fromJson(
            genConfig.toJson(),
          ).streamFunctionCallArguments,
          isTrue,
        );
        expect(
          GenerationConfig.fromJson(const {
            'streamFunctionCallArguments': false,
          }).streamFunctionCallArguments,
          isFalse,
        );

        // 3. isDefaultApiVersion on ApiClient & GoogleGenAI
        final defaultGenAI = GoogleGenAI(apiKey: 'test-key');
        expect(defaultGenAI.isDefaultApiVersion, isTrue);
        defaultGenAI.close();

        final configuredByParam = GoogleGenAI(
          apiKey: 'test-key',
          apiVersion: 'v1',
        );
        expect(configuredByParam.isDefaultApiVersion, isFalse);
        configuredByParam.close();

        final configuredByOpts = ApiClient(
          apiKey: 'test-key',
          httpOptions: const HttpOptions(apiVersion: 'v1alpha'),
        );
        expect(configuredByOpts.isDefaultApiVersion, isFalse);
        configuredByOpts.close();

        expect(
          ApiClient.hasConfiguredApiVersion(
            environmentOverride: const {'GOOGLE_GENAI_API_VERSION': 'beta'},
          ),
          isTrue,
        );
        expect(
          ApiClient.hasConfiguredApiVersion(environmentOverride: const {}),
          isFalse,
        );
      },
    );

    test(
      'Upstream 2026-12-05 parity: UsageMetadata.serviceTier case-insensitive parsing, GeminiTokenUsageTracker.serviceTier, and Interactions/Decisions inline binary data encoding',
      () async {
        // 1. UsageMetadata.serviceTier case-insensitive parsing (camelCase & snake_case)
        expect(
          UsageMetadata.fromJson(const {'serviceTier': 'PRIORITY'}).serviceTier,
          ServiceTier.PRIORITY,
        );
        expect(
          UsageMetadata.fromJson(const {'service_tier': 'STANDARD'}).serviceTier,
          ServiceTier.STANDARD,
        );
        expect(
          UsageMetadata.fromJson(const {'service_tier': 'flex'}).serviceTier,
          ServiceTier.FLEX,
        );
        expect(
          UsageMetadata.fromJson(const {'serviceTier': 'DEFERRED'}).serviceTier,
          ServiceTier.DEFERRED,
        );
        expect(
          UsageMetadata.fromJson(const {'service_tier': 'unspecified'}).serviceTier,
          ServiceTier.UNSPECIFIED,
        );
        expect(UsageMetadata.fromJson(const {}).serviceTier, isNull);

        // 2. GeminiTokenUsageTracker tracks serviceTier and resets it
        final tracker = GeminiTokenUsageTracker();
        var notifications = 0;
        tracker.addListener(() => notifications += 1);
        expect(tracker.serviceTier, isNull);

        tracker.recordUsage(
          UsageMetadata.fromJson(const {
            'promptTokenCount': 10,
            'responseTokenCount': 5,
            'totalTokenCount': 15,
            'service_tier': 'PRIORITY',
          }),
        );
        expect(tracker.serviceTier, ServiceTier.PRIORITY);
        expect(notifications, 1);

        tracker.reset();
        expect(tracker.serviceTier, isNull);

        // 3. encodeBase64FileInput with bytes, Uint8List, ByteData slice, String, and edge cases
        final rawBytes = <int>[0x00, 0xfb, 0xff, 0xfe, 0x89, 0x50, 0x4e, 0x47];
        final encodedBytes = base64Encode(rawBytes);
        expect(encodeBase64FileInput(null), isNull);
        expect(encodeBase64FileInput(encodedBytes), encodedBytes);
        expect(encodeBase64FileInput(rawBytes), encodedBytes);
        expect(encodeBase64FileInput(Uint8List.fromList(rawBytes)), encodedBytes);

        final paddedBuffer = Uint8List.fromList([0xaa, ...rawBytes, 0xbb]);
        final slicedView = ByteData.sublistView(paddedBuffer, 1, 1 + rawBytes.length);
        expect(encodeBase64FileInput(slicedView), encodedBytes);

        // Base64-looking raw bytes are still encoded rather than passed through
        expect(encodeBase64FileInput(utf8.encode('YWJj')), 'WVdKag==');
        expect(encodeBase64FileInput(const <int>[]), '');
        expect(() => encodeBase64FileInput(Int32List(2)), throwsArgumentError);

        // 4. ImageContent, DocumentContent, AudioContent, VideoContent round-trips
        final image = ImageContent.fromBytes(
          bytes: Uint8List.fromList(rawBytes),
          mimeType: 'image/png',
          resolution: 'MEDIA_RESOLUTION_HIGH',
        );
        expect(image.data, encodedBytes);
        expect(image.bytes, Uint8List.fromList(rawBytes));
        expect(ImageContent.fromJson(image.toJson()).toJson(), {
          'type': 'image',
          'data': encodedBytes,
          'mime_type': 'image/png',
          'resolution': 'MEDIA_RESOLUTION_HIGH',
        });

        final doc = DocumentContent(
          data: slicedView,
          mimeType: 'application/pdf',
          processing: const DocumentStaticMediaProcessing(
            pageOptions: PageProcessingOptions(
              contentLayers: [PageContentLayer.pageText],
              startPage: 1,
              endPage: 3,
            ),
          ),
        );
        expect(doc.data, encodedBytes);
        expect(DocumentContent.fromJson(doc.toJson()).toJson(), {
          'type': 'document',
          'data': encodedBytes,
          'mime_type': 'application/pdf',
          'processing': {
            'type': 'static',
            'page_options': {
              'content_layers': ['page_text'],
              'start_page': 1,
              'end_page': 3,
            },
          },
        });

        final audio = AudioContent(
          data: rawBytes,
          mimeType: 'audio/wav',
          channels: 1,
          sampleRate: 16000,
          processing: const AudioStaticMediaProcessing(
            startOffset: '0s',
            endOffset: '5s',
          ),
        );
        expect(AudioContent.fromJson(audio.toJson()).toJson(), {
          'type': 'audio',
          'channels': 1,
          'data': encodedBytes,
          'mime_type': 'audio/wav',
          'processing': {
            'type': 'static',
            'start_offset': '0s',
            'end_offset': '5s',
          },
          'sample_rate': 16000,
        });

        final video = VideoContent(
          data: encodedBytes,
          mimeType: 'video/mp4',
          name: 'clip',
          processing: const StaticMediaProcessing(
            contentLayers: [VideoContentLayer.frames],
            fps: 1.0,
          ),
        );
        expect(VideoContent.fromJson(video.toJson()).toJson(), {
          'type': 'video',
          'data': encodedBytes,
          'mime_type': 'video/mp4',
          'name': 'clip',
          'processing': {
            'type': 'static',
            'content_layers': ['frames'],
            'fps': 1.0,
          },
        });

        // 5. DecisionsService.create sends inline binary data as base64 ASCII strings
        final recorder = RecordingHttpClient(
          responder: (request) async => http.Response(
            jsonEncode({
              'answers': {
                'has_diagram': {
                  'type': 'noul',
                  'noul': 0.92,
                  'confidence': 0.92,
                },
              },
            }),
            200,
            headers: const {'content-type': 'application/json'},
          ),
        );
        final client = GoogleGenAI(apiKey: 'test-key', httpClient: recorder);
        final decisionResponse = await client.decisions.create(
          CreateDecisionRequest(
            model: 'decisions-prerelease',
            input: [
              ImageContent(data: rawBytes, mimeType: 'image/png'),
              {
                'type': 'document',
                'data': Uint8List.fromList(rawBytes),
                'mime_type': 'application/pdf',
              },
              {'type': 'text', 'text': 'Describe these files.'},
            ],
            questions: {
              'has_diagram': const NoulQuestion(
                instructions: 'Does the input contain a diagram?',
              ),
            },
          ),
        );
        expect(
          (decisionResponse.answers?['has_diagram'] as NoulAnswer).noul,
          0.92,
        );
        final sentBody =
            jsonDecode(recorder.requests.single.body) as Map<String, dynamic>;
        expect(sentBody['input'], [
          {'type': 'image', 'data': encodedBytes, 'mime_type': 'image/png'},
          {
            'type': 'document',
            'data': encodedBytes,
            'mime_type': 'application/pdf',
          },
          {'type': 'text', 'text': 'Describe these files.'},
        ]);
        client.close();
      },
    );

    test(
      'Live parity: InteractionsService WebSocket client, LiveMusicService httpOptions/credentials, streamFunctionCallArguments propagation, and LiveSession.startStream',
      () async {
        // 1. InteractionsService.connect URL, headers, initial event, send/receive, terminal & reconnection
        Uri? capturedUri;
        Map<String, dynamic>? capturedHeaders;
        late FakeWebSocketChannel interactionChannel;

        final interactionClient = GoogleGenAI(
          apiKey: 'auth_tokens/ephemeral-123',
          apiVersion: 'v1alpha',
          httpOptions: const HttpOptions(
            baseUrl: 'https://custom-interactions.example.com/proxy',
            headers: {'x-custom-header': 'custom-val'},
          ),
        );
        expect(interactionClient.interactions.authTokens, same(interactionClient.authTokens));

        final interactionsSvc = InteractionsService(
          apiKey: 'auth_tokens/ephemeral-123',
          apiVersion: 'v1alpha',
          httpOptions: interactionClient.httpOptions,
          authTokens: interactionClient.authTokens,
          supportsHeaders: true,
          connector: (uri, headers) async {
            capturedUri = uri;
            capturedHeaders = headers;
            interactionChannel = FakeWebSocketChannel();
            return interactionChannel;
          },
        );

        final conn = await interactionsSvc.connect(
          'ixn-42',
          extraHeaders: {'X-Custom-Header': 'override-val'},
          apiRevision: '2026-12',
        );
        expect(
          capturedUri.toString(),
          'wss://custom-interactions.example.com/proxy/v1alpha/interactions/live',
        );
        expect(capturedHeaders?['x-goog-api-key'], 'auth_tokens/ephemeral-123');
        expect(capturedHeaders?['X-Custom-Header'], 'override-val');
        expect(capturedHeaders?['api-revision'], '2026-12');
        expect(capturedHeaders?.containsKey('authorization'), isFalse);

        // Initial interaction.connect frame sent automatically
        expect(
          jsonDecode(interactionChannel.sentMessages.single as String),
          {'event_type': 'interaction.connect', 'id': 'ixn-42'},
        );

        // Buffered events pushed before receive() is listened to, including batched events
        interactionChannel.emit(
          jsonEncode({
            'events': [
              {'event_type': 'interaction.connected', 'id': 'ixn-42'},
              {'event_type': 'output', 'text': 'hello'},
            ],
          }),
        );
        interactionChannel.emit(
          utf8.encode(jsonEncode({'event_type': 'interaction.completed'})),
        );

        final receivedEvents = await conn.receive().toList();
        expect(receivedEvents.map((e) => e['event_type']).toList(), [
          'interaction.connected',
          'output',
          'interaction.completed',
        ]);
        expect(conn.isTerminal, isTrue);

        // Sending on a terminal connection throws StateError (except idempotent cancel)
        await expectLater(conn.send('hi'), throwsStateError);
        await conn.cancel();

        // Browser (supportsHeaders: false) query auth_token mode + validation
        Uri? browserUri;
        Map<String, dynamic>? browserHeaders;
        final browserSvc = InteractionsService(
          apiKey: 'auth_tokens/browser-tok',
          apiVersion: 'v1alpha',
          authTokens: interactionClient.authTokens,
          supportsHeaders: false,
          connector: (uri, headers) async {
            browserUri = uri;
            browserHeaders = headers;
            return FakeWebSocketChannel();
          },
        );
        final browserConn = await browserSvc.connect('ixn-browser');
        expect(
          browserUri.toString(),
          'wss://generativelanguage.googleapis.com/v1alpha/interactions/live?auth_token=auth_tokens%2Fbrowser-tok',
        );
        expect(browserHeaders?.containsKey('x-goog-api-key'), isFalse);

        // send(String), typed event, batched events, complete(), detach()
        await browserConn.send('Hello world');
        await browserConn.send(
          const UserActionInput(
            action: UserActionType.keyDown,
            input: UserActionKey.keyW,
          ),
        );
        await browserConn.send([
          const WorldSetupEvent(worldPrompt: 'Forest'),
          const CompleteInteractionEvent(),
        ]);
        await browserConn.complete();
        await expectLater(browserConn.send([]), throwsArgumentError);
        await browserConn.detach();
        expect(browserConn.isDetached, isTrue);

        // Reconnection flow: interaction.requires_reconnection + close 1000 ends cleanly
        final reconnectChannel = FakeWebSocketChannel();
        final reconnectConn = InteractionWebSocketConnection.forTesting(
          'ixn-reconnect',
          reconnectChannel,
        );
        reconnectChannel.emit(
          jsonEncode({'event_type': 'interaction.requires_reconnection'}),
        );
        await reconnectChannel.finish(1000, 'reconnecting');
        final reconnectEvents = await reconnectConn.receive().toList();
        expect(reconnectEvents, [
          {'event_type': 'interaction.requires_reconnection'},
        ]);
        expect(reconnectConn.isReconnectionRequested, isTrue);
        expect(reconnectConn.isTerminal, isTrue);

        // Unexpected close fails receive() with ApiWebSocketError(closeCode: 1006)
        final failChannel = FakeWebSocketChannel();
        final failConn = InteractionWebSocketConnection.forTesting(
          'ixn-fail',
          failChannel,
        );
        await failChannel.finish(1006, 'dropped');
        await expectLater(
          failConn.receive().toList(),
          throwsA(
            isA<ApiWebSocketError>().having((e) => e.closeCode, 'closeCode', 1006),
          ),
        );

        // Protocol error (missing event_type) fails with ApiWebSocketError
        final protoChannel = FakeWebSocketChannel();
        final protoConn = InteractionWebSocketConnection.forTesting(
          'ixn-proto',
          protoChannel,
        );
        protoChannel.emit(jsonEncode({'foo': 'bar'}));
        await expectLater(
          protoConn.receive().toList(),
          throwsA(isA<ApiWebSocketError>()),
        );

        interactionClient.close();

        // 2. LiveMusicService retains httpOptions & credentials, and connect() is disabled
        var musicConnectorCalled = false;
        final musicSvc = LiveMusicService(
          apiKey: '',
          httpOptions: const HttpOptions(
            baseUrl: 'https://music-proxy.example.com/v1',
            apiVersion: 'v1alpha',
            headers: {'x-music-custom': 'yes'},
          ),
          credentials: GenAICredentials(
            tokenProvider: () async => 'music-bearer',
            quotaProjectId: 'quota-proj',
          ),
          connector: (uri, headers) async {
            musicConnectorCalled = true;
            return FakeWebSocketChannel();
          },
        );
        expect(musicSvc.httpOptions?.baseUrl, 'https://music-proxy.example.com/v1');
        expect(musicSvc.credentials?.quotaProjectId, 'quota-proj');
        await expectLater(
          musicSvc.connect(
            LiveMusicConnectParameters(callbacks: LiveMusicCallbacks()),
          ),
          throwsA(
            isA<UnsupportedError>().having(
              (e) => e.message,
              'message',
              LiveMusicService.unsupportedErrorMessage,
            ),
          ),
        );
        expect(musicConnectorCalled, isFalse);

        // 3. streamFunctionCallArguments propagation across LiveConnectConfig & AuthTokensService
        final liveConfig = LiveConnectConfig(
          responseModalities: const [Modality.AUDIO],
          streamFunctionCallArguments: true,
        );
        final setupMsg = LiveService.buildSetupMessage(
          LiveConnectParameters(
            model: LiveModels.gemini38Live,
            config: liveConfig,
          ),
        );
        expect(setupMsg.setup?.generationConfig?.streamFunctionCallArguments, isTrue);

        final tokenRecorder = RecordingHttpClient(
          responder: (request) async => http.Response(
            jsonEncode({'name': 'auth_tokens/tok-1'}),
            200,
            headers: const {'content-type': 'application/json'},
          ),
        );
        final tokenClient = GoogleGenAI(
          apiKey: 'master-key',
          httpClient: tokenRecorder,
        );
        await tokenClient.authTokens.create(
          CreateAuthTokenConfig(
            liveConnectConstraints: LiveConnectConstraints(
              model: LiveModels.gemini38Live,
              config: liveConfig,
            ),
          ),
        );
        final tokenReqBody =
            jsonDecode(tokenRecorder.requests.single.body) as Map<String, dynamic>;
        expect(
          ((tokenReqBody['bidiGenerateContentSetup']
                  as Map<String, dynamic>)['generationConfig']
              as Map<String, dynamic>)['stream_function_call_arguments'],
          isTrue,
        );
        tokenClient.close();

        // 4. LiveSession.startStream pipes binary chunks & yields server messages
        final streamChannel = FakeWebSocketChannel();
        final streamSession = LiveSession.forTesting(streamChannel);
        final inputController = dart_async.StreamController<List<int>>();
        final receivedFromStartStream = <LiveServerMessage>[];

        final sub = streamSession
            .startStream(
              stream: inputController.stream,
              mimeType: 'audio/pcm',
            )
            .listen(receivedFromStartStream.add);

        inputController.add(<int>[1, 2, 3, 4]);
        await pumpEventQueue();
        streamChannel.emit(
          jsonEncode({
            'serverContent': {
              'modelTurn': {
                'parts': [
                  {'text': 'chunk-ack'},
                ],
              },
            },
          }),
        );
        await pumpEventQueue();
        await inputController.close();
        await pumpEventQueue();
        await sub.cancel();

        expect(streamChannel.sentMessages.length, 1);
        final sentRealtime =
            jsonDecode(streamChannel.sentMessages.single as String)
                as Map<String, dynamic>;
        expect(
          ((sentRealtime['realtimeInput']
                  as Map<String, dynamic>)['mediaChunks']
              as List<dynamic>).single,
          {
            'mimeType': 'audio/pcm',
            'data': base64Encode(<int>[1, 2, 3, 4]),
          },
        );
        expect(receivedFromStartStream.single.text, 'chunk-ack');
        await streamSession.close();
      },
    );

    test(
      'Upstream 2026-12-11 (v3.8.0/v3.9.0) parity: ImageMetadata/ImageConfig/citations, WordInfo.languageCode, gemini-nano-banana-3, RequestCacheControl, validateUrlPathParameter, GenAICredentials redaction, and 3.9.0 telemetry',
      () async {
        // 1. Part.imageMetadata & ImageMetadata round-trip (camelCase & snake_case)
        final part = Part(
          inlineData: Blob(mimeType: 'image/png', data: 'AQID'),
          imageMetadata: const ImageMetadata(
            referenceType: ImageReferenceType.MASK,
          ),
        );
        final partJson = part.toJson();
        expect(partJson['imageMetadata'], {'reference_type': 'MASK'});
        final reparsedPart = Part.fromJson(const {
          'inline_data': {'mimeType': 'image/png', 'data': 'AQID'},
          'image_metadata': {'referenceType': 'base_image'},
        });
        expect(
          reparsedPart.imageMetadata?.referenceType,
          ImageReferenceType.BASE_IMAGE,
        );

        // 2. ImageConfig, ImageResponseFormat, ImageUrlCitation, ImageAnnotationDelta, ImageContent.annotations
        final imageConfig = ImageConfig(
          aspectRatio: '16:9',
          imageSize: '8K',
          personGeneration: 'allow_adult',
          prominentPeople: 'block',
          background: ImageBackground.TRANSPARENT,
          task: ImageTask.UPSCALE,
        );
        expect(ImageConfig.fromJson(imageConfig.toJson()).toJson(), {
          'aspect_ratio': '16:9',
          'image_size': '8K',
          'person_generation': 'allow_adult',
          'prominent_people': 'block',
          'background': 'transparent',
          'task': 'upscale',
        });

        final responseFormat = ImageResponseFormat(
          aspectRatio: '1:1',
          background: 'opaque',
          delivery: 'inline',
          gcsUri: 'gs://bucket/out.png',
          imageSize: '8K',
          mimeType: 'image/png',
        );
        expect(
          ImageResponseFormat.fromJson(responseFormat.toJson()).toJson(),
          {
            'aspect_ratio': '1:1',
            'background': 'opaque',
            'delivery': 'inline',
            'gcs_uri': 'gs://bucket/out.png',
            'image_size': '8K',
            'mime_type': 'image/png',
          },
        );

        final annotatedImage = ImageContent(
          data: <int>[1, 2, 3],
          mimeType: 'image/png',
          annotations: [
            const ImageMetadata(referenceType: ImageReferenceType.BASE_IMAGE),
            const ImageUrlCitation(
              url: 'https://example.com/page',
              title: 'Example Page',
              imageUrl: 'https://example.com/img.png',
            ),
          ],
        );
        final reparsedImage = ImageContent.fromJson(annotatedImage.toJson());
        expect(reparsedImage.annotations?.length, 2);
        expect(
          (reparsedImage.annotations?[0] as ImageMetadata).referenceType,
          ImageReferenceType.BASE_IMAGE,
        );
        expect(
          (reparsedImage.annotations?[1] as ImageUrlCitation).imageUrl,
          'https://example.com/img.png',
        );

        final annotationDelta = ImageAnnotationDelta.fromJson(const {
          'type': 'image_annotation_delta',
          'annotations': [
            {
              'type': 'url_citation',
              'url': 'https://example.com',
              'image_url': 'https://example.com/thumb.png',
            },
          ],
        });
        expect(annotationDelta.toJson()['annotations'], [
          {
            'type': 'url_citation',
            'url': 'https://example.com',
            'image_url': 'https://example.com/thumb.png',
          },
        ]);

        // 3. WordInfo.languageCode
        final wordInfo = WordInfo.fromJson(const {
          'word': 'hola',
          'start_offset': '0.1s',
          'end_offset': '0.4s',
          'language_code': 'es',
        });
        expect(wordInfo.word, 'hola');
        expect(wordInfo.startOffset, '0.1s');
        expect(wordInfo.endOffset, '0.4s');
        expect(wordInfo.languageCode, 'es');

        // 4. InteractionModels.geminiNanoBanana3
        expect(InteractionModels.geminiNanoBanana3, 'gemini-nano-banana-3');

        // 5. RequestCacheControl & GenerationConfig.cacheControl
        final genConfig = GenerationConfig(
          cacheControl: const RequestCacheControl(
            mode: RequestCacheControlMode.OFF,
          ),
        );
        expect(genConfig.toJson()['cache_control'], {'mode': 'OFF'});
        expect(
          GenerationConfig.fromJson(const {
            'cacheControl': {'mode': 'off'},
          }).cacheControl?.mode,
          RequestCacheControlMode.OFF,
        );

        // 6. ApiClient.validateUrlPathParameter & service wiring
        expect(
          () => ApiClient.validateUrlPathParameter('id', 'blob..v1.png'),
          returnsNormally,
        );
        for (final unsafe in const [
          '../models',
          '%2e%2e/models',
          '..;jsessionid=1',
          r'a\b',
          'id?x=1',
          'id#frag',
          '%252e%252e',
          'bad\nid',
        ]) {
          expect(
            () => ApiClient.validateUrlPathParameter('id', unsafe),
            throwsArgumentError,
          );
        }

        final voicesSvc = GeminiVoicesService(apiKey: 'k');
        await expectLater(voicesSvc.getVoice('../secret'), throwsArgumentError);
        await expectLater(
          voicesSvc.deleteVoice('voices/a/b'),
          throwsArgumentError,
        );
        voicesSvc.close();

        final tokensClient = GoogleGenAI(apiKey: 'k');
        await expectLater(
          tokensClient.authTokens.createForInteraction('../bad'),
          throwsArgumentError,
        );
        await expectLater(
          tokensClient.authTokens.deleteForInteraction('ok-id', 'bad?tok'),
          throwsArgumentError,
        );
        tokensClient.close();

        expect(
          () => LiveService.normalizeModelName('%2e%2e/models'),
          throwsArgumentError,
        );

        // 7. GenAICredentials.toString() redacts secret token
        final creds = GenAICredentials(
          token: 'super-secret-token',
          quotaProjectId: 'my-project',
        );
        final credsStr = creds.toString();
        expect(credsStr, isNot(contains('super-secret-token')));
        expect(credsStr, contains('[REDACTED]'));
        expect(credsStr, contains('my-project'));

        // 8. ApiClient telemetry header uses 3.9.0
        final telemetryClient = ApiClient(apiKey: 'k');
        final reqHeaders = await telemetryClient.buildRequestHeaders(
          const <String, String>{},
        );
        expect(reqHeaders['x-goog-api-client'], contains('google-genai-sdk/3.12.0'));
        telemetryClient.close();
      },
    );

    test(
      'Refactor parity: unified ApiClient.sdkVersion, parseSystemInstruction, encodeBase64FileInput, cacheControl, and inputAudioStop',
      () {
        expect(ApiClient.sdkVersion, '3.12.0');
        expect(LiveInteractionEventTypes.inputAudioStop, 'input.audio.stop');

        final sys = LiveConnectConfig.parseSystemInstruction(['part1', 'part2']);
        expect(sys?.parts?.map((p) => p.text).toList(), ['part1', 'part2']);

        final raw = Uint8List.fromList([9, 8, 7, 6]);
        final view = ByteData.sublistView(raw, 1, 3);
        expect(
          Blob.fromJson({'mime_type': 'audio/pcm', 'data': view}).bytes,
          Uint8List.fromList([8, 7]),
        );
        expect(
          VoiceAudioData.fromJson({'mime_type': 'audio/wav', 'data': view}).bytes,
          Uint8List.fromList([8, 7]),
        );
        expect(
          FunctionResponseBlob.fromJson({'mime_type': 'image/png', 'data': view}).bytes,
          Uint8List.fromList([8, 7]),
        );

        final cfg = LiveConnectConfig(
          cacheControl: const RequestCacheControl(mode: RequestCacheControlMode.OFF),
        );
        final setup = LiveService.buildSetupMessage(
          LiveConnectParameters(model: LiveModels.gemini38Live, config: cfg),
        );
        expect(
          setup.setup?.generationConfig?.cacheControl?.mode,
          RequestCacheControlMode.OFF,
        );
      },
    );

    test(
      'Upstream 2026-12-16 (v3.10.0+) parity: MediaProcessing.AUTO, VideoContentProcessing.auto, InteractionModels.lyria4, multiSpeakerVoiceConfig in Live API, disabled LiveMusicService.connect, and 3.10.0 telemetry',
      () async {
        // 1. MediaProcessing.AUTO round-trips on Part and FunctionResponsePart
        final part = Part(
          fileData: FileData(
            fileUri: 'gs://bucket/video.mp4',
            mimeType: 'video/mp4',
          ),
          mediaProcessing: MediaProcessing.AUTO,
        );
        final partJson =
            jsonDecode(jsonEncode(part.toJson())) as Map<String, dynamic>;
        expect(partJson['mediaProcessing'], 'AUTO');
        expect(Part.fromJson(partJson).mediaProcessing, MediaProcessing.AUTO);

        final fnPart = FunctionResponsePart(
          fileData: FunctionResponseFileData(
            fileUri: 'gs://bucket/video.mp4',
            mimeType: 'video/mp4',
          ),
          mediaProcessing: MediaProcessing.AUTO,
        );
        final fnPartJson = fnPart.toJson();
        expect(fnPartJson['media_processing'], 'AUTO');
        expect(
          FunctionResponsePart.fromJson(fnPartJson).mediaProcessing,
          MediaProcessing.AUTO,
        );

        // 2. VideoContentProcessing.auto round-trip
        final videoContent = VideoContent(
          uri: 'https://example.com/v.mp4',
          processing: VideoContentProcessing.auto,
        );
        final videoJson = videoContent.toJson();
        expect(videoJson['processing'], 'auto');
        expect(VideoContent.fromJson(videoJson).processing, 'auto');

        // 3. InteractionModels.lyria4
        expect(InteractionModels.lyria4, 'lyria-4');

        // 4. multiSpeakerVoiceConfig is preserved in Live API setup
        final setup = LiveService.buildSetupMessage(
          LiveConnectParameters(
            model: LiveModels.gemini38Live,
            speechConfig: SpeechConfig(
              multiSpeakerVoiceConfig: MultiSpeakerVoiceConfig(
                speakerVoiceConfigs: [
                  SpeakerVoiceConfig(
                    speaker: 'Alice',
                    voiceConfig: VoiceConfig.fromVoiceName('leda'),
                  ),
                  SpeakerVoiceConfig(
                    speaker: 'Bob',
                    voiceConfig: VoiceConfig.fromVoiceName('kore'),
                  ),
                ],
              ),
            ),
          ),
        );
        final speechJson =
            setup.setup?.generationConfig?.speechConfig?.toJson();
        expect(
          speechJson?['multi_speaker_voice_config'],
          isA<Map<String, dynamic>>(),
        );
        expect(
          (speechJson?['multi_speaker_voice_config']
                  as Map<String, dynamic>)['speaker_voice_configs']
              ?.length,
          2,
        );

        // 5. GoogleGenAI.live.music.connect throws UnsupportedError
        final ai = GoogleGenAI(apiKey: 'k');
        await expectLater(
          ai.live.music.connect(
            LiveMusicConnectParameters(callbacks: LiveMusicCallbacks()),
          ),
          throwsA(
            isA<UnsupportedError>().having(
              (e) => e.message,
              'message',
              contains('Live music generation is no longer supported'),
            ),
          ),
        );
        ai.close();

        // 6. SDK telemetry version is 3.12.0
        expect(ApiClient.sdkVersion, '3.12.0');
      },
    );

    test(
      'Upstream 2026-12-17 (v3.11.1+) parity: Live Interactions audio/video/transcript/standby/input_mode surface, gemini-transcribe-1, and 3.11.1 telemetry',
      () async {
        // 1. InteractionModels.geminiTranscribe1
        expect(InteractionModels.geminiTranscribe1, 'gemini-transcribe-1');

        // 2. AudioConfig + StandbyConfig + ProactivityConfig + CreateInteractionEvent
        const standbyConfig = StandbyConfig(idleTimeoutSeconds: 15);
        const audioConfig = AudioConfig(
          endOfSpeechSensitivity: SpeechDetectionSensitivity.low,
          inputStream: AudioStream(mimeType: 'audio/pcm'),
          prefixPaddingMs: 100,
          silenceDurationMs: 300,
          standbyConfig: standbyConfig,
          startOfSpeechSensitivity: SpeechDetectionSensitivity.high,
          vadMode: VadMode.manual,
        );
        final proactivityConfig = ProactivityConfig(
          proactiveAudio: true,
          proactiveVideo: false,
        );
        final createEvent = CreateInteractionEvent(
          model: LiveModels.gemini38Live,
          input: 'Seed history',
          inputMode: InputMode.silent,
          generationConfig: {
            'audio_config': audioConfig.toJson(),
            'proactivity_config': proactivityConfig.toJson(),
            'thinking_level': 'low',
          },
        );
        expect(createEvent.toJson(), {
          'event_type': 'interaction.create',
          'model': 'gemini-3.8-live',
          'input': 'Seed history',
          'input_mode': 'silent',
          'generation_config': {
            'audio_config': {
              'end_of_speech_sensitivity': 'low',
              'input_stream': {'mime_type': 'audio/pcm'},
              'prefix_padding_ms': 100,
              'silence_duration_ms': 300,
              'standby_config': {'idle_timeout_seconds': 15},
              'start_of_speech_sensitivity': 'high',
              'vad_mode': 'manual',
            },
            'proactivity_config': {
              'proactive_audio': true,
              'proactive_video': false,
            },
            'thinking_level': 'low',
          },
        });

        // 3. InteractionConfigUpdate preserves empty tools list to clear tools
        const clearTools = InteractionConfigUpdate(tools: []);
        final clearJson = clearTools.toJson();
        expect(clearJson.containsKey('tools'), isTrue);
        expect(clearJson['tools'], isEmpty);
        const keepTools = InteractionConfigUpdate(systemInstruction: 'Updated');
        expect(keepTools.toJson().containsKey('tools'), isFalse);

        // 4. InteractionWebSocketConnection.send accepts all new client event models
        final fakeChannel = FakeWebSocketChannel();
        final conn = InteractionWebSocketConnection.forTesting(
          'interaction-live-1',
          fakeChannel,
        );
        await conn.send(createEvent);
        await conn.send(clearTools);
        await conn.send(const AudioActivityStart());
        await conn.send(AudioStreamAppend.fromBytes([1, 2, 3]));
        await conn.send(const AudioStreamStop());
        await conn.send(const AudioActivityEnd());
        await conn.send(
          VideoStreamAppend.fromBytes(
            bytes: [4, 5],
            mimeType: 'image/jpeg',
            streamId: 'camera',
          ),
        );
        await conn.send(
          const InputEvent(
            content: [
              {'type': 'text', 'text': 'Hello'},
            ],
            mode: InputDeliveryMode.queue,
          ),
        );
        await conn.send(
          const FunctionResultEvent(
            callId: 'call-1',
            name: 'lookup_weather',
            isError: false,
            result: {'temp': 22},
          ),
        );

        final sentEvents = fakeChannel.sentMessages
            .map((raw) => jsonDecode(raw as String) as Map<String, dynamic>)
            .toList();
        expect(sentEvents.map((e) => e['event_type']).toList(), [
          LiveInteractionEventTypes.interactionCreate,
          LiveInteractionEventTypes.interactionUpdate,
          LiveInteractionEventTypes.inputAudioActivityStart,
          LiveInteractionEventTypes.inputAudioAppend,
          LiveInteractionEventTypes.inputAudioStop,
          LiveInteractionEventTypes.inputAudioActivityEnd,
          LiveInteractionEventTypes.inputVideoAppend,
          LiveInteractionEventTypes.input,
          LiveInteractionEventTypes.functionResult,
        ]);
        expect(
          AudioStreamAppend.fromJson(sentEvents[3]).bytes,
          Uint8List.fromList([1, 2, 3]),
        );
        expect(
          VideoStreamAppend.fromJson(sentEvents[6]).bytes,
          Uint8List.fromList([4, 5]),
        );
        expect(sentEvents[7]['mode'], 'queue');

        // 5. Server event models, AudioTiming, and LiveInteractionUsage round-trips
        final fnCall = FunctionInvocation.fromJson({
          'event_type': 'function_call',
          'call_id': 'call-1',
          'name': 'lookup_weather',
          'arguments': {'city': 'Seoul'},
        });
        expect(fnCall.toJson()['call_id'], 'call-1');

        final mediaActive = MediaActiveEvent.fromJson({
          'event_type': LiveInteractionEventTypes.mediaActive,
          'reason': MediaActiveReason.speechDetected,
        });
        expect(mediaActive.toJson()['reason'], 'speech_detected');

        final mediaStandby = MediaStandbyEvent.fromJson({
          'event_type': LiveInteractionEventTypes.mediaStandby,
          'reason': MediaStandbyReason.idleTimeout,
        });
        expect(mediaStandby.toJson()['reason'], 'idle_timeout');

        final outStart = OutputAudioStreamStart.fromJson({
          'event_type': LiveInteractionEventTypes.outputAudioStart,
          'mime_type': 'audio/pcm;rate=24000',
          'stream_id': 'out_0',
        });
        expect(outStart.streamId, 'out_0');

        final outAppend = OutputAudioStreamAppend.fromJson({
          'event_type': LiveInteractionEventTypes.outputAudioAppend,
          'data': [7, 8, 9],
          'stream_id': 'out_0',
        });
        expect(outAppend.bytes, Uint8List.fromList([7, 8, 9]));

        final outStop = OutputAudioStreamStop.fromJson({
          'event_type': LiveInteractionEventTypes.outputAudioStop,
          'stream_id': 'out_0',
        });
        expect(outStop.streamId, 'out_0');

        const outInterrupted = OutputInterruptedEvent();
        expect(
          outInterrupted.toJson()['event_type'],
          LiveInteractionEventTypes.outputInterrupted,
        );

        const ReconnectionRequiredEvent reconnect =
            ReconnectionRequiredEvent();
        expect(
          reconnect.eventType,
          LiveInteractionEventTypes.interactionRequiresReconnection,
        );

        final trStart = TranscriptEventStart.fromJson({
          'event_type': LiveInteractionEventTypes.outputTranscriptStart,
          'source': TranscriptSource.model,
          'stream_id': 'out_0',
          'transcript_id': 'tr_0',
        });
        expect(trStart.source, 'model');

        const trClearDelta = TranscriptEventDelta(
          text: '',
          transcriptId: 'tr_0',
          transcriptionType: TranscriptionType.interim,
        );
        expect(trClearDelta.toJson()['text'], '');
        expect(trClearDelta.toJson()['transcription_type'], 'interim');

        final trStop = TranscriptEventStop.fromJson({
          'event_type': LiveInteractionEventTypes.outputTranscriptStop,
          'transcript_id': 'tr_0',
        });
        expect(trStop.transcriptId, 'tr_0');

        final timing = AudioTiming.fromJson({
          'type': 'audio_timing',
          'start_index': 0,
          'end_index': 12,
          'start_offset': '0.5s',
          'end_offset': '2.1s',
          'step_index': 1,
        });
        expect(timing.toJson()['step_index'], 1);

        final usage = LiveInteractionUsage.fromJson({
          'total_audio_seconds': 42,
          'total_audio_video_seconds': 8,
          'total_standby_seconds': 15,
          'total_tokens': 1200,
        });
        expect(usage.totalAudioSeconds, 42);
        expect(usage.totalAudioVideoSeconds, 8);
        expect(usage.totalStandbySeconds, 15);
        expect(usage.toJson()['total_standby_seconds'], 15);

        await conn.detach();

        // 6. SDK telemetry version is 3.12.0
        expect(ApiClient.sdkVersion, '3.12.0');
      },
    );

    test(
      'Upstream 2026-12-20 (v3.12.0+) parity: InteractionModels.geminiHelium, unknown function error responses in AFC, and 3.12.0 telemetry',
      () async {
        // 1. InteractionModels.geminiHelium
        expect(InteractionModels.geminiHelium, 'gemini-helium');

        // 2. GeminiLiveToolRegistry unknown function error response behavior
        final knownTool = GeminiLiveFunctionTool(
          name: 'ping',
          description: 'Returns pong.',
          handler: (_) => {'reply': 'pong'},
        );

        final defaultRegistry = GeminiLiveToolRegistry([knownTool]);
        final defaultParts = await defaultRegistry.callTool([
          FunctionCall(id: 'c1', name: 'ping', args: const {}),
          FunctionCall(id: 'c2', name: 'does_not_exist', args: const {}),
        ]);
        expect(defaultParts, hasLength(1));
        expect(defaultParts.first.functionResponse?.name, 'ping');

        final strictRegistry = GeminiLiveToolRegistry([knownTool], true);
        final strictParts = await strictRegistry.callTool([
          FunctionCall(id: 'c1', name: 'ping', args: const {}),
          FunctionCall(id: 'c2', name: 'does_not_exist', args: const {}),
        ]);
        expect(strictParts, hasLength(2));
        expect(strictParts[0].functionResponse?.id, 'c1');
        expect(strictParts[0].functionResponse?.response, {'reply': 'pong'});
        expect(strictParts[1].functionResponse?.id, 'c2');
        expect(strictParts[1].functionResponse?.name, 'does_not_exist');
        expect(strictParts[1].functionResponse?.response, {
          'error': "Function 'does_not_exist' is not found in the tools list.",
        });

        // 3. GeminiLiveSessionController reportUnknownCallableTools
        final fakeChannel = FakeWebSocketChannel();
        final liveService = LiveService(
          apiKey: 'k',
          connector: (uri, headers) async {
            Future<void>(() {
              fakeChannel.emit(jsonEncode({'setupComplete': <String, dynamic>{}}));
            });
            return fakeChannel;
          },
        );
        final controller = GeminiLiveSessionController(
          liveService: liveService,
          reportUnknownCallableTools: true,
        );
        await controller.connect(
          LiveConnectParameters(
            model: LiveModels.gemini38Live,
            tools: [defaultRegistry],
          ),
        );
        controller.handleServerMessageForTesting(
          LiveServerMessage.fromJson({
            'toolCall': {
              'functionCalls': [
                {'id': 'k1', 'name': 'ping', 'args': <String, dynamic>{}},
                {
                  'id': 'u1',
                  'name': 'missing_fn',
                  'args': <String, dynamic>{},
                },
              ],
            },
          }),
        );
        await pumpEventQueue();

        final toolRespMsg = fakeChannel.sentMessages
            .map((raw) => jsonDecode(raw as String) as Map<String, dynamic>)
            .firstWhere((m) => m.containsKey('toolResponse'));
        final fnResponses =
            (toolRespMsg['toolResponse']['functionResponses'] as List<dynamic>)
                .cast<Map<String, dynamic>>();
        expect(fnResponses, hasLength(2));
        expect(fnResponses[0]['id'], 'k1');
        expect(fnResponses[0]['response'], {'reply': 'pong'});
        expect(fnResponses[1]['id'], 'u1');
        expect(fnResponses[1]['name'], 'missing_fn');
        expect(fnResponses[1]['response'], {
          'error': "Function 'missing_fn' is not found in the tools list.",
        });
        await controller.disconnect();
        controller.dispose();

        // 4. SDK telemetry version is 3.12.0
        expect(ApiClient.sdkVersion, '3.12.0');
      },
    );

    test(
      'Upstream 2026-12-26 (v3.12.0+) parity: InterimResponse enum and resilient HTTP error body decoding',
      () async {
        // 1. InterimResponse enum values for BidiGenerateContent
        expect(InterimResponse.values, [
          InterimResponse.INTERIM_RESPONSE_UNSPECIFIED,
          InterimResponse.AUTO,
          InterimResponse.ENABLED,
          InterimResponse.DISABLED,
        ]);

        // 2. Non-JSON HTML error body
        final htmlClient = ApiClient(
          apiKey: 'secret-key',
          httpClient: RecordingHttpClient(
            responder: (_) async => http.Response(
              '<html>Bad Gateway</html>',
              502,
              headers: const {'content-type': 'text/html'},
            ),
          ),
        );
        await expectLater(
          () => htmlClient.get('voices'),
          throwsA(
            isA<ApiServerError>()
                .having((e) => e.statusCode, 'statusCode', 502)
                .having((e) => e.error, 'error', isNull)
                .having((e) => e.body, 'body', '<html>Bad Gateway</html>'),
          ),
        );
        htmlClient.close();

        // 3. Undecodable bytes with explicit us-ascii charset
        final badBytesClient = ApiClient(
          apiKey: 'secret-key',
          httpClient: RecordingHttpClient(
            responder: (_) async => http.Response.bytes(
              const [0xFF, 0xFE, 0x41],
              500,
              headers: const {'content-type': 'text/plain; charset=us-ascii'},
            ),
          ),
        );
        await expectLater(
          () => badBytesClient.get('voices'),
          throwsA(
            isA<ApiServerError>()
                .having((e) => e.statusCode, 'statusCode', 500)
                .having((e) => e.error, 'error', isNull)
                .having(
                  (e) => e.body,
                  'body',
                  allOf(contains('\uFFFD'), endsWith('A')),
                ),
          ),
        );
        badBytesClient.close();

        // 4. JSON null error body
        final nullJsonClient = ApiClient(
          apiKey: 'secret-key',
          httpClient: RecordingHttpClient(
            responder: (_) async => http.Response(
              'null',
              500,
              headers: const {'content-type': 'application/json'},
            ),
          ),
        );
        await expectLater(
          () => nullJsonClient.get('voices'),
          throwsA(
            isA<ApiServerError>()
                .having((e) => e.statusCode, 'statusCode', 500)
                .having((e) => e.error, 'error', isNull)
                .having((e) => e.body, 'body', 'null'),
          ),
        );
        nullJsonClient.close();

        // 5. Empty error body
        final emptyClient = ApiClient(
          apiKey: 'secret-key',
          httpClient: RecordingHttpClient(
            responder: (_) async => http.Response('', 400),
          ),
        );
        await expectLater(
          () => emptyClient.get('voices'),
          throwsA(
            isA<ApiClientError>()
                .having((e) => e.statusCode, 'statusCode', 400)
                .having((e) => e.error, 'error', isNull)
                .having((e) => e.body, 'body', ''),
          ),
        );
        emptyClient.close();
      },
    );
  });
}
