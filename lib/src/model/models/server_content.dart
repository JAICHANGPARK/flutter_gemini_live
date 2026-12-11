// ignore_for_file: constant_identifier_names

part of '../models.dart';

// ============================================================================
// Live API Server Response Models
// ============================================================================

/// Acknowledgement payload returned after session setup completes.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerSetupComplete {
  final String? sessionId;
  final VoiceConsentSignature? voiceConsentSignature;

  LiveServerSetupComplete({this.sessionId, this.voiceConsentSignature});

  factory LiveServerSetupComplete.fromJson(Map<String, dynamic> json) =>
      _$LiveServerSetupCompleteFromJson(json);
}

/// Information about a single recognized word in a [Transcription].
@JsonSerializable(includeIfNull: false, createToJson: false)
class WordInfo {
  /// Transcript of the word.
  final String? word;

  /// Start offset in time of the word relative to the start of the audio.
  final String? startOffset;

  /// End offset in time of the word relative to the start of the audio.
  final String? endOffset;

  /// BCP-47 language code of the detected language for this word (e.g. `'en'`, `'es'`).
  final String? languageCode;

  WordInfo({this.word, this.startOffset, this.endOffset, this.languageCode});

  factory WordInfo.fromJson(Map<String, dynamic> json) =>
      _$WordInfoFromJson({
        ...json,
        if (!json.containsKey('startOffset') && json.containsKey('start_offset'))
          'startOffset': json['start_offset'],
        if (!json.containsKey('endOffset') && json.containsKey('end_offset'))
          'endOffset': json['end_offset'],
        if (!json.containsKey('languageCode') &&
            json.containsKey('language_code'))
          'languageCode': json['language_code'],
      });
}

/// A transcription update for input or output audio.
@JsonSerializable(includeIfNull: false, createToJson: false)
class Transcription {
  final String? text;
  final bool? finished;

  /// The BCP-47 language code of the transcription.
  final String? languageCode;

  /// A label identifying the speaker of this audio segment (e.g. "spk_1", "spk_2").
  final String? speakerLabel;

  /// Detailed word-level transcriptions and timing details.
  final List<WordInfo>? words;

  /// Start offset in time of the transcription relative to the start of the audio.
  final String? startOffset;

  /// End offset in time of the transcription relative to the start of the audio.
  final String? endOffset;

  Transcription({
    this.text,
    this.finished,
    this.languageCode,
    this.speakerLabel,
    this.words,
    this.startOffset,
    this.endOffset,
  });

  factory Transcription.fromJson(Map<String, dynamic> json) =>
      _$TranscriptionFromJson(json);
}

/// Executable code emitted by the model.
@JsonSerializable(includeIfNull: false)
class ExecutableCode {
  final String? language;
  final String? code;
  final String? id;

  ExecutableCode({this.language, this.code, this.id});

  factory ExecutableCode.fromJson(Map<String, dynamic> json) =>
      _$ExecutableCodeFromJson(json);

  Map<String, dynamic> toJson() => _$ExecutableCodeToJson(this);
}

/// The result of model-executed code.
@JsonSerializable(includeIfNull: false)
class CodeExecutionResult {
  /// The execution outcome status (e.g., `'OUTCOME_OK'`).
  final String? outcome;

  /// Plain-text output produced by the executed code.
  final String? output;

  /// Multimodal content items (such as text and generated images) produced by
  /// the code execution step.
  final List<Content>? content;

  /// Whether the code execution resulted in an error.
  final bool? isError;

  /// A signature hash for backend validation.
  final String? signature;

  /// Optional identifier of the code execution call.
  final String? id;

  /// Creates a [CodeExecutionResult].
  ///
  /// When [result] is provided as a [String], it populates [output]; when
  /// provided as a `List<Content>`, it populates [content].
  CodeExecutionResult({
    this.outcome,
    String? output,
    List<Content>? content,
    Object? result,
    this.isError,
    this.signature,
    this.id,
  }) : output = output ?? (result is String ? result : null),
       content = content ?? (result is List<Content> ? result : null);

