// ignore_for_file: constant_identifier_names

part of '../models.dart';

// ============================================================================
// Enums
// ============================================================================

/// Harm categories reported by Gemini safety metadata.
@JsonEnum(alwaysCreate: true)
enum HarmCategory {
  @JsonValue('HARM_CATEGORY_UNSPECIFIED')
  HARM_CATEGORY_UNSPECIFIED,
  @JsonValue('HARM_CATEGORY_HATE_SPEECH')
  HARM_CATEGORY_HATE_SPEECH,
  @JsonValue('HARM_CATEGORY_DANGEROUS_CONTENT')
  HARM_CATEGORY_DANGEROUS_CONTENT,
  @JsonValue('HARM_CATEGORY_HARASSMENT')
  HARM_CATEGORY_HARASSMENT,
  @JsonValue('HARM_CATEGORY_SEXUALLY_EXPLICIT')
  HARM_CATEGORY_SEXUALLY_EXPLICIT,
  @JsonValue('HARM_CATEGORY_CIVIC_INTEGRITY')
  HARM_CATEGORY_CIVIC_INTEGRITY,
  @JsonValue('HARM_CATEGORY_IMAGE_HATE')
  HARM_CATEGORY_IMAGE_HATE,
  @JsonValue('HARM_CATEGORY_IMAGE_DANGEROUS_CONTENT')
  HARM_CATEGORY_IMAGE_DANGEROUS_CONTENT,
  @JsonValue('HARM_CATEGORY_IMAGE_HARASSMENT')
  HARM_CATEGORY_IMAGE_HARASSMENT,
  @JsonValue('HARM_CATEGORY_IMAGE_SEXUALLY_EXPLICIT')
  HARM_CATEGORY_IMAGE_SEXUALLY_EXPLICIT,
  @JsonValue('HARM_CATEGORY_JAILBREAK')
  HARM_CATEGORY_JAILBREAK,
}

/// Safety blocking methods.
@JsonEnum(alwaysCreate: true)
enum HarmBlockMethod {
  @JsonValue('HARM_BLOCK_METHOD_UNSPECIFIED')
  HARM_BLOCK_METHOD_UNSPECIFIED,
  @JsonValue('SEVERITY')
  SEVERITY,
  @JsonValue('PROBABILITY')
  PROBABILITY,
}

/// Safety thresholds used to block unsafe content.
@JsonEnum(alwaysCreate: true)
enum HarmBlockThreshold {
  @JsonValue('HARM_BLOCK_THRESHOLD_UNSPECIFIED')
  HARM_BLOCK_THRESHOLD_UNSPECIFIED,
  @JsonValue('BLOCK_LOW_AND_ABOVE')
  BLOCK_LOW_AND_ABOVE,
  @JsonValue('BLOCK_MEDIUM_AND_ABOVE')
  BLOCK_MEDIUM_AND_ABOVE,
  @JsonValue('BLOCK_ONLY_HIGH')
  BLOCK_ONLY_HIGH,
  @JsonValue('BLOCK_NONE')
  BLOCK_NONE,
  @JsonValue('OFF')
  OFF,
}

/// Server content modalities.
@JsonEnum(alwaysCreate: true)
enum Modality {
  /// Unspecified modality, processed as text by default.
  @JsonValue('MODALITY_UNSPECIFIED')
  MODALITY_UNSPECIFIED,

  /// Text modality.
  @JsonValue('TEXT')
  TEXT,

  /// Image modality.
  @JsonValue('IMAGE')
  IMAGE,

  /// Audio modality.
  @JsonValue('AUDIO')
  AUDIO,

  /// Video modality.
  @JsonValue('VIDEO')
  VIDEO,
}

/// The token resolution at which input media content is sampled.
///
/// Controls the trade-off between response quality and the number of tokens
/// used to represent the media without changing the image dimensions sent to
/// the model.
@JsonEnum(alwaysCreate: true)
enum MediaResolution {
  /// Media resolution has not been set.
  @JsonValue('MEDIA_RESOLUTION_UNSPECIFIED')
  MEDIA_RESOLUTION_UNSPECIFIED,

  /// Low media resolution.
  @JsonValue('MEDIA_RESOLUTION_LOW')
  MEDIA_RESOLUTION_LOW,

  /// Medium media resolution.
  @JsonValue('MEDIA_RESOLUTION_MEDIUM')
  MEDIA_RESOLUTION_MEDIUM,

  /// High media resolution.
  @JsonValue('MEDIA_RESOLUTION_HIGH')
  MEDIA_RESOLUTION_HIGH,
}

