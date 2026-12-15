// ignore_for_file: constant_identifier_names

part of '../models.dart';


/// Thinking controls for models that can emit thought content.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class ThinkingConfig {
  /// Optional. If `true`, the model will include its thoughts in the response.
  ///
  /// Thoughts are the intermediate steps the model takes to arrive at the final
  /// response and are returned only when available.
  final bool? includeThoughts;

  /// Maximum token budget reserved for internal reasoning.
  final int? thinkingBudget;

  /// Discrete thinking effort level (from [ThinkingLevel.MINIMAL] to [ThinkingLevel.XHIGH]).
  final ThinkingLevel? thinkingLevel;

  /// Creates a [ThinkingConfig].
  ThinkingConfig({
    this.includeThoughts,
    this.thinkingBudget,
    this.thinkingLevel,
  });

  /// Creates a [ThinkingConfig] from a JSON map.
  ///
  /// Supports both `snake_case` and `camelCase` keys, as well as uppercase
  /// (`'XHIGH'`) and lowercase (`'xhigh'`) [thinkingLevel] wire values.
  factory ThinkingConfig.fromJson(Map<String, dynamic> json) {
    final rawLevel = json['thinking_level'] ?? json['thinkingLevel'];
    return _$ThinkingConfigFromJson({
      ...json,
      if (!json.containsKey('include_thoughts') &&
          json.containsKey('includeThoughts'))
        'include_thoughts': json['includeThoughts'],
      if (!json.containsKey('thinking_budget') &&
          json.containsKey('thinkingBudget'))
        'thinking_budget': json['thinkingBudget'],
      if (rawLevel != null)
        'thinking_level': rawLevel is String
            ? rawLevel.toUpperCase()
            : rawLevel,
    });
  }

  /// Serializes this [ThinkingConfig] to a JSON map.
  Map<String, dynamic> toJson() => _$ThinkingConfigToJson(this);
}

/// Stream translation settings for Live sessions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class TranslationConfig {
  /// Optional. If `true`, the model will generate audio when the target
  /// language is spoken, essentially parroting the input. If `false`, no audio
  /// is produced for the target language.
  final bool? echoTargetLanguage;

  /// Required. The target language for translation.
  ///
  /// Supported values are BCP-47 language codes (e.g. `"en"`, `"es"`, `"fr"`).
  final String? targetLanguageCode;

  TranslationConfig({this.echoTargetLanguage, this.targetLanguageCode});

  factory TranslationConfig.fromJson(Map<String, dynamic> json) =>
      _$TranslationConfigFromJson(json);

  Map<String, dynamic> toJson() => _$TranslationConfigToJson(this);
}

/// Deprecated alias for [TranslationConfig].
@Deprecated('Use TranslationConfig instead.')
typedef StreamTranslationConfig = TranslationConfig;

/// Request-level prefix caching controls.
///
/// Not supported in Gemini Enterprise / Vertex AI mode.
class RequestCacheControl {
  /// Required. Request-level prefix caching mode.
  final RequestCacheControlMode? mode;

  /// Creates a [RequestCacheControl].
  const RequestCacheControl({this.mode});

  /// Creates a [RequestCacheControl] from a JSON map.
  factory RequestCacheControl.fromJson(Map<String, dynamic> json) {
    final raw = json['mode'];
    RequestCacheControlMode? parsed;
    if (raw is RequestCacheControlMode) {
      parsed = raw;
    } else if (raw != null) {
      final upper = raw.toString().toUpperCase();
      parsed = RequestCacheControlMode.values.firstWhere(
        (v) => v.name == upper,
        orElse: () => RequestCacheControlMode.MODE_UNSPECIFIED,
      );
    }
    return RequestCacheControl(mode: parsed);
  }

  /// Serializes this [RequestCacheControl] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (mode != null) 'mode': mode!.name,
  };
}

/// Generation parameters used when starting a Live API session.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class GenerationConfig {
  final double? temperature;
  final int? topK;
  final double? topP;
  final int? maxOutputTokens;
  final List<Modality>? responseModalities;
  final MediaResolution? mediaResolution;
  final int? seed;
  final SpeechConfig? speechConfig;
  final ThinkingConfig? thinkingConfig;
  final bool? enableAffectiveDialog;
  final TranslationConfig? translationConfig;
  final AudioTranscriptionConfig? audioTranscriptionConfig;
  final Map<String, String>? labels;

  /// Whether arguments of a single function call stream out in multiple delta
  /// pieces when streaming responses.
  final bool? streamFunctionCallArguments;

  /// Request-level prefix caching controls.
  ///
  /// When omitted, the project or platform default applies.
  final RequestCacheControl? cacheControl;

  GenerationConfig({
    this.temperature,
    this.topK,
    this.topP,
    this.maxOutputTokens,
    this.responseModalities,
    this.mediaResolution,
    this.seed,
    this.speechConfig,
    this.thinkingConfig,
    this.enableAffectiveDialog,
    this.translationConfig,
    this.audioTranscriptionConfig,
    this.labels,
    this.streamFunctionCallArguments,
    this.cacheControl,
  });

  /// Deprecated alias for [translationConfig].
  @Deprecated('Use translationConfig instead.')
  TranslationConfig? get streamTranslationConfig => translationConfig;

  factory GenerationConfig.fromJson(Map<String, dynamic> json) =>
      _$GenerationConfigFromJson({
        ...json,
        if (!json.containsKey('stream_function_call_arguments') &&
            json.containsKey('streamFunctionCallArguments'))
          'stream_function_call_arguments':
              json['streamFunctionCallArguments'],
        if (!json.containsKey('cache_control') &&
            json.containsKey('cacheControl'))
          'cache_control': json['cacheControl'],
      });

  Map<String, dynamic> toJson() => _$GenerationConfigToJson(this);

  /// Returns a plain [GenerationConfig] containing only base generation fields.
  GenerationConfig toBaseGenerationConfig({bool includeLabels = true}) =>
      GenerationConfig(
        temperature: temperature,
        topK: topK,
        topP: topP,
        maxOutputTokens: maxOutputTokens,
        responseModalities: responseModalities,
        mediaResolution: mediaResolution,
        seed: seed,
        speechConfig: speechConfig,
        thinkingConfig: thinkingConfig,
        enableAffectiveDialog: enableAffectiveDialog,
        translationConfig: translationConfig,
        audioTranscriptionConfig: audioTranscriptionConfig,
        labels: includeLabels ? labels : null,
        streamFunctionCallArguments: streamFunctionCallArguments,
        cacheControl: cacheControl,
      );
}