  /// The code execution result as either a `List<Content>` (when multimodal
  /// [content] is present) or a plain [String] ([output]).
  Object? get result => content ?? output;

  /// Creates a [CodeExecutionResult] from a JSON map.
  factory CodeExecutionResult.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    return _$CodeExecutionResultFromJson({
      ...json,
      if (!json.containsKey('output') && rawResult is String)
        'output': rawResult,
      if (!json.containsKey('content') && rawResult is List)
        'content': rawResult,
      if (!json.containsKey('isError') && json.containsKey('is_error'))
        'isError': json['is_error'],
      if (!json.containsKey('id') && json.containsKey('call_id'))
        'id': json['call_id'],
    });
  }

  /// Serializes this [CodeExecutionResult] to a JSON map.
  Map<String, dynamic> toJson() => _$CodeExecutionResultToJson(this);
}

/// Server-generated content and turn lifecycle updates.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerContent {
  final Content? modelTurn;
  final bool? turnComplete;
  final bool? interrupted;
  final Map<String, dynamic>? groundingMetadata;
  final Transcription? inputTranscription;
  final Transcription? outputTranscription;
  final bool? generationComplete;
  final Map<String, dynamic>? urlContextMetadata;
  final TurnCompleteReason? turnCompleteReason;
  final bool? waitingForInput;

  /// Low-latency transcription updated while the user is speaking.
  final Transcription? interimInputTranscription;

  /// The current activity status of the live session.
  ///
  /// Always sent alongside [turnComplete].
  final InteractionStatus? interactionStatus;

  /// The opaque token used to resume a long decode.
  ///
  /// Populated when [interactionStatus] is
  /// [InteractionStatus.REQUIRES_CONTINUATION].
  final String? continuationToken;

  /// The ordered IDs of all server interactions merged into this response.
  ///
  /// Populated when automatic continuation is enabled, ending with the final
  /// hop's ID.
  final List<String>? continuationIds;

  /// Creates a [LiveServerContent] update.
  LiveServerContent({
    this.modelTurn,
    this.turnComplete,
    this.interrupted,
    this.groundingMetadata,
    this.inputTranscription,
    this.outputTranscription,
    this.generationComplete,
    this.urlContextMetadata,
    this.turnCompleteReason,
    this.waitingForInput,
    this.interimInputTranscription,
    this.interactionStatus,
    this.continuationToken,
    this.continuationIds,
  });

  /// Whether the server content indicates that the interaction is complete.
  ///
  /// Synced with official Google GenAI SDK logic (`python-genai` 2.23.0):
  /// - If [interactionStatus] is present and not unspecified, returns `true`
  ///   only when it equals [InteractionStatus.IDLE].
  /// - Otherwise, falls back to [turnComplete] == `true`.
  bool get isInteractionComplete {
    if (interactionStatus != null &&
        interactionStatus != InteractionStatus.INTERACTION_STATUS_UNSPECIFIED) {
      return interactionStatus == InteractionStatus.IDLE;
    }
    return turnComplete ?? false;
  }

  /// Whether the interaction requires continuation using [continuationToken].
  bool get requiresContinuation =>
      interactionStatus == InteractionStatus.REQUIRES_CONTINUATION;

  /// Creates a [LiveServerContent] from a JSON map.
  factory LiveServerContent.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        json['interactionStatus'] ?? json['interaction_status'] ?? json['status'];
    final normalizedStatus = rawStatus is String
        ? rawStatus.toUpperCase()
        : rawStatus;
    return _$LiveServerContentFromJson({
      ...json,
      'interactionStatus': ?normalizedStatus,
      if (!json.containsKey('continuationToken') &&
          json.containsKey('continuation_token'))
        'continuationToken': json['continuation_token'],
      if (!json.containsKey('continuationIds') &&
          json.containsKey('continuation_ids'))
        'continuationIds': json['continuation_ids'],
    });
  }
}

