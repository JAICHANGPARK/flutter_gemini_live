// ignore_for_file: constant_identifier_names

part of '../models.dart';

// ============================================================================
// Live Interactions Audio, Video, Transcript, Standby & Event Surface
// ============================================================================

/// Delivery modes for [InputEvent] messages on a Live Interaction stream.
abstract final class InputDeliveryMode {
  /// Queue input behind any active model turn (`'queue'`).
  static const String queue = 'queue';

  /// Interrupt the active turn and process input immediately (`'immediate'`).
  static const String immediate = 'immediate';

  /// Append input to context without triggering a model reply (`'silent'`).
  static const String silent = 'silent';
}

/// Initial turn delivery modes for [CreateInteractionEvent.inputMode].
abstract final class InputMode {
  /// Process initial input immediately (`'immediate'`).
  static const String immediate = 'immediate';

  /// Seed initial input silently without triggering a reply (`'silent'`).
  static const String silent = 'silent';
}

/// Voice Activity Detection (VAD) modes for [AudioConfig.vadMode].
abstract final class VadMode {
  /// Automatic server-side speech boundary detection (`'auto'`).
  static const String auto = 'auto';

  /// Client-controlled speech boundaries via `input.audio.activity_start` /
  /// `input.audio.activity_end` (`'manual'`).
  static const String manual = 'manual';
}

/// Sensitivity levels for automatic speech detection in [AudioConfig].
abstract final class SpeechDetectionSensitivity {
  /// High sensitivity (`'high'`).
  static const String high = 'high';

  /// Low sensitivity (`'low'`).
  static const String low = 'low';
}

/// Reasons a Live Interaction resumed active inference from standby mode.
abstract final class MediaActiveReason {
  /// User speech was detected (`'speech_detected'`).
  static const String speechDetected = 'speech_detected';

  /// Client sent an input event (`'client_input'`).
  static const String clientInput = 'client_input';

  /// Server initiated output (`'server_output'`).
  static const String serverOutput = 'server_output';
}

/// Reasons a Live Interaction entered standby mode.
abstract final class MediaStandbyReason {
  /// Session was idle past [StandbyConfig.idleTimeoutSeconds] (`'idle_timeout'`).
  static const String idleTimeout = 'idle_timeout';
}

/// Speaker or direction of a transcribed audio stream in [TranscriptEventStart].
abstract final class TranscriptSource {
  /// User microphone input (`'user'`).
  static const String user = 'user';

  /// Model audio output (`'model'`).
  static const String model = 'model';
}

/// Transcript delta commitment types in [TranscriptEventDelta].
abstract final class TranscriptionType {
  /// Committed transcript fragment (`'final'`).
  static const String finalType = 'final';

  /// Uncommitted interim hypothesis (`'interim'`).
  static const String interim = 'interim';
}

Object? _normalizeInteractionWireObject(Object? value) {
  if (value is ImageContent) return value.toJson();
  if (value is DocumentContent) return value.toJson();
  if (value is AudioContent) return value.toJson();
  if (value is VideoContent) return value.toJson();
  if (value is Tool) return value.toJson();
  if (value is Map) return Map<String, dynamic>.from(value);
  if (value is List) {
    return value.map((e) => _normalizeInteractionWireObject(e)).toList();
  }
  return value;
}

/// Configuration for automatic standby during idle periods in a live interaction.
class StandbyConfig {
  /// Duration of inactivity in seconds (supported range `[5, 60]`) before
  /// entering standby mode.
  final int? idleTimeoutSeconds;

  /// Creates a [StandbyConfig].
  const StandbyConfig({this.idleTimeoutSeconds});

  /// Creates a [StandbyConfig] from a JSON map.
  factory StandbyConfig.fromJson(Map<String, dynamic> json) {
    final rawTimeout =
        json['idle_timeout_seconds'] ?? json['idleTimeoutSeconds'];
    return StandbyConfig(
      idleTimeoutSeconds: rawTimeout is num ? rawTimeout.toInt() : null,
    );
  }