// ============================================================================
// Live API Setup & Config Models
// ============================================================================

/// Automatic voice activity detection settings for realtime audio.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class AutomaticActivityDetection {
  final bool? disabled;
  final StartSensitivity? startOfSpeechSensitivity;
  final EndSensitivity? endOfSpeechSensitivity;

  /// The duration of audio in milliseconds to include before speech is detected.
  ///
  /// This look-back ensures the model captures the full onset of speech,
  /// including the first syllable, which may start before voice activity
  /// detection triggers. A smaller value may cause the beginning of words to
  /// be clipped.
  final int? prefixPaddingMs;
  final int? silenceDurationMs;

  AutomaticActivityDetection({
    this.disabled,
    this.startOfSpeechSensitivity,
    this.endOfSpeechSensitivity,
    this.prefixPaddingMs,
    this.silenceDurationMs,
  });

  factory AutomaticActivityDetection.fromJson(Map<String, dynamic> json) =>
      _$AutomaticActivityDetectionFromJson(json);

  Map<String, dynamic> toJson() => _$AutomaticActivityDetectionToJson(this);
}

/// Realtime input settings sent during session setup.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class RealtimeInputConfig {
  final AutomaticActivityDetection? automaticActivityDetection;
  final ActivityHandling? activityHandling;
  final TurnCoverage? turnCoverage;

  /// If true, enables interim transcript timestamps.
  final bool? interimTranscriptTimestampEnabled;

  RealtimeInputConfig({
    this.automaticActivityDetection,
    this.activityHandling,
    this.turnCoverage,
    this.interimTranscriptTimestampEnabled,
  });

  factory RealtimeInputConfig.fromJson(Map<String, dynamic> json) =>
      _$RealtimeInputConfigFromJson(json);

  Map<String, dynamic> toJson() => _$RealtimeInputConfigToJson(this);
}

/// Session resumption settings for reconnectable sessions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class SessionResumptionConfig {
  final String? handle;
  final bool? transparent;

  SessionResumptionConfig({this.handle, this.transparent});

  factory SessionResumptionConfig.fromJson(Map<String, dynamic> json) =>
      _$SessionResumptionConfigFromJson(json);

  Map<String, dynamic> toJson() => _$SessionResumptionConfigToJson(this);
}

/// Sliding window targets used during context compression.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class SlidingWindow {
  final String? targetTokens;

  /// Creates a [SlidingWindow] configuration.
  ///
  /// [targetTokens] accepts an `int` or `String` token count.
  SlidingWindow({Object? targetTokens})
    : targetTokens = targetTokens?.toString();

  factory SlidingWindow.fromJson(Map<String, dynamic> json) =>
      _$SlidingWindowFromJson({
        ...json,
        if ((json['target_tokens'] ?? json['targetTokens']) != null)
          'target_tokens':
              (json['target_tokens'] ?? json['targetTokens']).toString(),
      });

  Map<String, dynamic> toJson() => _$SlidingWindowToJson(this);
}

/// Context compression settings for long-running sessions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class ContextWindowCompressionConfig {
  final String? triggerTokens;
  final SlidingWindow? slidingWindow;

  /// Creates a [ContextWindowCompressionConfig].
  ///
  /// [triggerTokens] accepts an `int` or `String` token threshold.
  ContextWindowCompressionConfig({Object? triggerTokens, this.slidingWindow})
    : triggerTokens = triggerTokens?.toString();

  factory ContextWindowCompressionConfig.fromJson(Map<String, dynamic> json) =>
      _$ContextWindowCompressionConfigFromJson({
        ...json,
        if ((json['trigger_tokens'] ?? json['triggerTokens']) != null)
          'trigger_tokens':
              (json['trigger_tokens'] ?? json['triggerTokens']).toString(),
        if (json['slidingWindow'] != null && json['sliding_window'] == null)
          'sliding_window': json['slidingWindow'],
      });

  Map<String, dynamic> toJson() => _$ContextWindowCompressionConfigToJson(this);
}

/// Indicates the language of the audio should be automatically detected.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class LanguageAuto {
  /// Creates a language auto-detection marker.
  LanguageAuto();

  /// Creates a [LanguageAuto] from a JSON payload.
  factory LanguageAuto.fromJson(Map<String, dynamic> json) =>
      _$LanguageAutoFromJson(json);

  /// Converts this marker to a JSON payload.
  Map<String, dynamic> toJson() => _$LanguageAutoToJson(this);
}