/// A tool call request emitted by the server.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerToolCall {
  final List<FunctionCall>? functionCalls;

  LiveServerToolCall({this.functionCalls});

  factory LiveServerToolCall.fromJson(Map<String, dynamic> json) =>
      _$LiveServerToolCallFromJson(json);
}

/// A cancellation notice for previously issued tool calls.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerToolCallCancellation {
  final List<String>? ids;

  LiveServerToolCallCancellation({this.ids});

  factory LiveServerToolCallCancellation.fromJson(Map<String, dynamic> json) =>
      _$LiveServerToolCallCancellationFromJson(json);
}

/// A shutdown warning indicating when the session will expire.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerGoAway {
  final String? timeLeft;
  final String? reason;

  LiveServerGoAway({this.timeLeft, this.reason});

  factory LiveServerGoAway.fromJson(Map<String, dynamic> json) =>
      _$LiveServerGoAwayFromJson(json);

  /// The remaining session lifetime in seconds when available.
  int? get timeRemaining {
    if (timeLeft == null) return null;
    final match = RegExp(r'^(\d+)s$').firstMatch(timeLeft!);
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }
}

/// A session resumption token update from the server.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerSessionResumptionUpdate {
  final String? newHandle;
  final bool? resumable;
  final String? lastConsumedClientMessageIndex;

  LiveServerSessionResumptionUpdate({
    this.newHandle,
    this.resumable,
    this.lastConsumedClientMessageIndex,
  });

  factory LiveServerSessionResumptionUpdate.fromJson(
    Map<String, dynamic> json,
  ) => _$LiveServerSessionResumptionUpdateFromJson(json);
}

/// A low-level VAD signal emitted by the server.
@JsonSerializable(includeIfNull: false, createToJson: false)
class VoiceActivityDetectionSignal {
  final VadSignalType? vadSignalType;

  VoiceActivityDetectionSignal({this.vadSignalType});

  factory VoiceActivityDetectionSignal.fromJson(Map<String, dynamic> json) =>
      _$VoiceActivityDetectionSignalFromJson(json);

  /// Whether this signal marks the start of speech.
  bool get start => vadSignalType == VadSignalType.VAD_SIGNAL_TYPE_SOS;

  /// Whether this signal marks the end of speech.
  bool get end => vadSignalType == VadSignalType.VAD_SIGNAL_TYPE_EOS;
}

/// A higher-level voice activity event emitted by the server.
@JsonSerializable(includeIfNull: false, createToJson: false)
class VoiceActivity {
  final VoiceActivityType? voiceActivityType;

  /// The time voice activity was detected, as a Duration string (e.g. "1.5s"),
  /// relative to the start of the audio stream.
  final String? audioOffset;

  VoiceActivity({this.voiceActivityType, this.audioOffset});

  factory VoiceActivity.fromJson(Map<String, dynamic> json) =>
      _$VoiceActivityFromJson({
        ...json,
        if (!json.containsKey('voiceActivityType') &&
            (json.containsKey('voice_activity_type') ||
                json.containsKey('type')))
          'voiceActivityType': json['voice_activity_type'] ?? json['type'],
        if (!json.containsKey('audioOffset') &&
            json.containsKey('audio_offset'))
          'audioOffset': json['audio_offset'],
      });

  /// Whether speech is currently considered active.
  bool? get speechActive {
    if (voiceActivityType == VoiceActivityType.ACTIVITY_START) return true;
    if (voiceActivityType == VoiceActivityType.ACTIVITY_END) return false;
    return null;
  }
}

/// Token counts broken down by media modality.
@JsonSerializable(includeIfNull: false, createToJson: false)
class ModalityTokenCount {
  final MediaModality? modality;
  final int? tokenCount;