  /// Serializes this [StandbyConfig] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (idleTimeoutSeconds != null) 'idle_timeout_seconds': idleTimeoutSeconds,
  };
}

/// Definition of an audio input stream for [AudioConfig.inputStream].
class AudioStream {
  /// Audio format/encoding (e.g. `'audio/pcm'`, `'audio/l16'`).
  final String? mimeType;

  /// Creates an [AudioStream].
  const AudioStream({this.mimeType});

  /// Creates an [AudioStream] from a JSON map.
  factory AudioStream.fromJson(Map<String, dynamic> json) => AudioStream(
    mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
  );

  /// Serializes this [AudioStream] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (mimeType != null) 'mime_type': mimeType,
  };
}

/// Configuration for audio processing in Live Interactions.
class AudioConfig {
  /// Sensitivity for automatic end-of-speech detection (`'high'` or `'low'`).
  final String? endOfSpeechSensitivity;

  /// Input audio stream configuration ([AudioStream], `List<AudioStream>`, or `String`).
  final Object? inputStream;

  /// Duration of audio in milliseconds retained before detected start-of-speech.
  final int? prefixPaddingMs;

  /// Required duration of detected silence in milliseconds before end-of-speech.
  final int? silenceDurationMs;

  /// Configuration for automatic standby during idle periods.
  final StandbyConfig? standbyConfig;

  /// Sensitivity for automatic start-of-speech detection (`'high'` or `'low'`).
  final String? startOfSpeechSensitivity;

  /// Voice Activity Detection mode (`'auto'` or `'manual'`).
  final String? vadMode;

  /// Creates an [AudioConfig].
  const AudioConfig({
    this.endOfSpeechSensitivity,
    this.inputStream,
    this.prefixPaddingMs,
    this.silenceDurationMs,
    this.standbyConfig,
    this.startOfSpeechSensitivity,
    this.vadMode,
  });

  /// Creates an [AudioConfig] from a JSON map.
  factory AudioConfig.fromJson(Map<String, dynamic> json) {
    final rawInputStream = json['input_stream'] ?? json['inputStream'];
    Object? parsedInputStream;
    if (rawInputStream is AudioStream || rawInputStream is String) {
      parsedInputStream = rawInputStream;
    } else if (rawInputStream is Map) {
      parsedInputStream = AudioStream.fromJson(
        Map<String, dynamic>.from(rawInputStream),
      );
    } else if (rawInputStream is List) {
      parsedInputStream = rawInputStream
          .map(
            (e) => e is AudioStream
                ? e
                : e is Map
                ? AudioStream.fromJson(Map<String, dynamic>.from(e))
                : e,
          )
          .toList();
    }
    final rawStandby = json['standby_config'] ?? json['standbyConfig'];
    final rawPrefix = json['prefix_padding_ms'] ?? json['prefixPaddingMs'];
    final rawSilence =
        json['silence_duration_ms'] ?? json['silenceDurationMs'];
    return AudioConfig(
      endOfSpeechSensitivity:
          (json['end_of_speech_sensitivity'] ??
                  json['endOfSpeechSensitivity'])
              as String?,
      inputStream: parsedInputStream,
      prefixPaddingMs: rawPrefix is num ? rawPrefix.toInt() : null,
      silenceDurationMs: rawSilence is num ? rawSilence.toInt() : null,
      standbyConfig: rawStandby is StandbyConfig
          ? rawStandby
          : rawStandby is Map
          ? StandbyConfig.fromJson(Map<String, dynamic>.from(rawStandby))
          : null,
      startOfSpeechSensitivity:
          (json['start_of_speech_sensitivity'] ??
                  json['startOfSpeechSensitivity'])
              as String?,
      vadMode: (json['vad_mode'] ?? json['vadMode']) as String?,
    );
  }