/// Provides hints to the model about possible languages present in the audio.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class LanguageHints {
  final List<String>? languageCodes;

  LanguageHints({this.languageCodes});

  factory LanguageHints.fromJson(Map<String, dynamic> json) =>
      _$LanguageHintsFromJson(json);

  Map<String, dynamic> toJson() => _$LanguageHintsToJson(this);
}

/// Configures transcription mode for audio transcription.
@JsonEnum(alwaysCreate: true)
enum AudioTranscriptionConfigMode {
  @JsonValue('MODE_UNSPECIFIED')
  MODE_UNSPECIFIED,
  @JsonValue('VERBATIM')
  VERBATIM,
  @JsonValue('SMART')
  SMART,
}

/// Audio transcription settings for input or output streams.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class AudioTranscriptionConfig {
  /// BCP-47 language codes providing hints about the languages present in the audio.
  ///
  /// If omitted or empty, defaults to automatic language detection. Standard upstream
  /// field (preferred over deprecated [languageHints] and [languageAuto]).
  final List<String>? languageCodes;

  /// The model will detect the language automatically.
  ///
  /// Do not use together with [languageHints].
  final LanguageAuto? languageAuto;

  /// Specifies one or more languages in the audio.
  ///
  /// Do not use together with [languageAuto].
  final LanguageHints? languageHints;

  /// A list of custom vocabulary phrases which bias the ASR model to improve
  /// recognition of these specific terms.
  ///
  /// Prefer this over [adaptationPhrases].
  final List<String>? customVocabulary;

  /// Deprecated: use [customVocabulary] instead.
  ///
  /// A list of phrases used for speech adaptation, which biases the ASR model
  /// to improve recognition of these specific terms.
  @Deprecated('Use customVocabulary instead.')
  final List<String>? adaptationPhrases;

  /// Whether word-level timestamp generation is enabled.
  final bool? wordTimestamp;

  /// Whether speaker diarization is enabled.
  final bool? diarization;

  /// Configures transcription mode (`VERBATIM` or `SMART`).
  ///
  /// Defaults to `VERBATIM` transcription if unspecified.
  final AudioTranscriptionConfigMode? mode;

  /// The source text to be edited or rewritten via voice instructions.
  ///
  /// When provided in [AudioTranscriptionConfigMode.SMART] mode, the model
  /// evaluates the audio input against this text and emits the complete
  /// replacement text in the candidate response rather than appending to it.
  final String? sourceText;

  /// Creates an [AudioTranscriptionConfig].
  AudioTranscriptionConfig({
    this.languageCodes,
    this.languageAuto,
    this.languageHints,
    this.customVocabulary,
    // ignore: deprecated_member_use_from_same_package
    this.adaptationPhrases,
    this.wordTimestamp,
    this.diarization,
    this.mode,
    this.sourceText,
  });

  /// Creates an [AudioTranscriptionConfig] from a JSON map.
  factory AudioTranscriptionConfig.fromJson(Map<String, dynamic> json) =>
      _$AudioTranscriptionConfigFromJson({
        ...json,
        if (!json.containsKey('word_timestamp') &&
            json.containsKey('wordTimestamp'))
          'word_timestamp': json['wordTimestamp'],
        if (!json.containsKey('source_text') && json.containsKey('sourceText'))
          'source_text': json['sourceText'],
      });

  /// Serializes this [AudioTranscriptionConfig] to a JSON map.
  Map<String, dynamic> toJson() => _$AudioTranscriptionConfigToJson(this);
}

/// Configuration for smart transcription mode in interactions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class SmartTranscriptionMode {
  /// The mode type identifier, always `'smart'`.
  final String type;

  /// The source text to be edited or rewritten via voice instructions.
  ///
  /// When provided, the model performs voice-driven editing and outputs the
  /// finalized replacement text.
  final String? sourceText;

  /// Creates a [SmartTranscriptionMode] configuration.
  SmartTranscriptionMode({this.type = 'smart', this.sourceText});

  /// Creates a [SmartTranscriptionMode] from a JSON map.
  factory SmartTranscriptionMode.fromJson(Map<String, dynamic> json) =>
      _$SmartTranscriptionModeFromJson({
        ...json,
        if (!json.containsKey('source_text') && json.containsKey('sourceText'))
          'source_text': json['sourceText'],
      });

  /// Serializes this [SmartTranscriptionMode] to a JSON map.
  Map<String, dynamic> toJson() => _$SmartTranscriptionModeToJson(this);
}

/// Proactivity options for realtime audio and video Live sessions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class ProactivityConfig {
  /// Whether proactive audio is enabled.
  ///
  /// When enabled, the model can ignore out-of-context speech or stay silent
  /// when the user has not made a request yet.
  final bool? proactiveAudio;

  /// Whether proactive video generation is enabled.
  ///
  /// When enabled, the system may trigger a generation on each received image.
  /// Requires [proactiveAudio] to be enabled. The rate of generation depends on
  /// the incoming image frame rate and can significantly increase token cost.
  final bool? proactiveVideo;

  /// Creates a [ProactivityConfig].
  ProactivityConfig({this.proactiveAudio, this.proactiveVideo});

  /// Creates a [ProactivityConfig] from a JSON map.
  ///
  /// Supports both `snake_case` (`proactive_audio`, `proactive_video`) and
  /// `camelCase` (`proactiveAudio`, `proactiveVideo`) keys.
  factory ProactivityConfig.fromJson(Map<String, dynamic> json) =>
      _$ProactivityConfigFromJson({
        ...json,
        if (!json.containsKey('proactive_audio') &&
            json.containsKey('proactiveAudio'))
          'proactive_audio': json['proactiveAudio'],
        if (!json.containsKey('proactive_video') &&
            json.containsKey('proactiveVideo'))
          'proactive_video': json['proactiveVideo'],
      });

  /// Serializes this [ProactivityConfig] to a JSON map.
  Map<String, dynamic> toJson() => _$ProactivityConfigToJson(this);
}