/// How detected user activity affects model generation.
@JsonEnum(alwaysCreate: true)
enum ActivityHandling {
  @JsonValue('ACTIVITY_HANDLING_UNSPECIFIED')
  ACTIVITY_HANDLING_UNSPECIFIED,
  @JsonValue('START_OF_ACTIVITY_INTERRUPTS')
  START_OF_ACTIVITY_INTERRUPTS,
  @JsonValue('NO_INTERRUPTION')
  NO_INTERRUPTION,
  @JsonValue('NO_INTERRUPTION')
  START_OF_ACTIVITY_DOES_NOT_INTERRUPT,
}

/// How much of the user turn is forwarded to the model.
@JsonEnum(alwaysCreate: true)
enum TurnCoverage {
  @JsonValue('TURN_COVERAGE_UNSPECIFIED')
  TURN_COVERAGE_UNSPECIFIED,
  @JsonValue('TURN_INCLUDES_ONLY_ACTIVITY')
  TURN_INCLUDES_ONLY_ACTIVITY,
  @JsonValue('TURN_INCLUDES_ALL_INPUT')
  TURN_INCLUDES_ALL_INPUT,
  @JsonValue('TURN_INCLUDES_AUDIO_ACTIVITY_AND_ALL_VIDEO')
  TURN_INCLUDES_AUDIO_ACTIVITY_AND_ALL_VIDEO,
}

/// Sensitivity levels for detecting the start of speech.
@JsonEnum(alwaysCreate: true)
enum StartSensitivity {
  @JsonValue('START_SENSITIVITY_UNSPECIFIED')
  START_SENSITIVITY_UNSPECIFIED,
  @JsonValue('START_SENSITIVITY_LOW')
  START_SENSITIVITY_LOW,
  @JsonValue('START_SENSITIVITY_HIGH')
  START_SENSITIVITY_HIGH,
}

/// Sensitivity levels for detecting the end of speech.
@JsonEnum(alwaysCreate: true)
enum EndSensitivity {
  @JsonValue('END_SENSITIVITY_UNSPECIFIED')
  END_SENSITIVITY_UNSPECIFIED,
  @JsonValue('END_SENSITIVITY_LOW')
  END_SENSITIVITY_LOW,
  @JsonValue('END_SENSITIVITY_HIGH')
  END_SENSITIVITY_HIGH,
}

/// Scheduling strategies for tool responses.
@JsonEnum(alwaysCreate: true)
enum FunctionResponseScheduling {
  @JsonValue('SCHEDULING_UNSPECIFIED')
  SCHEDULING_UNSPECIFIED,
  @JsonValue('SILENT')
  SILENT,
  @JsonValue('WHEN_IDLE')
  WHEN_IDLE,
  @JsonValue('INTERRUPT')
  INTERRUPT,
}

/// Execution modes for server-side behaviors such as function calling.
@JsonEnum(alwaysCreate: true)
enum Behavior {
  @JsonValue('UNSPECIFIED')
  UNSPECIFIED,
  @JsonValue('BLOCKING')
  BLOCKING,
  @JsonValue('NON_BLOCKING')
  NON_BLOCKING,
}

/// Specifies whether the model gives an interim response before calling a
/// function.
///
/// This is a hint to the model, so the behavior is best effort. This enum is
/// currently only supported by the `BidiGenerateContent` (Gemini Live) method.
@JsonEnum(alwaysCreate: true)
enum InterimResponse {
  /// Defaults to [AUTO].
  @JsonValue('INTERIM_RESPONSE_UNSPECIFIED')
  INTERIM_RESPONSE_UNSPECIFIED,

  /// Uses the model's default behavior.
  @JsonValue('AUTO')
  AUTO,

  /// The model gives an interim response before calling the function.
  @JsonValue('ENABLED')
  ENABLED,

  /// The model calls the function without an interim response.
  @JsonValue('DISABLED')
  DISABLED,
}