  ModalityTokenCount({this.modality, this.tokenCount});

  factory ModalityTokenCount.fromJson(Map<String, dynamic> json) {
    final rawModality = json['modality'];
    final normalizedModality = rawModality is String
        ? rawModality.toUpperCase()
        : rawModality;
    return _$ModalityTokenCountFromJson({
      ...json,
      'modality': ?normalizedModality,
      if (!json.containsKey('tokenCount') &&
          (json.containsKey('token_count') || json.containsKey('tokens')))
        'tokenCount': json['token_count'] ?? json['tokens'],
    });
  }
}

/// Usage statistics attached to a server response.
@JsonSerializable(includeIfNull: false, createToJson: false)
class UsageMetadata {
  /// Number of tokens in the initial prompt.
  final int? initialPromptTokenCount;
  final int? promptTokenCount;
  final int? cachedContentTokenCount;
  final int? responseTokenCount;
  final int? toolUsePromptTokenCount;
  final int? thoughtsTokenCount;
  final int? totalTokenCount;
  final List<ModalityTokenCount>? promptTokensDetails;
  final List<ModalityTokenCount>? cacheTokensDetails;
  final List<ModalityTokenCount>? responseTokensDetails;
  final List<ModalityTokenCount>? toolUsePromptTokensDetails;
  final TrafficType? trafficType;

  /// Output only. Service tier of the request.
  final ServiceTier? serviceTier;

  UsageMetadata({
    this.initialPromptTokenCount,
    this.promptTokenCount,
    this.cachedContentTokenCount,
    this.responseTokenCount,
    this.toolUsePromptTokenCount,
    this.thoughtsTokenCount,
    this.totalTokenCount,
    this.promptTokensDetails,
    this.cacheTokensDetails,
    this.responseTokensDetails,
    this.toolUsePromptTokensDetails,
    this.trafficType,
    this.serviceTier,
  });