/// Configuration for history exchange between client and server.
///
/// When [initialHistoryInClientContent] is `true`, after sending
/// `setup_complete` the server waits for `client_content` messages until
/// `turn_complete` is `true`. This initial history will not trigger a model
/// call and may end with model content. After `turn_complete` the client can
/// start the realtime conversation via `realtime_input`.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class HistoryConfig {
  final bool? initialHistoryInClientContent;

  HistoryConfig({this.initialHistoryInClientContent});

  factory HistoryConfig.fromJson(Map<String, dynamic> json) =>
      _$HistoryConfigFromJson(json);

  Map<String, dynamic> toJson() => _$HistoryConfigToJson(this);
}

/// Safety settings to block unsafe content in Gemini responses.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class SafetySetting {
  final HarmCategory? category;
  final HarmBlockMethod? method;
  final HarmBlockThreshold? threshold;

  SafetySetting({this.category, this.method, this.threshold});

  factory SafetySetting.fromJson(Map<String, dynamic> json) =>
      _$SafetySettingFromJson(json);

  Map<String, dynamic> toJson() => _$SafetySettingToJson(this);
}

/// A customized avatar reference image.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class CustomizedAvatar {
  final String? imageMimeType;
  final String? imageData;

  CustomizedAvatar({this.imageMimeType, this.imageData});

  factory CustomizedAvatar.fromJson(Map<String, dynamic> json) =>
      _$CustomizedAvatarFromJson(json);

  Map<String, dynamic> toJson() => _$CustomizedAvatarToJson(this);
}

/// Avatar options for live video-capable sessions.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class AvatarConfig {
  final String? avatarName;
  final CustomizedAvatar? customizedAvatar;
  final int? audioBitrateBps;
  final int? videoBitrateBps;

  AvatarConfig({
    this.avatarName,
    this.customizedAvatar,
    this.audioBitrateBps,
    this.videoBitrateBps,
  });

  factory AvatarConfig.fromJson(Map<String, dynamic> json) =>
      _$AvatarConfigFromJson(json);

  Map<String, dynamic> toJson() => _$AvatarConfigToJson(this);
}

/// The initial setup message sent when opening a Live API session.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class LiveClientSetup {
  final String model;
  final GenerationConfig? generationConfig;
  final Content? systemInstruction;
  final List<Tool>? tools;
  final RealtimeInputConfig? realtimeInputConfig;
  final SessionResumptionConfig? sessionResumption;
  final ContextWindowCompressionConfig? contextWindowCompression;
  final AudioTranscriptionConfig? inputAudioTranscription;
  final AudioTranscriptionConfig? outputAudioTranscription;
  final ProactivityConfig? proactivity;
  final bool? explicitVadSignal;
  final AvatarConfig? avatarConfig;
  final List<SafetySetting>? safetySettings;

  /// Configures the exchange of history between the client and the server.
  final HistoryConfig? historyConfig;

  /// User-defined metadata labels for tracking or billing categorization.
  final Map<String, String>? labels;

  LiveClientSetup({
    required this.model,
    this.generationConfig,
    this.systemInstruction,
    this.tools,
    this.realtimeInputConfig,
    this.sessionResumption,
    this.contextWindowCompression,
    this.inputAudioTranscription,
    this.outputAudioTranscription,
    this.proactivity,
    this.explicitVadSignal,
    this.avatarConfig,
    this.safetySettings,
    this.historyConfig,
    this.labels,
  });

  factory LiveClientSetup.fromJson(Map<String, dynamic> json) =>
      _$LiveClientSetupFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$LiveClientSetupToJson(this);
    if (generationConfig != null) {
      json['generationConfig'] = generationConfig!.toJson();
    }
    if (systemInstruction != null) {
      json['systemInstruction'] = systemInstruction!.toJson();
    }
    if (realtimeInputConfig != null) {
      json['realtimeInputConfig'] = realtimeInputConfig!.toJson();
    }
    if (sessionResumption != null) {
      json['sessionResumption'] = sessionResumption!.toJson();
    }
    if (contextWindowCompression != null) {
      json['contextWindowCompression'] = contextWindowCompression!.toJson();
    }
    if (inputAudioTranscription != null) {
      json['inputAudioTranscription'] = inputAudioTranscription!.toJson();
    }
    if (outputAudioTranscription != null) {
      json['outputAudioTranscription'] = outputAudioTranscription!.toJson();
    }
    if (proactivity != null) {
      json['proactivity'] = proactivity!.toJson();
    }
    if (explicitVadSignal != null) {
      json['explicitVadSignal'] = explicitVadSignal;
    }
    if (avatarConfig != null) {
      json['avatarConfig'] = avatarConfig!.toJson();
    }
    if (safetySettings != null) {
      json['safetySettings'] = safetySettings!.map((e) => e.toJson()).toList();
    }
    if (historyConfig != null) {
      json['historyConfig'] = historyConfig!.toJson();
    }
    if (labels != null) {
      json['labels'] = labels;
    }
    return json;
  }
}