/// Reasons a model turn completed without a final response.
@JsonEnum(alwaysCreate: true)
enum TurnCompleteReason {
  @JsonValue('TURN_COMPLETE_REASON_UNSPECIFIED')
  TURN_COMPLETE_REASON_UNSPECIFIED,
  @JsonValue('MALFORMED_FUNCTION_CALL')
  MALFORMED_FUNCTION_CALL,
  @JsonValue('RESPONSE_REJECTED')
  RESPONSE_REJECTED,
  @JsonValue('NEED_MORE_INPUT')
  NEED_MORE_INPUT,
  @JsonValue('PROHIBITED_INPUT_CONTENT')
  PROHIBITED_INPUT_CONTENT,
  @JsonValue('IMAGE_PROHIBITED_INPUT_CONTENT')
  IMAGE_PROHIBITED_INPUT_CONTENT,
  @JsonValue('INPUT_TEXT_CONTAIN_PROMINENT_PERSON_PROHIBITED')
  INPUT_TEXT_CONTAIN_PROMINENT_PERSON_PROHIBITED,
  @JsonValue('INPUT_IMAGE_CELEBRITY')
  INPUT_IMAGE_CELEBRITY,
  @JsonValue('INPUT_IMAGE_PHOTO_REALISTIC_CHILD_PROHIBITED')
  INPUT_IMAGE_PHOTO_REALISTIC_CHILD_PROHIBITED,
  @JsonValue('INPUT_TEXT_NCII_PROHIBITED')
  INPUT_TEXT_NCII_PROHIBITED,
  @JsonValue('INPUT_OTHER')
  INPUT_OTHER,
  @JsonValue('INPUT_IP_PROHIBITED')
  INPUT_IP_PROHIBITED,
  @JsonValue('BLOCKLIST')
  BLOCKLIST,
  @JsonValue('UNSAFE_PROMPT_FOR_IMAGE_GENERATION')
  UNSAFE_PROMPT_FOR_IMAGE_GENERATION,
  @JsonValue('GENERATED_IMAGE_SAFETY')
  GENERATED_IMAGE_SAFETY,
  @JsonValue('GENERATED_CONTENT_SAFETY')
  GENERATED_CONTENT_SAFETY,
  @JsonValue('GENERATED_AUDIO_SAFETY')
  GENERATED_AUDIO_SAFETY,
  @JsonValue('GENERATED_VIDEO_SAFETY')
  GENERATED_VIDEO_SAFETY,
  @JsonValue('GENERATED_CONTENT_PROHIBITED')
  GENERATED_CONTENT_PROHIBITED,
  @JsonValue('GENERATED_CONTENT_BLOCKLIST')
  GENERATED_CONTENT_BLOCKLIST,
  @JsonValue('GENERATED_IMAGE_PROHIBITED')
  GENERATED_IMAGE_PROHIBITED,
  @JsonValue('GENERATED_IMAGE_CELEBRITY')
  GENERATED_IMAGE_CELEBRITY,
  @JsonValue('GENERATED_IMAGE_PROMINENT_PEOPLE_DETECTED_BY_REWRITER')
  GENERATED_IMAGE_PROMINENT_PEOPLE_DETECTED_BY_REWRITER,
  @JsonValue('GENERATED_IMAGE_IDENTIFIABLE_PEOPLE')
  GENERATED_IMAGE_IDENTIFIABLE_PEOPLE,
  @JsonValue('GENERATED_IMAGE_MINORS')
  GENERATED_IMAGE_MINORS,
  @JsonValue('OUTPUT_IMAGE_IP_PROHIBITED')
  OUTPUT_IMAGE_IP_PROHIBITED,
  @JsonValue('GENERATED_OTHER')
  GENERATED_OTHER,
  @JsonValue('MAX_REGENERATION_REACHED')
  MAX_REGENERATION_REACHED,
  @JsonValue('TOO_MANY_TOOL_CALLS')
  TOO_MANY_TOOL_CALLS,
}

/// The reason why the model stopped generating tokens.
///
/// If omitted, the model has not stopped generating.
@JsonEnum(alwaysCreate: true)
enum FinishReason {
  /// The finish reason is unspecified.
  @JsonValue('FINISH_REASON_UNSPECIFIED')
  FINISH_REASON_UNSPECIFIED,

  /// The model reached a natural stopping point or a configured stop sequence.
  @JsonValue('STOP')
  STOP,

  /// The model generated the maximum number of tokens allowed by `max_output_tokens`.
  @JsonValue('MAX_TOKENS')
  MAX_TOKENS,

  /// The model stopped generating because the content potentially violates safety policies.
  @JsonValue('SAFETY')
  SAFETY,

  /// The model stopped generating because the content may be a recitation from a source.
  @JsonValue('RECITATION')
  RECITATION,

  /// The response candidate content was flagged for using an unsupported language.
  @JsonValue('LANGUAGE')
  LANGUAGE,

  /// The model stopped generating for a reason not otherwise specified.
  @JsonValue('OTHER')
  OTHER,