  /// Serializes this [AudioConfig] to a JSON map.
  Map<String, dynamic> toJson() {
    Object? serializedInputStream;
    final stream = inputStream;
    if (stream is AudioStream) {
      serializedInputStream = stream.toJson();
    } else if (stream is List) {
      serializedInputStream = stream
          .map((e) => e is AudioStream ? e.toJson() : e)
          .toList();
    } else {
      serializedInputStream = stream;
    }
    return <String, dynamic>{
      if (endOfSpeechSensitivity != null)
        'end_of_speech_sensitivity': endOfSpeechSensitivity,
      'input_stream': ?serializedInputStream,
      if (prefixPaddingMs != null) 'prefix_padding_ms': prefixPaddingMs,
      if (silenceDurationMs != null) 'silence_duration_ms': silenceDurationMs,
      if (standbyConfig != null) 'standby_config': standbyConfig!.toJson(),
      if (startOfSpeechSensitivity != null)
        'start_of_speech_sensitivity': startOfSpeechSensitivity,
      if (vadMode != null) 'vad_mode': vadMode,
    };
  }
}

/// Compact utterance-level timing pointer linking a finalized speech transcript
/// inside a text content block back to its archived audio step.
class AudioTiming {
  /// Fixed annotation discriminator (`'audio_timing'`).
  final String type;

  /// Start index (inclusive, in bytes) of the attributed segment.
  final int? startIndex;

  /// End index (exclusive, in bytes) of the attributed segment.
  final int? endIndex;

  /// Start offset relative to the start of the audio.
  final String? startOffset;

  /// End offset relative to the start of the audio.
  final String? endOffset;

  /// 0-based index into `Interaction.steps[]` for the archived audio step.
  final int? stepIndex;

  /// Creates an [AudioTiming] annotation.
  const AudioTiming({
    this.type = 'audio_timing',
    this.startIndex,
    this.endIndex,
    this.startOffset,
    this.endOffset,
    this.stepIndex,
  });

  /// Creates an [AudioTiming] from a JSON map.
  factory AudioTiming.fromJson(Map<String, dynamic> json) {
    final rawStart = json['start_index'] ?? json['startIndex'];
    final rawEnd = json['end_index'] ?? json['endIndex'];
    final rawStep = json['step_index'] ?? json['stepIndex'];
    return AudioTiming(
      type: (json['type'] as String?) ?? 'audio_timing',
      startIndex: rawStart is num ? rawStart.toInt() : null,
      endIndex: rawEnd is num ? rawEnd.toInt() : null,
      startOffset: (json['start_offset'] ?? json['startOffset']) as String?,
      endOffset: (json['end_offset'] ?? json['endOffset']) as String?,
      stepIndex: rawStep is num ? rawStep.toInt() : null,
    );
  }

  /// Serializes this [AudioTiming] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (startIndex != null) 'start_index': startIndex,
    if (endIndex != null) 'end_index': endIndex,
    if (startOffset != null) 'start_offset': startOffset,
    if (endOffset != null) 'end_offset': endOffset,
    if (stepIndex != null) 'step_index': stepIndex,
  };
}

/// Token and live audio/video/standby duration statistics for an Interaction.
class LiveInteractionUsage {
  /// Total wall-clock seconds of active audio-only live inference.
  final int? totalAudioSeconds;

  /// Total wall-clock seconds of active audio and video live inference.
  final int? totalAudioVideoSeconds;

  /// Total wall-clock seconds spent in standby mode.
  final int? totalStandbySeconds;

  /// Total input tokens across the interaction.
  final int? totalInputTokens;

  /// Total output tokens across the interaction.
  final int? totalOutputTokens;

  /// Total cached input tokens.
  final int? totalCachedTokens;

  /// Total thought tokens for thinking models.
  final int? totalThoughtTokens;

  /// Total tool-use tokens.
  final int? totalToolUseTokens;

  /// Total tokens across prompt and output.
  final int? totalTokens;

  /// Creates a [LiveInteractionUsage] summary.
  const LiveInteractionUsage({
    this.totalAudioSeconds,
    this.totalAudioVideoSeconds,
    this.totalStandbySeconds,
    this.totalInputTokens,
    this.totalOutputTokens,
    this.totalCachedTokens,
    this.totalThoughtTokens,
    this.totalToolUseTokens,
    this.totalTokens,
  });