/// HTTP and WebSocket transport options for API requests and Live sessions.
///
/// Mirrors `HttpOptions` in the upstream `@google/genai` (JS/TS) and
/// `google-genai` (Python) SDKs.
@JsonSerializable(includeIfNull: false, fieldRename: FieldRename.snake)
class HttpOptions {
  /// The base URL for the AI platform service endpoint.
  final String? baseUrl;

  /// Specifies the version of the API to use (e.g. `'v1beta'`, `'v1alpha'`).
  final String? apiVersion;

  /// Additional HTTP headers to be sent with the request or WebSocket handshake.
  final Map<String, String>? headers;

  /// Timeout for the request in milliseconds.
  final int? timeout;

  /// Extra parameters to add to the request body.
  final Map<String, dynamic>? extraBody;

  /// HTTP retry options for the request.
  final Map<String, dynamic>? retryOptions;

  /// Args passed to the HTTP client.
  final Map<String, dynamic>? clientArgs;

  /// Args passed to the async HTTP client.
  final Map<String, dynamic>? asyncClientArgs;

  /// Creates [HttpOptions].
  const HttpOptions({
    this.baseUrl,
    this.apiVersion,
    this.headers,
    this.timeout,
    this.extraBody,
    this.retryOptions,
    this.clientArgs,
    this.asyncClientArgs,
  });

  /// Parses an [HttpOptions] from `null`, an [HttpOptions] instance, or a
  /// `Map<String, dynamic>`.
  static HttpOptions? parse(Object? value) {
    if (value == null) return null;
    if (value is HttpOptions) return value;
    if (value is Map<String, dynamic>) {
      return HttpOptions.fromJson(value);
    }
    throw ArgumentError.value(
      value,
      'httpOptions',
      'Must be an HttpOptions or Map<String, dynamic>.',
    );
  }

  /// Creates [HttpOptions] from a JSON map (supports both `camelCase` and `snake_case`).
  factory HttpOptions.fromJson(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{
      ...json,
      if (!json.containsKey('base_url') && json.containsKey('baseUrl'))
        'base_url': json['baseUrl'],
      if (!json.containsKey('api_version') && json.containsKey('apiVersion'))
        'api_version': json['apiVersion'],
      if (!json.containsKey('extra_body') && json.containsKey('extraBody'))
        'extra_body': json['extraBody'],
      if (!json.containsKey('retry_options') &&
          json.containsKey('retryOptions'))
        'retry_options': json['retryOptions'],
      if (!json.containsKey('client_args') && json.containsKey('clientArgs'))
        'client_args': json['clientArgs'],
      if (!json.containsKey('async_client_args') &&
          json.containsKey('asyncClientArgs'))
        'async_client_args': json['asyncClientArgs'],
    };
    return _$HttpOptionsFromJson(normalized);
  }

  /// Serializes this [HttpOptions] to a JSON map.
  Map<String, dynamic> toJson() => _$HttpOptionsToJson(this);

  /// Returns a new [HttpOptions] patched with non-null fields from [patch].
  ///
  /// Header maps from both options are merged, with [patch] headers taking
  /// precedence over existing headers.
  HttpOptions merge(HttpOptions? patch) {
    if (patch == null) return this;
    final mergedHeaders = (headers != null || patch.headers != null)
        ? <String, String>{...?headers, ...?patch.headers}
        : null;
    return HttpOptions(
      baseUrl: patch.baseUrl ?? baseUrl,
      apiVersion: patch.apiVersion ?? apiVersion,
      headers: mergedHeaders,
      timeout: patch.timeout ?? timeout,
      extraBody: patch.extraBody ?? extraBody,
      retryOptions: patch.retryOptions ?? retryOptions,
      clientArgs: patch.clientArgs ?? clientArgs,
      asyncClientArgs: patch.asyncClientArgs ?? asyncClientArgs,
    );
  }
}

/// Configuration for automatic HTTP request retries with exponential backoff
/// and jitter in [ApiClient].
///
/// Mirrors `HttpRetryOptions` in the upstream `google-genai` SDK.
class HttpRetryOptions {
  /// Default maximum number of attempts, including the initial request.
  static const int defaultAttempts = 5;

  /// Default initial backoff delay in seconds.
  static const double defaultInitialDelay = 1.0;

  /// Default maximum backoff delay in seconds.
  static const double defaultMaxDelay = 60.0;

  /// Default exponential backoff multiplier.
  static const double defaultExpBase = 2.0;

  /// Default maximum random jitter in seconds.
  static const double defaultJitter = 1.0;

  /// Default HTTP status codes considered transient and retryable.
  static const List<int> defaultHttpStatusCodes = <int>[
    408,
    429,
    500,
    502,
    503,
    504,
    529,
  ];

  /// Maximum number of attempts, including the initial request.
  ///
  /// Setting `0` or `1` disables retries (executes once).
  final int? attempts;

  /// Initial delay before the first retry, in seconds.
  final double? initialDelay;

  /// Upper bound on exponential delay before jitter, in seconds.
  final double? maxDelay;

  /// Exponential multiplier applied per attempt (`initialDelay * expBase^n`).
  final double? expBase;

  /// Maximum uniform random jitter added to each retry delay, in seconds.
  final double? jitter;