  /// The model stopped generating because the content contains a term from a configured blocklist.
  @JsonValue('BLOCKLIST')
  BLOCKLIST,

  /// The model stopped generating because the content may be prohibited.
  @JsonValue('PROHIBITED_CONTENT')
  PROHIBITED_CONTENT,

  /// The model stopped generating because the content may contain sensitive personally identifiable information (SPII).
  @JsonValue('SPII')
  SPII,

  /// The model generated a function call that is syntactically invalid and cannot be parsed.
  @JsonValue('MALFORMED_FUNCTION_CALL')
  MALFORMED_FUNCTION_CALL,

  /// The generated image potentially violates safety policies.
  @JsonValue('IMAGE_SAFETY')
  IMAGE_SAFETY,

  /// The model generated a function call that is semantically invalid.
  @JsonValue('UNEXPECTED_TOOL_CALL')
  UNEXPECTED_TOOL_CALL,

  /// The model made too many tool calls in a single request, stopping the server-side tool loop.
  @JsonValue('TOO_MANY_TOOL_CALLS')
  TOO_MANY_TOOL_CALLS,

  /// The request has at least one thought signature missing.
  @JsonValue('MISSING_THOUGHT_SIGNATURE')
  MISSING_THOUGHT_SIGNATURE,

  /// The generated image may contain prohibited content.
  @JsonValue('IMAGE_PROHIBITED_CONTENT')
  IMAGE_PROHIBITED_CONTENT,

  /// The model was expected to generate an image, but did not.
  @JsonValue('NO_IMAGE')
  NO_IMAGE,

  /// The generated image may be a recitation from a source.
  @JsonValue('IMAGE_RECITATION')
  IMAGE_RECITATION,

  /// Image generation stopped for a reason not otherwise specified.
  @JsonValue('IMAGE_OTHER')
  IMAGE_OTHER,

  /// Token generation stopped because the response reached the per-request token limit, but generation is not yet complete.
  ///
  /// The model response can be continued via a subsequent request using the returned `continuation_token`.
  @JsonValue('CONTINUATION')
  CONTINUATION,

  /// Token generation finished due to a malformed response.
  @JsonValue('MALFORMED_RESPONSE')
  MALFORMED_RESPONSE,

  /// The request was filtered by an escalation rule.
  @JsonValue('ESCALATION')
  ESCALATION,

  /// Token generation stopped because the user account is limited or disabled due to Prohibited Use Policy (PUP) violations.
  @JsonValue('PUP_LIMITED_DISABLED')
  PUP_LIMITED_DISABLED,

  /// The model response was blocked by Model Armor.
  @JsonValue('MODEL_ARMOR')
  MODEL_ARMOR,
}

/// Indicates the maximum thinking depth during reinforcement tuning.
///
/// Starting from Gemini 3.5 models, use `thinking_level` rather than the legacy
/// `thinking_budget` parameter to control maximum thinking depth.
@JsonEnum(alwaysCreate: true)
enum ReinforcementTuningThinkingLevel {
  /// Unspecified thinking level.
  @JsonValue('REINFORCEMENT_TUNING_THINKING_LEVEL_UNSPECIFIED')
  REINFORCEMENT_TUNING_THINKING_LEVEL_UNSPECIFIED,

  /// Little to no thinking.
  @JsonValue('MINIMAL')
  MINIMAL,

  /// Low thinking level.
  @JsonValue('LOW')
  LOW,

  /// Medium thinking level.
  @JsonValue('MEDIUM')
  MEDIUM,

  /// High thinking level.
  @JsonValue('HIGH')
  HIGH,
}

/// Standard document, Office, and OpenDocument MIME types supported in interactions.
class DocumentMimeTypes {
  DocumentMimeTypes._(); // coverage:ignore-line

  /// Portable Document Format (`application/pdf`).
  static const String pdf = 'application/pdf';

  /// Comma-Separated Values (`text/csv`).
  static const String csv = 'text/csv';

  /// Microsoft PowerPoint OpenXML presentation (`.pptx`).
  static const String pptx =
      'application/vnd.openxmlformats-officedocument.presentationml.presentation';

  /// Legacy Microsoft PowerPoint presentation (`.ppt`).
  static const String ppt = 'application/vnd.ms-powerpoint';

  /// OpenDocument presentation (`.odp`).
  static const String odp = 'application/vnd.oasis.opendocument.presentation';

  /// Microsoft Word OpenXML document (`.docx`).
  static const String docx =
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