  factory UsageMetadata.fromJson(Map<String, dynamic> json) {
    final hasServiceTier =
        json.containsKey('serviceTier') || json.containsKey('service_tier');
    final rawServiceTier = json['serviceTier'] ?? json['service_tier'];
    final normalizedServiceTier = rawServiceTier is String
        ? rawServiceTier.toLowerCase()
        : rawServiceTier;
    return _$UsageMetadataFromJson({
      ...json,
      if (!json.containsKey('initialPromptTokenCount') &&
          (json.containsKey('initial_prompt_token_count') ||
              json.containsKey('initialInputTokens') ||
              json.containsKey('initial_input_tokens')))
        'initialPromptTokenCount':
            json['initial_prompt_token_count'] ??
            json['initialInputTokens'] ??
            json['initial_input_tokens'],
      if (!json.containsKey('promptTokenCount') &&
          (json.containsKey('prompt_token_count') ||
              json.containsKey('total_input_tokens')))
        'promptTokenCount':
            json['prompt_token_count'] ?? json['total_input_tokens'],
      if (!json.containsKey('cachedContentTokenCount') &&
          (json.containsKey('cached_content_token_count') ||
              json.containsKey('total_cached_tokens')))
        'cachedContentTokenCount':
            json['cached_content_token_count'] ?? json['total_cached_tokens'],
      if (!json.containsKey('responseTokenCount') &&
          (json.containsKey('response_token_count') ||
              json.containsKey('candidatesTokenCount') ||
              json.containsKey('candidates_token_count') ||
              json.containsKey('total_output_tokens')))
        'responseTokenCount':
            json['response_token_count'] ??
            json['candidatesTokenCount'] ??
            json['candidates_token_count'] ??
            json['total_output_tokens'],
      if (!json.containsKey('toolUsePromptTokenCount') &&
          (json.containsKey('tool_use_prompt_token_count') ||
              json.containsKey('total_tool_use_tokens')))
        'toolUsePromptTokenCount':
            json['tool_use_prompt_token_count'] ??
            json['total_tool_use_tokens'],
      if (!json.containsKey('thoughtsTokenCount') &&
          (json.containsKey('thoughts_token_count') ||
              json.containsKey('total_thought_tokens')))
        'thoughtsTokenCount':
            json['thoughts_token_count'] ?? json['total_thought_tokens'],
      if (!json.containsKey('totalTokenCount') &&
          (json.containsKey('total_token_count') ||
              json.containsKey('total_tokens')))
        'totalTokenCount':
            json['total_token_count'] ?? json['total_tokens'],
      if (!json.containsKey('promptTokensDetails') &&
          (json.containsKey('prompt_tokens_details') ||
              json.containsKey('input_tokens_by_modality')))
        'promptTokensDetails':
            json['prompt_tokens_details'] ?? json['input_tokens_by_modality'],
      if (!json.containsKey('cacheTokensDetails') &&
          (json.containsKey('cache_tokens_details') ||
              json.containsKey('cached_tokens_by_modality')))
        'cacheTokensDetails':
            json['cache_tokens_details'] ?? json['cached_tokens_by_modality'],
      if (!json.containsKey('responseTokensDetails') &&
          (json.containsKey('response_tokens_details') ||
              json.containsKey('candidatesTokensDetails') ||
              json.containsKey('candidates_tokens_details') ||
              json.containsKey('output_tokens_by_modality')))
        'responseTokensDetails':
            json['response_tokens_details'] ??
            json['candidatesTokensDetails'] ??
            json['candidates_tokens_details'] ??
            json['output_tokens_by_modality'],
      if (!json.containsKey('toolUsePromptTokensDetails') &&
          (json.containsKey('tool_use_prompt_tokens_details') ||
              json.containsKey('tool_use_tokens_by_modality')))
        'toolUsePromptTokensDetails':
            json['tool_use_prompt_tokens_details'] ??
            json['tool_use_tokens_by_modality'],
      if (!json.containsKey('trafficType') && json.containsKey('traffic_type'))
        'trafficType': json['traffic_type'],
      if (hasServiceTier) 'serviceTier': normalizedServiceTier,
    });
  }

  /// Merges this [UsageMetadata] with [other] across continuation hops.
  ///
  /// Sums cumulative token fields (`promptTokenCount`, `responseTokenCount`,
  /// `cachedContentTokenCount`, `toolUsePromptTokenCount`, `thoughtsTokenCount`,
  /// `totalTokenCount`) and per-modality token lists while preserving
  /// [initialPromptTokenCount] from the first hop that reported it.
  UsageMetadata merge(UsageMetadata other) {
    int? sumOpt(int? a, int? b) {
      if (a == null && b == null) return null;
      return (a ?? 0) + (b ?? 0);
    }

    List<ModalityTokenCount>? sumModalityLists(
      List<ModalityTokenCount>? a,
      List<ModalityTokenCount>? b,
    ) {
      if (a == null && b == null) return null;
      final totals = <MediaModality, int>{};
      final untyped = <ModalityTokenCount>[];
      for (final list in [a, b]) {
        if (list == null) continue;
        for (final item in list) {
          final mod = item.modality;
          if (mod == null) {
            untyped.add(item);
          } else {
            totals[mod] = (totals[mod] ?? 0) + (item.tokenCount ?? 0);
          }
        }
      }
      return [
        for (final entry in totals.entries)
          ModalityTokenCount(modality: entry.key, tokenCount: entry.value),
        ...untyped,
      ];
    }

    return UsageMetadata(
      initialPromptTokenCount:
          initialPromptTokenCount ?? other.initialPromptTokenCount,
      promptTokenCount: sumOpt(promptTokenCount, other.promptTokenCount),
      cachedContentTokenCount: sumOpt(
        cachedContentTokenCount,
        other.cachedContentTokenCount,
      ),
      responseTokenCount: sumOpt(responseTokenCount, other.responseTokenCount),
      toolUsePromptTokenCount: sumOpt(
        toolUsePromptTokenCount,
        other.toolUsePromptTokenCount,
      ),
      thoughtsTokenCount: sumOpt(thoughtsTokenCount, other.thoughtsTokenCount),
      totalTokenCount: sumOpt(totalTokenCount, other.totalTokenCount),
      promptTokensDetails: sumModalityLists(
        promptTokensDetails,
        other.promptTokensDetails,
      ),
      cacheTokensDetails: sumModalityLists(
        cacheTokensDetails,
        other.cacheTokensDetails,
      ),
      responseTokensDetails: sumModalityLists(
        responseTokensDetails,
        other.responseTokensDetails,
      ),
      toolUsePromptTokensDetails: sumModalityLists(
        toolUsePromptTokensDetails,
        other.toolUsePromptTokensDetails,
      ),
      trafficType: other.trafficType ?? trafficType,
      serviceTier: other.serviceTier ?? serviceTier,
    );
  }
}