  /// HTTP status codes eligible for retry.
  final List<int>? httpStatusCodes;

  /// Creates [HttpRetryOptions].
  const HttpRetryOptions({
    this.attempts,
    this.initialDelay,
    this.maxDelay,
    this.expBase,
    this.jitter,
    this.httpStatusCodes,
  });

  /// Effective attempt count (defaults to [defaultAttempts]; `<= 0` becomes `1`).
  int get effectiveAttempts {
    final raw = attempts;
    if (raw == null) return defaultAttempts;
    return raw <= 0 ? 1 : raw;
  }

  /// Effective initial delay in seconds (`0.0` is preserved).
  double get effectiveInitialDelay => initialDelay ?? defaultInitialDelay;

  /// Effective maximum delay in seconds (`0.0` is preserved).
  double get effectiveMaxDelay => maxDelay ?? defaultMaxDelay;

  /// Effective exponential base multiplier.
  double get effectiveExpBase => expBase ?? defaultExpBase;

  /// Effective jitter upper bound in seconds (`0.0` is preserved).
  double get effectiveJitter => jitter ?? defaultJitter;

  /// Effective set of retryable HTTP status codes.
  List<int> get effectiveHttpStatusCodes =>
      (httpStatusCodes != null && httpStatusCodes!.isNotEmpty)
      ? httpStatusCodes!
      : defaultHttpStatusCodes;

  /// Creates [HttpRetryOptions] from a JSON map (supports both `snake_case`
  /// and `camelCase` keys).
  factory HttpRetryOptions.fromJson(Map<String, dynamic> json) {
    final rawAttempts = json['attempts'];
    final rawInitial = json['initial_delay'] ?? json['initialDelay'];
    final rawMax = json['max_delay'] ?? json['maxDelay'];
    final rawBase = json['exp_base'] ?? json['expBase'];
    final rawJitter = json['jitter'];
    final rawCodes = json['http_status_codes'] ?? json['httpStatusCodes'];
    return HttpRetryOptions(
      attempts: rawAttempts is num ? rawAttempts.toInt() : null,
      initialDelay: rawInitial is num ? rawInitial.toDouble() : null,
      maxDelay: rawMax is num ? rawMax.toDouble() : null,
      expBase: rawBase is num ? rawBase.toDouble() : null,
      jitter: rawJitter is num ? rawJitter.toDouble() : null,
      httpStatusCodes: rawCodes is List
          ? rawCodes.whereType<num>().map((e) => e.toInt()).toList()
          : null,
    );
  }

  /// Serializes this [HttpRetryOptions] to a `snake_case` JSON map suitable
  /// for [HttpOptions.retryOptions].
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (attempts != null) 'attempts': attempts,
    if (initialDelay != null) 'initial_delay': initialDelay,
    if (maxDelay != null) 'max_delay': maxDelay,
    if (expBase != null) 'exp_base': expBase,
    if (jitter != null) 'jitter': jitter,
    if (httpStatusCodes != null) 'http_status_codes': httpStatusCodes,
  };
}

/// Bearer token credentials and optional Google Cloud quota project configuration
/// for API and Live WebSocket requests.
///
/// Mirrors `google.oauth2.credentials.Credentials` usage in the upstream
/// `google-genai` SDK:
/// - Per-request `Authorization: Bearer <token>` and `x-goog-user-project` headers
///   are resolved dynamically per call and never leak into the client's default
///   [HttpOptions.headers].
class GenAICredentials {
  /// Current bearer access token. Can be updated dynamically between requests.
  String? token;

  /// Optional synchronous or asynchronous callback returning the latest bearer token.
  final FutureOr<String?> Function()? tokenProvider;

  /// Optional Google Cloud quota project ID sent via the `x-goog-user-project` header.
  final String? quotaProjectId;

  /// Creates [GenAICredentials] with a static/mutable [token] or dynamic [tokenProvider],
  /// and an optional [quotaProjectId].
  GenAICredentials({
    this.token,
    this.tokenProvider,
    this.quotaProjectId,
  });

  /// Resolves the current bearer token from [tokenProvider] or [token].
  Future<String?> resolveToken() async {
    if (tokenProvider != null) {
      return await tokenProvider!();
    }
    return token;
  }

  @override
  String toString() {
    final redactedToken = token == null ? 'null' : '[REDACTED]';
    final hasProvider = tokenProvider != null;
    return 'GenAICredentials(token: $redactedToken, hasTokenProvider: $hasProvider, quotaProjectId: $quotaProjectId)';
  }
}

/// Session configuration for Live API connections.
///
/// Mirrors `LiveConnectConfig` in the upstream `@google/genai` (JS/TS) and
/// `google-genai` (Python) SDKs. Combines [GenerationConfig] fields with
/// session-level settings such as [httpOptions], [systemInstruction], [tools],
/// [realtimeInputConfig], [sessionResumption], [contextWindowCompression],
/// [inputAudioTranscription], [outputAudioTranscription], [proactivity],
/// [explicitVadSignal], [avatarConfig], [safetySettings], and [historyConfig].
class LiveConnectConfig extends GenerationConfig {
  /// Optional HTTP/WebSocket transport options (`baseUrl`, `apiVersion`, `headers`)
  /// that override client-level options for this session.
  final HttpOptions? httpOptions;

  /// Optional nested generation configuration.
  final GenerationConfig? generationConfig;

  /// System instruction guiding the model's persona and behavior.
  final Content? systemInstruction;

  /// Tools and function declarations available to the model.
  final List<Tool>? tools;