  /// Legacy Microsoft Word document (`.doc`).
  static const String doc = 'application/msword';

  /// Microsoft Word OpenXML template (`.dotx`).
  static const String dotx =
      'application/vnd.openxmlformats-officedocument.wordprocessingml.template';

  /// OpenDocument text document (`.odt`).
  static const String odt = 'application/vnd.oasis.opendocument.text';

  /// Microsoft Excel OpenXML spreadsheet (`.xlsx`).
  static const String xlsx =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  /// Legacy Microsoft Excel spreadsheet (`.xls`).
  static const String xls = 'application/vnd.ms-excel';

  /// OpenDocument spreadsheet (`.ods`).
  static const String ods = 'application/vnd.oasis.opendocument.spreadsheet';

  /// All supported standard document, Office, and OpenDocument MIME types.
  static const List<String> all = <String>[
    pdf,
    csv,
    pptx,
    ppt,
    odp,
    docx,
    doc,
    dotx,
    odt,
    xlsx,
    xls,
    ods,
  ];

  /// Whether [mimeType] is one of the standard document MIME types in [all].
  static bool isSupported(String mimeType) => all.contains(mimeType);
}

/// The different activity states of the live session.
@JsonEnum(alwaysCreate: true)
enum InteractionStatus {
  @JsonValue('INTERACTION_STATUS_UNSPECIFIED')
  INTERACTION_STATUS_UNSPECIFIED,
  @JsonValue('IN_PROGRESS')
  IN_PROGRESS,
  /// Deprecated: Use [IDLE] instead.
  @Deprecated('Use IDLE instead.')
  @JsonValue('REQUIRES_ACTION')
  REQUIRES_ACTION,
  @JsonValue('REQUIRES_CONTINUATION')
  REQUIRES_CONTINUATION,
  @JsonValue('IDLE')
  IDLE,
}

/// Voice activity detection signals emitted by the server.
@JsonEnum(alwaysCreate: true)
enum VadSignalType {
  @JsonValue('VAD_SIGNAL_TYPE_UNSPECIFIED')
  VAD_SIGNAL_TYPE_UNSPECIFIED,
  @JsonValue('VAD_SIGNAL_TYPE_SOS')
  VAD_SIGNAL_TYPE_SOS,
  @JsonValue('VAD_SIGNAL_TYPE_EOS')
  VAD_SIGNAL_TYPE_EOS,
}

/// Voice activity events detected for an audio stream.
@JsonEnum(alwaysCreate: true)
enum VoiceActivityType {
  @JsonValue('TYPE_UNSPECIFIED')
  TYPE_UNSPECIFIED,
  @JsonValue('ACTIVITY_START')
  ACTIVITY_START,
  @JsonValue('ACTIVITY_END')
  ACTIVITY_END,
}

/// Traffic classes used for usage accounting.
@JsonEnum(alwaysCreate: true)
enum TrafficType {
  @JsonValue('TRAFFIC_TYPE_UNSPECIFIED')
  TRAFFIC_TYPE_UNSPECIFIED,
  @JsonValue('ON_DEMAND')
  ON_DEMAND,
  @JsonValue('ON_DEMAND_PRIORITY')
  ON_DEMAND_PRIORITY,
  @JsonValue('ON_DEMAND_FLEX')
  ON_DEMAND_FLEX,
  @JsonValue('ON_DEMAND_OFFPEAK')
  ON_DEMAND_OFFPEAK,
  @JsonValue('PROVISIONED_THROUGHPUT')
  PROVISIONED_THROUGHPUT,
}

/// Media kinds used in token accounting details.
@JsonEnum(alwaysCreate: true)
enum MediaModality {
  @JsonValue('MODALITY_UNSPECIFIED')
  MODALITY_UNSPECIFIED,
  @JsonValue('TEXT')
  TEXT,
  @JsonValue('IMAGE')
  IMAGE,
  @JsonValue('VIDEO')
  VIDEO,
  @JsonValue('AUDIO')
  AUDIO,
  @JsonValue('DOCUMENT')
  DOCUMENT,
}

/// Media tokenization quality used for a specific part.
@JsonEnum(alwaysCreate: true)
enum PartMediaResolutionLevel {
  @JsonValue('MEDIA_RESOLUTION_UNSPECIFIED')
  MEDIA_RESOLUTION_UNSPECIFIED,
  @JsonValue('MEDIA_RESOLUTION_LOW')
  MEDIA_RESOLUTION_LOW,
  @JsonValue('MEDIA_RESOLUTION_MEDIUM')
  MEDIA_RESOLUTION_MEDIUM,
  @JsonValue('MEDIA_RESOLUTION_HIGH')
  MEDIA_RESOLUTION_HIGH,
  @JsonValue('MEDIA_RESOLUTION_ULTRA_HIGH')
  MEDIA_RESOLUTION_ULTRA_HIGH,
}