  /// Creates a [LiveInteractionUsage] from a JSON map.
  factory LiveInteractionUsage.fromJson(Map<String, dynamic> json) {
    int? readInt(String snake, String camel) {
      final v = json[snake] ?? json[camel];
      return v is num ? v.toInt() : null;
    }

    return LiveInteractionUsage(
      totalAudioSeconds: readInt('total_audio_seconds', 'totalAudioSeconds'),
      totalAudioVideoSeconds: readInt(
        'total_audio_video_seconds',
        'totalAudioVideoSeconds',
      ),
      totalStandbySeconds: readInt(
        'total_standby_seconds',
        'totalStandbySeconds',
      ),
      totalInputTokens: readInt('total_input_tokens', 'totalInputTokens'),
      totalOutputTokens: readInt('total_output_tokens', 'totalOutputTokens'),
      totalCachedTokens: readInt('total_cached_tokens', 'totalCachedTokens'),
      totalThoughtTokens: readInt(
        'total_thought_tokens',
        'totalThoughtTokens',
      ),
      totalToolUseTokens: readInt(
        'total_tool_use_tokens',
        'totalToolUseTokens',
      ),
      totalTokens: readInt('total_tokens', 'totalTokens'),
    );
  }

  /// Serializes this [LiveInteractionUsage] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (totalAudioSeconds != null) 'total_audio_seconds': totalAudioSeconds,
    if (totalAudioVideoSeconds != null)
      'total_audio_video_seconds': totalAudioVideoSeconds,
    if (totalStandbySeconds != null)
      'total_standby_seconds': totalStandbySeconds,
    if (totalInputTokens != null) 'total_input_tokens': totalInputTokens,
    if (totalOutputTokens != null) 'total_output_tokens': totalOutputTokens,
    if (totalCachedTokens != null) 'total_cached_tokens': totalCachedTokens,
    if (totalThoughtTokens != null) 'total_thought_tokens': totalThoughtTokens,
    if (totalToolUseTokens != null) 'total_tool_use_tokens': totalToolUseTokens,
    if (totalTokens != null) 'total_tokens': totalTokens,
  };
}

// ============================================================================
// Live Interactions Client Wire Events
// ============================================================================

/// Marks the start of user speech activity in manual-VAD mode.
class AudioActivityStart {
  /// Fixed wire event discriminator (`'input.audio.activity_start'`).
  final String eventType;

  /// Creates an [AudioActivityStart] event.
  const AudioActivityStart({
    this.eventType = 'input.audio.activity_start',
  });

  /// Creates an [AudioActivityStart] from a JSON map.
  factory AudioActivityStart.fromJson(Map<String, dynamic> json) =>
      AudioActivityStart(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'input.audio.activity_start',
      );

  /// Serializes this [AudioActivityStart] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Marks the end of user speech activity in manual-VAD mode.
class AudioActivityEnd {
  /// Fixed wire event discriminator (`'input.audio.activity_end'`).
  final String eventType;

  /// Creates an [AudioActivityEnd] event.
  const AudioActivityEnd({
    this.eventType = 'input.audio.activity_end',
  });

  /// Creates an [AudioActivityEnd] from a JSON map.
  factory AudioActivityEnd.fromJson(Map<String, dynamic> json) =>
      AudioActivityEnd(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'input.audio.activity_end',
      );

  /// Serializes this [AudioActivityEnd] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Audio data chunk for a continuous client-to-server audio stream.
class AudioStreamAppend {
  /// Fixed wire event discriminator (`'input.audio.append'`).
  final String eventType;

  /// Base64-encoded audio bytes.
  final String? data;

  /// Creates an [AudioStreamAppend] event.
  ///
  /// [data] may be a pre-encoded base64 [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), which are base64-encoded
  /// automatically via [encodeBase64FileInput].
  AudioStreamAppend({
    this.eventType = 'input.audio.append',
    Object? data,
  }) : data = encodeBase64FileInput(data);