  /// Asynchronous [CallableTool] instances provided in `tools`.
  final List<CallableTool>? callableTools;

  /// Configuration for realtime audio/video input and voice activity detection.
  final RealtimeInputConfig? realtimeInputConfig;

  /// Configuration for session resumption across reconnects.
  final SessionResumptionConfig? sessionResumption;

  /// Configuration for sliding-window context compression in long sessions.
  final ContextWindowCompressionConfig? contextWindowCompression;

  /// Configuration for user input audio transcription.
  final AudioTranscriptionConfig? inputAudioTranscription;

  /// Configuration for model output audio transcription.
  final AudioTranscriptionConfig? outputAudioTranscription;

  /// Proactivity configuration controlling when the model speaks up.
  final ProactivityConfig? proactivity;

  /// Whether explicit voice activity detection signals are enabled.
  final bool? explicitVadSignal;

  /// Avatar configuration for visual avatar streaming.
  final AvatarConfig? avatarConfig;

  /// Safety settings applied to model generation.
  final List<SafetySetting>? safetySettings;

  /// Configuration for exchanging prior conversation history with the server.
  final HistoryConfig? historyConfig;

  /// Creates a [LiveConnectConfig] for a Gemini Live session.
  LiveConnectConfig({
    Object? httpOptions,
    this.generationConfig,
    super.temperature,
    super.topK,
    super.topP,
    super.maxOutputTokens,
    super.responseModalities,
    super.mediaResolution,
    super.seed,
    Object? speechConfig,
    super.thinkingConfig,
    super.enableAffectiveDialog,
    super.translationConfig,
    super.audioTranscriptionConfig,
    super.labels,
    super.streamFunctionCallArguments,
    super.cacheControl,
    Object? systemInstruction,
    List<Object>? tools,
    this.realtimeInputConfig,
    this.sessionResumption,
    this.contextWindowCompression,
    this.inputAudioTranscription,
    this.outputAudioTranscription,
    this.proactivity,
    this.explicitVadSignal,
    this.avatarConfig,
    this.safetySettings,
    this.historyConfig,
  }) : httpOptions = HttpOptions.parse(httpOptions),
       systemInstruction = parseSystemInstruction(systemInstruction),
       tools = extractTools(tools),
       callableTools = extractCallableTools(tools),
       super(speechConfig: parseSpeechConfig(speechConfig));

  /// Parses a [Content] system instruction from a [Content], [String], [Part],
  /// `List<Part>`, `List<String>`, or `Map<String, dynamic>`.
  static Content? parseSystemInstruction(Object? value) {
    if (value == null) return null;
    if (value is Content) return value;
    if (value is String) {
      return Content(parts: [Part(text: value)], role: 'user');
    }
    if (value is Part) {
      return Content(parts: [value], role: 'user');
    }
    if (value is List<Part>) {
      return Content(parts: value, role: 'user');
    }
    if (value is Map<String, dynamic>) {
      if (value.containsKey('parts') || value.containsKey('role')) {
        return Content.fromJson(value);
      }
      return Content(parts: [Part.fromJson(value)], role: 'user');
    }
    if (value is List) {
      final parts = value.map<Part>((item) {
        if (item is Part) return item;
        if (item is String) return Part(text: item);
        if (item is Map<String, dynamic>) return Part.fromJson(item);
        throw ArgumentError.value(
          item,
          'systemInstruction',
          'Each part in systemInstruction must be a Part, String, or Map<String, dynamic>.',
        );
      }).toList();
      return Content(parts: parts, role: 'user');
    }
    throw ArgumentError.value(
      value,
      'systemInstruction',
      'Must be a Content, String, Part, List<Part>, List<String>, or Map<String, dynamic>.',
    );
  }

  /// Parses a [SpeechConfig] from a [SpeechConfig], [GeminiLiveVoice], voice
  /// name [String], or `Map<String, dynamic>`.
  static SpeechConfig? parseSpeechConfig(Object? value) {
    if (value == null) return null;
    if (value is SpeechConfig) return value;
    if (value is GeminiLiveVoice) return SpeechConfig.fromLiveVoice(value);
    if (value is String) {
      return SpeechConfig(
        voiceConfig: VoiceConfig(
          prebuiltVoiceConfig: PrebuiltVoiceConfig(voiceName: value),
        ),
      );
    }
    if (value is Map<String, dynamic>) {
      return SpeechConfig.fromJson(value);
    }
    throw ArgumentError.value(
      value,
      'speechConfig',
      'Must be a SpeechConfig, GeminiLiveVoice, String (voiceName), or Map<String, dynamic>.',
    );
  }

  /// Extracts synchronous [Tool] definitions from a mixed list of [Tool],
  /// [CallableTool], and `Map<String, dynamic>` items.
  static List<Tool>? extractTools(List<Object>? rawTools) {
    if (rawTools == null) return null;
    final list = <Tool>[];
    for (final item in rawTools) {
      if (item is Tool) {
        list.add(item);
      } else if (item is Map<String, dynamic>) {
        list.add(Tool.fromJson(item));
      } else if (item is! CallableTool) {
        throw ArgumentError.value(
          item,
          'tools',
          'Each tool must be a Tool, CallableTool, or Map<String, dynamic>.',
        );
      }
    }
    return list;
  }

  /// Extracts asynchronous [CallableTool] instances from [rawTools].
  static List<CallableTool>? extractCallableTools(List<Object>? rawTools) {
    if (rawTools == null) return null;
    final list = rawTools.whereType<CallableTool>().toList();
    return list.isEmpty ? null : list;
  }