/// Tool categories reported in server-side tool call parts.
@JsonEnum(alwaysCreate: true)
enum ToolType {
  @JsonValue('TOOL_TYPE_UNSPECIFIED')
  TOOL_TYPE_UNSPECIFIED,
  @JsonValue('GOOGLE_SEARCH_WEB')
  GOOGLE_SEARCH_WEB,
  @JsonValue('GOOGLE_SEARCH_IMAGE')
  GOOGLE_SEARCH_IMAGE,
  @JsonValue('URL_CONTEXT')
  URL_CONTEXT,
  @JsonValue('GOOGLE_MAPS')
  GOOGLE_MAPS,
  @JsonValue('FILE_SEARCH')
  FILE_SEARCH,
  @JsonValue('MEDIA_PROCESSING')
  MEDIA_PROCESSING,
}

/// Environments supported by the computer-use tool.
@JsonEnum(alwaysCreate: true)
enum Environment {
  @JsonValue('ENVIRONMENT_UNSPECIFIED')
  ENVIRONMENT_UNSPECIFIED,
  @JsonValue('ENVIRONMENT_BROWSER')
  ENVIRONMENT_BROWSER,
  @JsonValue('ENVIRONMENT_MOBILE')
  ENVIRONMENT_MOBILE,
  @JsonValue('ENVIRONMENT_DESKTOP')
  ENVIRONMENT_DESKTOP,
}

/// Thinking effort levels for models that support thought generation.
@JsonEnum(alwaysCreate: true)
enum ThinkingLevel {
  /// Unspecified thinking level.
  @JsonValue('THINKING_LEVEL_UNSPECIFIED')
  THINKING_LEVEL_UNSPECIFIED,

  /// Minimal thinking effort.
  @JsonValue('MINIMAL')
  MINIMAL,

  /// Low thinking effort.
  @JsonValue('LOW')
  LOW,

  /// Medium thinking effort.
  @JsonValue('MEDIUM')
  MEDIUM,

  /// High thinking effort.
  @JsonValue('HIGH')
  HIGH,

  /// Extra-high (`XHIGH`) thinking effort.
  @JsonValue('XHIGH')
  XHIGH,
}

/// Compute lifecycle modes for execution environments.
///
/// Wire values are lowercase (`'on_demand'` and `'self_hosted'`).
@JsonEnum(alwaysCreate: true)
enum EnvironmentMode {
  /// Google-managed on-demand sandbox environment (`'on_demand'`).
  @JsonValue('on_demand')
  ON_DEMAND('on_demand'),

  /// Customer-managed self-hosted BYOS environment (`'self_hosted'`).
  @JsonValue('self_hosted')
  SELF_HOSTED('self_hosted');

  const EnvironmentMode(this.value);

  /// Wire string representation of this [EnvironmentMode].
  final String value;

  /// Parses an [EnvironmentMode] from a wire string (case-insensitive).
  static EnvironmentMode fromJson(String raw) => switch (raw.toLowerCase()) {
    'on_demand' => EnvironmentMode.ON_DEMAND,
    'self_hosted' => EnvironmentMode.SELF_HOSTED,
    _ => throw ArgumentError.value(
      raw,
      'raw',
      'Unknown EnvironmentMode value.',
    ),
  };

  /// Returns the lowercase wire string representation.
  String toJson() => value;
}

/// Safety policies that can be disabled for the computer-use tool.
@JsonEnum(alwaysCreate: true)
enum SafetyPolicy {
  @JsonValue('SAFETY_POLICY_UNSPECIFIED')
  SAFETY_POLICY_UNSPECIFIED,
  @JsonValue('FINANCIAL_TRANSACTIONS')
  FINANCIAL_TRANSACTIONS,
  @JsonValue('SENSITIVE_DATA_MODIFICATION')
  SENSITIVE_DATA_MODIFICATION,
  @JsonValue('COMMUNICATION_TOOL')
  COMMUNICATION_TOOL,
  @JsonValue('ACCOUNT_CREATION')
  ACCOUNT_CREATION,
  @JsonValue('DATA_MODIFICATION')
  DATA_MODIFICATION,
  @JsonValue('USER_CONSENT_MANAGEMENT')
  USER_CONSENT_MANAGEMENT,
  @JsonValue('LEGAL_TERMS_AND_AGREEMENTS')
  LEGAL_TERMS_AND_AGREEMENTS,
}