  /// Creates an [AudioStreamAppend] by base64-encoding raw [bytes].
  factory AudioStreamAppend.fromBytes(List<int> bytes) =>
      AudioStreamAppend(data: bytes);

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates an [AudioStreamAppend] from a JSON map.
  factory AudioStreamAppend.fromJson(Map<String, dynamic> json) =>
      AudioStreamAppend(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'input.audio.append',
        data: json['data'],
      );

  /// Serializes this [AudioStreamAppend] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (data != null) 'data': data,
  };
}

/// Signals an optional microphone pause or mute without ending the interaction.
class AudioStreamStop {
  /// Fixed wire event discriminator (`'input.audio.stop'`).
  final String eventType;

  /// Creates an [AudioStreamStop] event.
  const AudioStreamStop({
    this.eventType = 'input.audio.stop',
  });

  /// Creates an [AudioStreamStop] from a JSON map.
  factory AudioStreamStop.fromJson(Map<String, dynamic> json) =>
      AudioStreamStop(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'input.audio.stop',
      );

  /// Serializes this [AudioStreamStop] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Video data chunk for a continuous client-to-server video stream.
class VideoStreamAppend {
  /// Fixed wire event discriminator (`'input.video.append'`).
  final String eventType;

  /// Base64-encoded video or image frame bytes.
  final String? data;

  /// MIME type of the video or image frame (e.g. `'image/jpeg'`).
  final String? mimeType;

  /// Optional stream identifier (e.g. `'camera'`, `'screen'`).
  final String? streamId;

  /// Creates a [VideoStreamAppend] event.
  VideoStreamAppend({
    this.eventType = 'input.video.append',
    Object? data,
    this.mimeType,
    this.streamId,
  }) : data = encodeBase64FileInput(data);

  /// Creates a [VideoStreamAppend] by base64-encoding raw [bytes].
  factory VideoStreamAppend.fromBytes({
    required List<int> bytes,
    String? mimeType,
    String? streamId,
  }) => VideoStreamAppend(
    data: bytes,
    mimeType: mimeType,
    streamId: streamId,
  );

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates a [VideoStreamAppend] from a JSON map.
  factory VideoStreamAppend.fromJson(Map<String, dynamic> json) =>
      VideoStreamAppend(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'input.video.append',
        data: json['data'],
        mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
        streamId: (json['stream_id'] ?? json['streamId']) as String?,
      );

  /// Serializes this [VideoStreamAppend] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (streamId != null) 'stream_id': streamId,
  };
}

/// Atomic client input payload on a bidirectional Live Interaction stream.
class InputEvent {
  /// Fixed wire event discriminator (`'input'`).
  final String eventType;

  /// Content blocks (`Map<String, dynamic>`, [ImageContent], [DocumentContent],
  /// [AudioContent], or [VideoContent]).
  final List<Object>? content;

  /// Delivery mode (`'queue'`, `'immediate'`, or `'silent'`).
  final String? mode;

  /// Creates an [InputEvent].
  const InputEvent({
    this.eventType = 'input',
    this.content,
    this.mode,
  });

  /// Creates an [InputEvent] from a JSON map.
  factory InputEvent.fromJson(Map<String, dynamic> json) {
    final rawContent = json['content'];
    return InputEvent(
      eventType:
          (json['event_type'] ?? json['eventType']) as String? ?? 'input',
      content: rawContent is List ? rawContent.cast<Object>() : null,
      mode: json['mode'] as String?,
    );
  }

  /// Serializes this [InputEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (content != null)
      'content': content!
          .map((e) => _normalizeInteractionWireObject(e))
          .toList(),
    if (mode != null) 'mode': mode,
  };
}

/// Updates the configuration of an ongoing Live Interaction (`'interaction.update'`).
class InteractionConfigUpdate {
  /// Fixed wire event discriminator (`'interaction.update'`).
  final String eventType;

  /// Updated system instruction (empty string `''` clears it).
  final String? systemInstruction;

  /// Updated list of tools.
  ///
  /// When `null`, existing tools are unchanged. When `[]`, all tools are cleared.
  final List<Object>? tools;

  /// Creates an [InteractionConfigUpdate] event.
  const InteractionConfigUpdate({
    this.eventType = 'interaction.update',
    this.systemInstruction,
    this.tools,
  });