  /// Creates a [LiveConnectConfig] from a JSON payload.
  factory LiveConnectConfig.fromJson(Map<String, dynamic> json) {
    final base = _$GenerationConfigFromJson(json);
    final rawHttpOptions = json['httpOptions'] ?? json['http_options'];
    final rawGen = json['generationConfig'] ?? json['generation_config'];
    final rawSys = json['systemInstruction'] ?? json['system_instruction'];
    final rawTools = json['tools'] as List<dynamic>?;
    final rawRealtime =
        json['realtimeInputConfig'] ?? json['realtime_input_config'];
    final rawResumption =
        json['sessionResumption'] ?? json['session_resumption'];
    final rawCompression =
        json['contextWindowCompression'] ?? json['context_window_compression'];
    final rawInputTrans =
        json['inputAudioTranscription'] ?? json['input_audio_transcription'];
    final rawOutputTrans =
        json['outputAudioTranscription'] ?? json['output_audio_transcription'];
    final rawProactivity = json['proactivity'];
    final rawVad = json['explicitVadSignal'] ?? json['explicit_vad_signal'];
    final rawAvatar = json['avatarConfig'] ?? json['avatar_config'];
    final rawSafety =
        (json['safetySettings'] ?? json['safety_settings']) as List<dynamic>?;
    final rawHistory = json['historyConfig'] ?? json['history_config'];
    return LiveConnectConfig(
      httpOptions: rawHttpOptions == null
          ? null
          : HttpOptions.fromJson(rawHttpOptions as Map<String, dynamic>),
      generationConfig: rawGen == null
          ? null
          : GenerationConfig.fromJson(rawGen as Map<String, dynamic>),
      temperature: base.temperature,
      topK: base.topK,
      topP: base.topP,
      maxOutputTokens: base.maxOutputTokens,
      responseModalities: base.responseModalities,
      mediaResolution: base.mediaResolution,
      seed: base.seed,
      speechConfig: base.speechConfig,
      thinkingConfig: base.thinkingConfig,
      enableAffectiveDialog: base.enableAffectiveDialog,
      translationConfig: base.translationConfig,
      audioTranscriptionConfig: base.audioTranscriptionConfig,
      labels: base.labels,
      streamFunctionCallArguments: base.streamFunctionCallArguments,
      cacheControl: base.cacheControl,
      systemInstruction: rawSys,
      tools: rawTools?.cast<Object>(),
      realtimeInputConfig: rawRealtime == null
          ? null
          : RealtimeInputConfig.fromJson(rawRealtime as Map<String, dynamic>),
      sessionResumption: rawResumption == null
          ? null
          : SessionResumptionConfig.fromJson(
              rawResumption as Map<String, dynamic>,
            ),
      contextWindowCompression: rawCompression == null
          ? null
          : ContextWindowCompressionConfig.fromJson(
              rawCompression as Map<String, dynamic>,
            ),
      inputAudioTranscription: rawInputTrans == null
          ? null
          : AudioTranscriptionConfig.fromJson(
              rawInputTrans as Map<String, dynamic>,
            ),
      outputAudioTranscription: rawOutputTrans == null
          ? null
          : AudioTranscriptionConfig.fromJson(
              rawOutputTrans as Map<String, dynamic>,
            ),
      proactivity: rawProactivity == null
          ? null
          : ProactivityConfig.fromJson(rawProactivity as Map<String, dynamic>),
      explicitVadSignal: rawVad as bool?,
      avatarConfig: rawAvatar == null
          ? null
          : AvatarConfig.fromJson(rawAvatar as Map<String, dynamic>),
      safetySettings: rawSafety
          ?.map((e) => SafetySetting.fromJson(e as Map<String, dynamic>))
          .toList(),
      historyConfig: rawHistory == null
          ? null
          : HistoryConfig.fromJson(rawHistory as Map<String, dynamic>),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      if (generationConfig != null) ...generationConfig!.toJson(),
      ...super.toJson(),
    };
    if (systemInstruction != null) {
      json['systemInstruction'] = systemInstruction!.toJson();
    }
    if (tools != null) {
      json['tools'] = tools!.map((t) => t.toJson()).toList();
    }
    if (realtimeInputConfig != null) {
      json['realtimeInputConfig'] = realtimeInputConfig!.toJson();
    }
    if (sessionResumption != null) {
      json['sessionResumption'] = sessionResumption!.toJson();
    }
    if (contextWindowCompression != null) {
      json['contextWindowCompression'] = contextWindowCompression!.toJson();
    }
    if (inputAudioTranscription != null) {
      json['inputAudioTranscription'] = inputAudioTranscription!.toJson();
    }
    if (outputAudioTranscription != null) {
      json['outputAudioTranscription'] = outputAudioTranscription!.toJson();
    }
    if (proactivity != null) {
      json['proactivity'] = proactivity!.toJson();
    }
    if (explicitVadSignal != null) {
      json['explicitVadSignal'] = explicitVadSignal;
    }
    if (avatarConfig != null) {
      json['avatarConfig'] = avatarConfig!.toJson();
    }
    if (safetySettings != null) {
      json['safetySettings'] = safetySettings!.map((s) => s.toJson()).toList();
    }
    if (historyConfig != null) {
      json['historyConfig'] = historyConfig!.toJson();
    }
    return json;
  }
}