/// Pricing and performance service tier reported in usage metadata.
///
/// Note: wire values are lowercase.
@JsonEnum(alwaysCreate: true)
enum ServiceTier {
  @JsonValue('unspecified')
  UNSPECIFIED,
  @JsonValue('flex')
  FLEX,
  @JsonValue('standard')
  STANDARD,
  @JsonValue('priority')
  PRIORITY,
  @JsonValue('deferred')
  DEFERRED,
}

/// The strategy used by the model to process a part's media.
///
/// Only meaningful for video parts ([Part.inlineData] or [Part.fileData] with a
/// video MIME type). Non-video parts ignore this setting.
@JsonEnum(alwaysCreate: true)
enum MediaProcessing {
  /// Default value. The model uses its specific default processing strategy.
  @JsonValue('MEDIA_PROCESSING_UNSPECIFIED')
  MEDIA_PROCESSING_UNSPECIFIED,

  /// Fixed-rate frame extraction. The model extracts frames at a fixed rate and
  /// places all of them into the context.
  @JsonValue('STATIC')
  STATIC,

  /// Model-driven dynamic navigation. The model dynamically navigates the media.
  /// This is recommended for most use cases.
  @JsonValue('AGENTIC')
  AGENTIC,

  /// The server picks [STATIC] or [AGENTIC] for each video based on its
  /// duration. Short videos are processed statically and long videos
  /// agentically.
  @JsonValue('AUTO')
  AUTO,
}

/// Content layers to extract from a document in [DocumentMetadata].
@JsonEnum(alwaysCreate: true)
enum DocumentMetadataContentLayer {
  /// Default value.
  @JsonValue('CONTENT_LAYER_UNSPECIFIED')
  CONTENT_LAYER_UNSPECIFIED,

  /// Rendered page images.
  @JsonValue('PAGE_IMAGE')
  PAGE_IMAGE,

  /// Extracted page text.
  @JsonValue('PAGE_TEXT')
  PAGE_TEXT,
}

/// Content layers to extract from a spreadsheet in [SpreadsheetMetadata].
@JsonEnum(alwaysCreate: true)
enum SpreadsheetMetadataContentLayer {
  /// Default value.
  @JsonValue('CONTENT_LAYER_UNSPECIFIED')
  CONTENT_LAYER_UNSPECIFIED,

  /// Cell values, merges, and formats.
  @JsonValue('DATA')
  DATA,

  /// Formula expressions and their computed results.
  @JsonValue('FORMULAS')
  FORMULAS,

  /// A rendered image of the sheet.
  @JsonValue('VISUAL')
  VISUAL,
}

/// Content layers to extract from a video in [VideoMetadata].
@JsonEnum(alwaysCreate: true)
enum VideoMetadataContentLayer {
  /// Default value.
  @JsonValue('CONTENT_LAYER_UNSPECIFIED')
  CONTENT_LAYER_UNSPECIFIED,

  /// Extract video frames.
  @JsonValue('FRAMES')
  FRAMES,

  /// Extract audio track.
  @JsonValue('AUDIO')
  AUDIO,

  /// Extract audio transcript.
  @JsonValue('TRANSCRIPT')
  TRANSCRIPT,
}

/// Text normalization mode for speech synthesis in [SpeechConfig].
@JsonEnum(alwaysCreate: true)
enum TextNormalization {
  /// Unspecified text normalization mode. Defaults to [AUTO].
  @JsonValue('TEXT_NORMALIZATION_UNSPECIFIED')
  TEXT_NORMALIZATION_UNSPECIFIED,

  /// Automatically determines whether to apply text normalization based on the
  /// model and speech mode.
  @JsonValue('AUTO')
  AUTO,

  /// Enables text normalization for numbers, currencies, dates, and units.
  @JsonValue('ENABLED')
  ENABLED,

  /// Disables text normalization for pre-normalized or phonetic inputs.
  @JsonValue('DISABLED')
  DISABLED,
}