  /// Creates an [InteractionConfigUpdate] from a JSON map.
  factory InteractionConfigUpdate.fromJson(Map<String, dynamic> json) {
    final rawTools = json['tools'];
    return InteractionConfigUpdate(
      eventType:
          (json['event_type'] ?? json['eventType']) as String? ??
          'interaction.update',
      systemInstruction:
          (json['system_instruction'] ?? json['systemInstruction']) as String?,
      tools: rawTools is List ? rawTools.cast<Object>() : null,
    );
  }

  /// Serializes this [InteractionConfigUpdate] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (systemInstruction != null) 'system_instruction': systemInstruction,
    if (tools != null)
      'tools': tools!.map((t) => _normalizeInteractionWireObject(t)).toList(),
  };
}

/// Result of executing a client-side [FunctionInvocation] call (`'function_result'`).
class FunctionResultEvent {
  /// Fixed wire event discriminator (`'function_result'`).
  final String eventType;

  /// ID of the [FunctionInvocation] call being responded to.
  final String? callId;

  /// Whether the tool call resulted in an error.
  final bool? isError;

  /// Name of the tool that was called.
  final String? name;

  /// Result payload of the tool call.
  final Object? result;

  /// Creates a [FunctionResultEvent].
  const FunctionResultEvent({
    this.eventType = 'function_result',
    this.callId,
    this.isError,
    this.name,
    this.result,
  });

  /// Creates a [FunctionResultEvent] from a JSON map.
  factory FunctionResultEvent.fromJson(Map<String, dynamic> json) =>
      FunctionResultEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'function_result',
        callId: (json['call_id'] ?? json['callId']) as String?,
        isError: (json['is_error'] ?? json['isError']) as bool?,
        name: json['name'] as String?,
        result: json['result'],
      );

  /// Serializes this [FunctionResultEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (callId != null) 'call_id': callId,
    if (isError != null) 'is_error': isError,
    if (name != null) 'name': name,
    if (result != null) 'result': result,
  };
}

// ============================================================================
// Live Interactions Server Wire Events
// ============================================================================

/// Server-to-client call to a client-side function (`'function_call'`).
class FunctionInvocation {
  /// Fixed wire event discriminator (`'function_call'`).
  final String eventType;

  /// Arguments to pass to the function.
  final Map<String, dynamic>? arguments;

  /// Call ID that must be propagated to [FunctionResultEvent.callId].
  final String? callId;

  /// Name of the tool to call.
  final String? name;

  /// Creates a [FunctionInvocation] event.
  const FunctionInvocation({
    this.eventType = 'function_call',
    this.arguments,
    this.callId,
    this.name,
  });

  /// Creates a [FunctionInvocation] from a JSON map.
  factory FunctionInvocation.fromJson(Map<String, dynamic> json) {
    final rawArgs = json['arguments'];
    return FunctionInvocation(
      eventType:
          (json['event_type'] ?? json['eventType']) as String? ??
          'function_call',
      arguments: rawArgs is Map ? Map<String, dynamic>.from(rawArgs) : null,
      callId: (json['call_id'] ?? json['callId']) as String?,
      name: json['name'] as String?,
    );
  }

  /// Serializes this [FunctionInvocation] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (arguments != null) 'arguments': arguments,
    if (callId != null) 'call_id': callId,
    if (name != null) 'name': name,
  };
}

/// Signals that the live media session has resumed active inference (`'media.active'`).
class MediaActiveEvent {
  /// Fixed wire event discriminator (`'media.active'`).
  final String eventType;

  /// Reason the session resumed active inference (see [MediaActiveReason]).
  final String? reason;

  /// Creates a [MediaActiveEvent].
  const MediaActiveEvent({
    this.eventType = 'media.active',
    this.reason,
  });

  /// Creates a [MediaActiveEvent] from a JSON map.
  factory MediaActiveEvent.fromJson(Map<String, dynamic> json) =>
      MediaActiveEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'media.active',
        reason: json['reason'] as String?,
      );

  /// Serializes this [MediaActiveEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (reason != null) 'reason': reason,
  };
}