/// An error returned by the Live API server.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerError {
  final int? code;
  final String? message;
  final String? status;

  LiveServerError({this.code, this.message, this.status});

  factory LiveServerError.fromJson(Map<String, dynamic> json) =>
      _$LiveServerErrorFromJson(json);

  @override
  String toString() =>
      'LiveServerError(code: $code, status: $status, message: $message)';
}

/// An exception thrown when automatic continuation fails after partial progress.
///
/// Preserves the [partialInteraction], [continuationToken], [interactionId],
/// and [continuationIds] so decoding can be resumed from the last checkpoint
/// without losing earlier hops.
class ContinuationInterruptedError implements Exception {
  /// The human-readable message describing why continuation was interrupted.
  final String message;

  /// The partial interaction payload accumulated before interruption, if any.
  final Object? partialInteraction;

  /// The latest resumable continuation token to pass when resuming decoding.
  final String? continuationToken;

  /// The ID of the stored interaction that issued [continuationToken], if any.
  final String? interactionId;

  /// The ordered IDs of every hop created during the call.
  final List<String> continuationIds;

  /// The underlying error cause that triggered the interruption, if any.
  final Object? cause;

  /// Creates a [ContinuationInterruptedError] with [message] and checkpoint state.
  ContinuationInterruptedError(
    this.message, {
    this.partialInteraction,
    this.continuationToken,
    this.interactionId,
    List<String>? continuationIds,
    this.cause,
  }) : continuationIds = List<String>.unmodifiable(continuationIds ?? const []);

  @override
  String toString() =>
      'ContinuationInterruptedError($message, continuationToken: $continuationToken, continuationIds: $continuationIds)';
}

/// An exception thrown when a per-call timeout expires before automatic
/// continuation finishes.
class ContinuationTimeoutError implements Exception {
  /// The human-readable message describing the continuation timeout.
  final String message;

  /// Creates a [ContinuationTimeoutError] with [message].
  const ContinuationTimeoutError(this.message);

  @override
  String toString() => 'ContinuationTimeoutError($message)';
}

/// A wall-clock deadline bounding an entire multi-hop continuation call.
///
/// When [timeoutMs] is positive, each continuation hop receives the remaining
/// time budget via [hopTimeoutMs], and [check] throws a
/// [ContinuationTimeoutError] once the budget is exhausted.
class CallDeadline {
  /// The total wall-clock timeout in milliseconds, or `null` when unbounded.
  final int? timeoutMs;

  final int Function() _nowMs;
  late final int? _deadlineMs;