/// Musical scale of generated music.
@JsonEnum(alwaysCreate: true)
enum Scale {
  @JsonValue('SCALE_UNSPECIFIED')
  SCALE_UNSPECIFIED,
  @JsonValue('C_MAJOR_A_MINOR')
  C_MAJOR_A_MINOR,
  @JsonValue('D_FLAT_MAJOR_B_FLAT_MINOR')
  D_FLAT_MAJOR_B_FLAT_MINOR,
  @JsonValue('D_MAJOR_B_MINOR')
  D_MAJOR_B_MINOR,
  @JsonValue('E_FLAT_MAJOR_C_MINOR')
  E_FLAT_MAJOR_C_MINOR,
  @JsonValue('E_MAJOR_D_FLAT_MINOR')
  E_MAJOR_D_FLAT_MINOR,
  @JsonValue('F_MAJOR_D_MINOR')
  F_MAJOR_D_MINOR,
  @JsonValue('G_FLAT_MAJOR_E_FLAT_MINOR')
  G_FLAT_MAJOR_E_FLAT_MINOR,
  @JsonValue('G_MAJOR_E_MINOR')
  G_MAJOR_E_MINOR,
  @JsonValue('A_FLAT_MAJOR_F_MINOR')
  A_FLAT_MAJOR_F_MINOR,
  @JsonValue('A_MAJOR_G_FLAT_MINOR')
  A_MAJOR_G_FLAT_MINOR,
  @JsonValue('B_FLAT_MAJOR_G_MINOR')
  B_FLAT_MAJOR_G_MINOR,
  @JsonValue('B_MAJOR_A_FLAT_MINOR')
  B_MAJOR_A_FLAT_MINOR,
}

/// The mode of music generation.
@JsonEnum(alwaysCreate: true)
enum MusicGenerationMode {
  @JsonValue('MUSIC_GENERATION_MODE_UNSPECIFIED')
  MUSIC_GENERATION_MODE_UNSPECIFIED,
  @JsonValue('QUALITY')
  QUALITY,
  @JsonValue('DIVERSITY')
  DIVERSITY,
  @JsonValue('VOCALIZATION')
  VOCALIZATION,
}

/// Playback control signal for music generation.
@JsonEnum(alwaysCreate: true)
enum LiveMusicPlaybackControl {
  @JsonValue('PLAYBACK_CONTROL_UNSPECIFIED')
  PLAYBACK_CONTROL_UNSPECIFIED,
  @JsonValue('PLAY')
  PLAY,
  @JsonValue('PAUSE')
  PAUSE,
  @JsonValue('STOP')
  STOP,
  @JsonValue('RESET_CONTEXT')
  RESET_CONTEXT,
}

/// How the model uses an input image in [ImageMetadata].
@JsonEnum(alwaysCreate: true)
enum ImageReferenceType {
  /// Default value. No masked-editing role is assigned to the image.
  @JsonValue('REFERENCE_TYPE_UNSPECIFIED')
  REFERENCE_TYPE_UNSPECIFIED,

  /// The image to edit; the mask is applied to it. At most one per turn.
  @JsonValue('BASE_IMAGE')
  BASE_IMAGE,

  /// A mask over the base image. White pixels mark the area to edit.
  @JsonValue('MASK')
  MASK,
}

/// Background transparency mode for generated images.
@JsonEnum(alwaysCreate: true)
enum ImageBackground {
  /// Default value. Treated as [AUTO].
  @JsonValue('BACKGROUND_UNSPECIFIED')
  BACKGROUND_UNSPECIFIED,

  /// The model automatically decides whether the background is transparent or opaque.
  @JsonValue('AUTO')
  AUTO,

  /// Generates an image with a transparent background.
  @JsonValue('TRANSPARENT')
  TRANSPARENT,

  /// Generates an image with an opaque background.
  @JsonValue('OPAQUE')
  OPAQUE,
}

/// Optional image task specifying how the model processes input images.
@JsonEnum(alwaysCreate: true)
enum ImageTask {
  /// The model decides what to do from the prompt and input images.
  @JsonValue('TASK_UNSPECIFIED')
  TASK_UNSPECIFIED,

  /// Upscales the input images to `image_size` without changing their content.
  @JsonValue('UPSCALE')
  UPSCALE,

  /// Generates an image as separate SVG layers.
  @JsonValue('SVG_LAYERING')
  SVG_LAYERING,
}

/// Request-level prefix caching mode for [RequestCacheControl].
@JsonEnum(alwaysCreate: true)
enum RequestCacheControlMode {
  /// Unspecified caching mode. Set `mode` explicitly when `cache_control` is provided.
  @JsonValue('MODE_UNSPECIFIED')
  MODE_UNSPECIFIED,

  /// Disables all cache writes for this request while still allowing cached-read lookups.
  @JsonValue('OFF')
  OFF,
}