/// Signals that the live media session has entered standby mode (`'media.standby'`).
class MediaStandbyEvent {
  /// Fixed wire event discriminator (`'media.standby'`).
  final String eventType;

  /// Reason the session entered standby mode (see [MediaStandbyReason]).
  final String? reason;

  /// Creates a [MediaStandbyEvent].
  const MediaStandbyEvent({
    this.eventType = 'media.standby',
    this.reason,
  });

  /// Creates a [MediaStandbyEvent] from a JSON map.
  factory MediaStandbyEvent.fromJson(Map<String, dynamic> json) =>
      MediaStandbyEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'media.standby',
        reason: json['reason'] as String?,
      );

  /// Serializes this [MediaStandbyEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (reason != null) 'reason': reason,
  };
}

/// Starts a server-to-client audio output stream (`'output.audio.start'`).
class OutputAudioStreamStart {
  /// Fixed wire event discriminator (`'output.audio.start'`).
  final String eventType;

  /// Audio MIME type/encoding (e.g. `'audio/pcm;rate=24000'`).
  final String? mimeType;

  /// Server-assigned identifier of this output audio stream (e.g. `'out_0'`).
  final String? streamId;

  /// Creates an [OutputAudioStreamStart] event.
  const OutputAudioStreamStart({
    this.eventType = 'output.audio.start',
    this.mimeType,
    this.streamId,
  });

  /// Creates an [OutputAudioStreamStart] from a JSON map.
  factory OutputAudioStreamStart.fromJson(Map<String, dynamic> json) =>
      OutputAudioStreamStart(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.audio.start',
        mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
        streamId: (json['stream_id'] ?? json['streamId']) as String?,
      );

  /// Serializes this [OutputAudioStreamStart] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (mimeType != null) 'mime_type': mimeType,
    if (streamId != null) 'stream_id': streamId,
  };
}

/// Audio data chunk for a server-to-client output audio stream (`'output.audio.append'`).
class OutputAudioStreamAppend {
  /// Fixed wire event discriminator (`'output.audio.append'`).
  final String eventType;

  /// Base64-encoded audio bytes.
  final String? data;

  /// Identifier of the output audio stream this chunk belongs to.
  final String? streamId;

  /// Creates an [OutputAudioStreamAppend] event.
  OutputAudioStreamAppend({
    this.eventType = 'output.audio.append',
    Object? data,
    this.streamId,
  }) : data = encodeBase64FileInput(data);

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates an [OutputAudioStreamAppend] from a JSON map.
  factory OutputAudioStreamAppend.fromJson(Map<String, dynamic> json) =>
      OutputAudioStreamAppend(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.audio.append',
        data: json['data'],
        streamId: (json['stream_id'] ?? json['streamId']) as String?,
      );

  /// Serializes this [OutputAudioStreamAppend] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (data != null) 'data': data,
    if (streamId != null) 'stream_id': streamId,
  };
}

/// Stops a server-to-client audio output stream (`'output.audio.stop'`).
class OutputAudioStreamStop {
  /// Fixed wire event discriminator (`'output.audio.stop'`).
  final String eventType;

  /// Identifier of the output audio stream being stopped.
  final String? streamId;

  /// Creates an [OutputAudioStreamStop] event.
  const OutputAudioStreamStop({
    this.eventType = 'output.audio.stop',
    this.streamId,
  });

  /// Creates an [OutputAudioStreamStop] from a JSON map.
  factory OutputAudioStreamStop.fromJson(Map<String, dynamic> json) =>
      OutputAudioStreamStop(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.audio.stop',
        streamId: (json['stream_id'] ?? json['streamId']) as String?,
      );

  /// Serializes this [OutputAudioStreamStop] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (streamId != null) 'stream_id': streamId,
  };
}

/// Signals that the model's current output was interrupted (`'output.interrupted'`).
class OutputInterruptedEvent {
  /// Fixed wire event discriminator (`'output.interrupted'`).
  final String eventType;

  /// Creates an [OutputInterruptedEvent].
  const OutputInterruptedEvent({
    this.eventType = 'output.interrupted',
  });