  /// Creates a [CallDeadline] with an optional [timeoutMs] budget.
  ///
  /// An optional [nowMs] clock provider can be supplied for deterministic testing.
  CallDeadline([int? timeoutMs, int Function()? nowMs])
    : timeoutMs = (timeoutMs != null && timeoutMs > 0) ? timeoutMs : null,
      _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch) {
    _deadlineMs = this.timeoutMs != null ? _nowMs() + this.timeoutMs! : null;
  }

  /// Whether this deadline enforces a finite wall-clock timeout.
  bool get bounded => _deadlineMs != null;

  /// Returns the remaining time in milliseconds, or `null` when unbounded.
  int? remainingMs() {
    if (_deadlineMs == null) return null;
    final rem = _deadlineMs - _nowMs();
    return rem > 0 ? rem : 0;
  }

  /// Whether the deadline has expired.
  bool expired() {
    final rem = remainingMs();
    return rem != null && rem <= 0;
  }

  /// Returns the positive timeout in milliseconds for the next hop, or throws
  /// [ContinuationTimeoutError] if the deadline has already expired.
  int? hopTimeoutMs() {
    if (!bounded) return null;
    final rem = remainingMs()!;
    if (rem <= 0) {
      throw ContinuationTimeoutError(
        'automatic_continuation timed out after ${timeoutMs}ms',
      );
    }
    return rem;
  }

  /// Throws [ContinuationTimeoutError] if the deadline has expired.
  void check() {
    if (expired()) {
      throw ContinuationTimeoutError(
        'automatic_continuation timed out after ${timeoutMs}ms',
      );
    }
  }
}

/// A top-level server message received over the Live API socket.
@JsonSerializable(includeIfNull: false, createToJson: false)
class LiveServerMessage {
  final LiveServerSetupComplete? setupComplete;
  final LiveServerContent? serverContent;
  final UsageMetadata? usageMetadata;
  final LiveServerToolCall? toolCall;
  final LiveServerToolCallCancellation? toolCallCancellation;
  final LiveServerGoAway? goAway;
  final LiveServerSessionResumptionUpdate? sessionResumptionUpdate;
  final VoiceActivityDetectionSignal? voiceActivityDetectionSignal;
  final VoiceActivity? voiceActivity;
  final LiveServerError? error;

  LiveServerMessage({
    this.setupComplete,
    this.serverContent,
    this.usageMetadata,
    this.toolCall,
    this.toolCallCancellation,
    this.goAway,
    this.sessionResumptionUpdate,
    this.voiceActivityDetectionSignal,
    this.voiceActivity,
    this.error,
  });

  factory LiveServerMessage.fromJson(Map<String, dynamic> json) =>
      _$LiveServerMessageFromJson(json);

  /// The concatenated non-thought text emitted in the current server turn,
  /// or the output audio transcription text if no text parts are present.
  String? get text {
    final parts = serverContent?.modelTurn?.parts;
    if (parts != null && parts.isNotEmpty) {
      final chunks = <String>[];
      for (final part in parts) {
        final text = part.text;
        if (text == null) continue;
        if (part.thought == true) continue;
        chunks.add(text);
      }
      if (chunks.isNotEmpty) return chunks.join();
    }
    return serverContent?.outputTranscription?.text;
  }

  /// The concatenated inline binary payload emitted in the current server turn.
  String? get data {
    final parts = serverContent?.modelTurn?.parts;
    if (parts == null || parts.isEmpty) return null;
    final bytes = <int>[];
    for (final part in parts) {
      final inline = part.inlineData;
      if (inline?.data == null) continue;
      bytes.addAll(base64.decode(inline!.data));
    }
    return bytes.isNotEmpty ? base64Encode(bytes) : null;
  }

  /// Decoded raw PCM audio bytes emitted in the current server turn, if any.
  Uint8List? get audio {
    final parts = serverContent?.modelTurn?.parts;
    if (parts == null || parts.isEmpty) return null;
    final bytes = <int>[];
    for (final part in parts) {
      final inline = part.inlineData;
      if (inline == null || !inline.mimeType.startsWith('audio/')) continue;
      bytes.addAll(base64.decode(inline.data));
    }
    return bytes.isNotEmpty ? Uint8List.fromList(bytes) : null;
  }
}