  /// Creates an [OutputInterruptedEvent] from a JSON map.
  factory OutputInterruptedEvent.fromJson(Map<String, dynamic> json) =>
      OutputInterruptedEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.interrupted',
      );

  /// Serializes this [OutputInterruptedEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Starts a live speech transcript utterance (`'output.transcript.start'`).
class TranscriptEventStart {
  /// Fixed wire event discriminator (`'output.transcript.start'`).
  final String eventType;

  /// Speaker/direction of the audio stream (`'user'` or `'model'`).
  final String? source;

  /// Audio stream identifier this transcript belongs to.
  final String? streamId;

  /// Server-assigned identifier for this transcript (e.g. `'tr_0'`).
  final String? transcriptId;

  /// Creates a [TranscriptEventStart] event.
  const TranscriptEventStart({
    this.eventType = 'output.transcript.start',
    this.source,
    this.streamId,
    this.transcriptId,
  });

  /// Creates a [TranscriptEventStart] from a JSON map.
  factory TranscriptEventStart.fromJson(Map<String, dynamic> json) =>
      TranscriptEventStart(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.transcript.start',
        source: json['source'] as String?,
        streamId: (json['stream_id'] ?? json['streamId']) as String?,
        transcriptId:
            (json['transcript_id'] ?? json['transcriptId']) as String?,
      );

  /// Serializes this [TranscriptEventStart] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (source != null) 'source': source,
    if (streamId != null) 'stream_id': streamId,
    if (transcriptId != null) 'transcript_id': transcriptId,
  };
}

/// Incremental text delta for an open live speech transcript (`'output.transcript.delta'`).
class TranscriptEventDelta {
  /// Fixed wire event discriminator (`'output.transcript.delta'`).
  final String eventType;

  /// Incremental, non-cumulative transcript text delta (may be `''` to clear a
  /// pending interim tail).
  final String? text;

  /// Identifier of the transcript this delta belongs to.
  final String? transcriptId;

  /// Whether this delta is `'final'` or `'interim'`.
  final String? transcriptionType;

  /// Creates a [TranscriptEventDelta] event.
  const TranscriptEventDelta({
    this.eventType = 'output.transcript.delta',
    this.text,
    this.transcriptId,
    this.transcriptionType,
  });

  /// Creates a [TranscriptEventDelta] from a JSON map.
  factory TranscriptEventDelta.fromJson(Map<String, dynamic> json) =>
      TranscriptEventDelta(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.transcript.delta',
        text: json['text'] as String?,
        transcriptId:
            (json['transcript_id'] ?? json['transcriptId']) as String?,
        transcriptionType:
            (json['transcription_type'] ?? json['transcriptionType'])
                as String?,
      );

  /// Serializes this [TranscriptEventDelta] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (text != null) 'text': text,
    if (transcriptId != null) 'transcript_id': transcriptId,
    if (transcriptionType != null) 'transcription_type': transcriptionType,
  };
}

/// Signals the end of a live speech transcript utterance (`'output.transcript.stop'`).
class TranscriptEventStop {
  /// Fixed wire event discriminator (`'output.transcript.stop'`).
  final String eventType;

  /// Identifier of the transcript being closed.
  final String? transcriptId;

  /// Creates a [TranscriptEventStop] event.
  const TranscriptEventStop({
    this.eventType = 'output.transcript.stop',
    this.transcriptId,
  });

  /// Creates a [TranscriptEventStop] from a JSON map.
  factory TranscriptEventStop.fromJson(Map<String, dynamic> json) =>
      TranscriptEventStop(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'output.transcript.stop',
        transcriptId:
            (json['transcript_id'] ?? json['transcriptId']) as String?,
      );

  /// Serializes this [TranscriptEventStop] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (transcriptId != null) 'transcript_id': transcriptId,
  };
}

/// Alias for [InteractionRequiresReconnectionEvent] matching upstream
/// `ReconnectionRequiredEvent` naming.
typedef ReconnectionRequiredEvent = InteractionRequiresReconnectionEvent;
