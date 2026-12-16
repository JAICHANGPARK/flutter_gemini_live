// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpeechMetadata _$SpeechMetadataFromJson(Map<String, dynamic> json) =>
    SpeechMetadata(
      speaker: json['speaker'] as String?,
      style: json['style'] as String?,
    );

Map<String, dynamic> _$SpeechMetadataToJson(SpeechMetadata instance) =>
    <String, dynamic>{'speaker': ?instance.speaker, 'style': ?instance.style};

SpeechAnnotation _$SpeechAnnotationFromJson(Map<String, dynamic> json) =>
    SpeechAnnotation(
      startIndex: (json['start_index'] as num?)?.toInt(),
      endIndex: (json['end_index'] as num?)?.toInt(),
      speaker: json['speaker'] as String?,
      style: json['style'] as String?,
      type: json['type'] as String? ?? 'speech_metadata',
    );

Map<String, dynamic> _$SpeechAnnotationToJson(SpeechAnnotation instance) =>
    <String, dynamic>{
      'start_index': ?instance.startIndex,
      'end_index': ?instance.endIndex,
      'speaker': ?instance.speaker,
      'style': ?instance.style,
      'type': instance.type,
    };

Part _$PartFromJson(Map<String, dynamic> json) => Part(
  mediaResolution: json['mediaResolution'] == null
      ? null
      : PartMediaResolution.fromJson(
          json['mediaResolution'] as Map<String, dynamic>,
        ),
  text: json['text'] as String?,
  thought: json['thought'] as bool?,
  thoughtSignature: json['thoughtSignature'] as String?,
  inlineData: json['inlineData'] == null
      ? null
      : Blob.fromJson(json['inlineData'] as Map<String, dynamic>),
  fileData: json['fileData'] == null
      ? null
      : FileData.fromJson(json['fileData'] as Map<String, dynamic>),
  videoMetadata: json['videoMetadata'] == null
      ? null
      : VideoMetadata.fromJson(json['videoMetadata'] as Map<String, dynamic>),
  functionCall: json['functionCall'] == null
      ? null
      : FunctionCall.fromJson(json['functionCall'] as Map<String, dynamic>),
  functionResponse: json['functionResponse'] == null
      ? null
      : FunctionResponse.fromJson(
          json['functionResponse'] as Map<String, dynamic>,
        ),
  toolCall: json['toolCall'] == null
      ? null
      : ToolCall.fromJson(json['toolCall'] as Map<String, dynamic>),
  toolResponse: json['toolResponse'] == null
      ? null
      : ToolResponse.fromJson(json['toolResponse'] as Map<String, dynamic>),
  partMetadata: json['partMetadata'] as Map<String, dynamic>?,
  executableCode: json['executableCode'] == null
      ? null
      : ExecutableCode.fromJson(json['executableCode'] as Map<String, dynamic>),
  codeExecutionResult: json['codeExecutionResult'] == null
      ? null
      : CodeExecutionResult.fromJson(
          json['codeExecutionResult'] as Map<String, dynamic>,
        ),
  audioTranscription: json['audio_transcription'] == null
      ? null
      : AudioTranscriptionConfig.fromJson(
          json['audio_transcription'] as Map<String, dynamic>,
        ),
  mediaProcessing: $enumDecodeNullable(
    _$MediaProcessingEnumMap,
    json['mediaProcessing'],
  ),
  speechMetadata: json['speech_metadata'] == null
      ? null
      : SpeechMetadata.fromJson(
          json['speech_metadata'] as Map<String, dynamic>,
        ),
  documentMetadata: json['documentMetadata'] == null
      ? null
      : DocumentMetadata.fromJson(
          json['documentMetadata'] as Map<String, dynamic>,
        ),
  spreadsheetMetadata: json['spreadsheetMetadata'] == null
      ? null
      : SpreadsheetMetadata.fromJson(
          json['spreadsheetMetadata'] as Map<String, dynamic>,
        ),
  audioMetadata: json['audioMetadata'] == null
      ? null
      : AudioMetadata.fromJson(json['audioMetadata'] as Map<String, dynamic>),
  imageMetadata: json['imageMetadata'] == null
      ? null
      : ImageMetadata.fromJson(json['imageMetadata'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PartToJson(Part instance) => <String, dynamic>{
  'mediaResolution': ?instance.mediaResolution,
  'text': ?instance.text,
  'thought': ?instance.thought,
  'thoughtSignature': ?instance.thoughtSignature,
  'inlineData': ?instance.inlineData,
  'fileData': ?instance.fileData,
  'videoMetadata': ?instance.videoMetadata,
  'functionCall': ?instance.functionCall,
  'functionResponse': ?instance.functionResponse,
  'toolCall': ?instance.toolCall,
  'toolResponse': ?instance.toolResponse,
  'partMetadata': ?instance.partMetadata,
  'executableCode': ?instance.executableCode,
  'codeExecutionResult': ?instance.codeExecutionResult,
  'audio_transcription': ?instance.audioTranscription,
  'mediaProcessing': ?_$MediaProcessingEnumMap[instance.mediaProcessing],
  'speech_metadata': ?instance.speechMetadata,
  'documentMetadata': ?instance.documentMetadata?.toJson(),
  'spreadsheetMetadata': ?instance.spreadsheetMetadata?.toJson(),
  'audioMetadata': ?instance.audioMetadata?.toJson(),
  'imageMetadata': ?instance.imageMetadata?.toJson(),
};

const _$MediaProcessingEnumMap = {
  MediaProcessing.MEDIA_PROCESSING_UNSPECIFIED: 'MEDIA_PROCESSING_UNSPECIFIED',
  MediaProcessing.STATIC: 'STATIC',
  MediaProcessing.AGENTIC: 'AGENTIC',
  MediaProcessing.AUTO: 'AUTO',
};

Blob _$BlobFromJson(Map<String, dynamic> json) => Blob(
  mimeType: json['mimeType'] as String,
  data: json['data'] as String,
  displayName: json['displayName'] as String?,
);

Map<String, dynamic> _$BlobToJson(Blob instance) => <String, dynamic>{
  'mimeType': instance.mimeType,
  'data': instance.data,
  'displayName': ?instance.displayName,
};

FileData _$FileDataFromJson(Map<String, dynamic> json) => FileData(
  displayName: json['display_name'] as String?,
  fileUri: json['file_uri'] as String?,
  mimeType: json['mime_type'] as String?,
);

Map<String, dynamic> _$FileDataToJson(FileData instance) => <String, dynamic>{
  'display_name': ?instance.displayName,
  'file_uri': ?instance.fileUri,
  'mime_type': ?instance.mimeType,
};

VideoMetadata _$VideoMetadataFromJson(Map<String, dynamic> json) =>
    VideoMetadata(
      startOffset: json['start_offset'] as String?,
      endOffset: json['end_offset'] as String?,
      fps: (json['fps'] as num?)?.toDouble(),
      contentLayers: (json['content_layers'] as List<dynamic>?)
          ?.map(
            (e) => $enumDecode(_$VideoMetadataContentLayerEnumMap, e),
          )
          .toList(),
    );

Map<String, dynamic> _$VideoMetadataToJson(VideoMetadata instance) =>
    <String, dynamic>{
      'start_offset': ?instance.startOffset,
      'end_offset': ?instance.endOffset,
      'fps': ?instance.fps,
      'content_layers': ?instance.contentLayers
          ?.map((e) => _$VideoMetadataContentLayerEnumMap[e]!)
          .toList(),
    };

const _$VideoMetadataContentLayerEnumMap = {
  VideoMetadataContentLayer.CONTENT_LAYER_UNSPECIFIED:
      'CONTENT_LAYER_UNSPECIFIED',
  VideoMetadataContentLayer.FRAMES: 'FRAMES',
  VideoMetadataContentLayer.AUDIO: 'AUDIO',
  VideoMetadataContentLayer.TRANSCRIPT: 'TRANSCRIPT',
};

PartMediaResolution _$PartMediaResolutionFromJson(Map<String, dynamic> json) =>
    PartMediaResolution(
      level: $enumDecodeNullable(
        _$PartMediaResolutionLevelEnumMap,
        json['level'],
      ),
      numTokens: (json['num_tokens'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PartMediaResolutionToJson(
  PartMediaResolution instance,
) => <String, dynamic>{
  'level': ?_$PartMediaResolutionLevelEnumMap[instance.level],
  'num_tokens': ?instance.numTokens,
};

const _$PartMediaResolutionLevelEnumMap = {
  PartMediaResolutionLevel.MEDIA_RESOLUTION_UNSPECIFIED:
      'MEDIA_RESOLUTION_UNSPECIFIED',
  PartMediaResolutionLevel.MEDIA_RESOLUTION_LOW: 'MEDIA_RESOLUTION_LOW',
  PartMediaResolutionLevel.MEDIA_RESOLUTION_MEDIUM: 'MEDIA_RESOLUTION_MEDIUM',
  PartMediaResolutionLevel.MEDIA_RESOLUTION_HIGH: 'MEDIA_RESOLUTION_HIGH',
  PartMediaResolutionLevel.MEDIA_RESOLUTION_ULTRA_HIGH:
      'MEDIA_RESOLUTION_ULTRA_HIGH',
};

Content _$ContentFromJson(Map<String, dynamic> json) => Content(
  parts: (json['parts'] as List<dynamic>?)
      ?.map((e) => Part.fromJson(e as Map<String, dynamic>))
      .toList(),
  role: json['role'] as String?,
);

Map<String, dynamic> _$ContentToJson(Content instance) => <String, dynamic>{
  'parts': ?instance.parts,
  'role': ?instance.role,
};

VoiceAudioData _$VoiceAudioDataFromJson(Map<String, dynamic> json) =>
    VoiceAudioData(
      data: json['data'] as String,
      mimeType: json['mime_type'] as String,
    );

Map<String, dynamic> _$VoiceAudioDataToJson(VoiceAudioData instance) =>
    <String, dynamic>{'data': instance.data, 'mime_type': instance.mimeType};

PromptedVoice _$PromptedVoiceFromJson(Map<String, dynamic> json) =>
    PromptedVoice(
      input: json['input'] as String,
      baseVoice: json['base_voice'] as String?,
    );

Map<String, dynamic> _$PromptedVoiceToJson(PromptedVoice instance) =>
    <String, dynamic>{
      'base_voice': ?instance.baseVoice,
      'input': instance.input,
    };

ReplicatedVoice _$ReplicatedVoiceFromJson(
  Map<String, dynamic> json,
) => ReplicatedVoice(
  consentAudio: json['consent_audio'] == null
      ? null
      : VoiceAudioData.fromJson(json['consent_audio'] as Map<String, dynamic>),
  sourceAudio: json['source_audio'] == null
      ? null
      : VoiceAudioData.fromJson(json['source_audio'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ReplicatedVoiceToJson(ReplicatedVoice instance) =>
    <String, dynamic>{
      'consent_audio': ?instance.consentAudio?.toJson(),
      'source_audio': ?instance.sourceAudio?.toJson(),
    };

VoiceResource _$VoiceResourceFromJson(
  Map<String, dynamic> json,
) => VoiceResource(
  id: json['id'] as String?,
  key: json['key'] as String?,
  type: $enumDecodeNullable(_$VoiceTypeEnumMap, json['type']),
  displayName: json['display_name'] as String?,
  description: json['description'] as String?,
  accent: json['accent'] as String?,
  gender: json['gender'] as String?,
  languageCode: json['language_code'] as String?,
  persona: json['persona'] as String?,
  pitch: $enumDecodeNullable(_$VoicePitchEnumMap, json['pitch']),
  context: json['context'] as String?,
  regionCode: json['region_code'] as String?,
  model: json['model'] as String?,
  expireTime: json['expire_time'] as String?,
  prompted: json['prompted'] == null
      ? null
      : PromptedVoice.fromJson(json['prompted'] as Map<String, dynamic>),
  replicated: json['replicated'] == null
      ? null
      : ReplicatedVoice.fromJson(json['replicated'] as Map<String, dynamic>),
  sampleAudio: json['sample_audio'] == null
      ? null
      : VoiceAudioData.fromJson(json['sample_audio'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VoiceResourceToJson(VoiceResource instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'key': ?instance.key,
      'type': ?_$VoiceTypeEnumMap[instance.type],
      'display_name': ?instance.displayName,
      'description': ?instance.description,
      'accent': ?instance.accent,
      'gender': ?instance.gender,
      'language_code': ?instance.languageCode,
      'persona': ?instance.persona,
      'pitch': ?_$VoicePitchEnumMap[instance.pitch],
      'context': ?instance.context,
      'region_code': ?instance.regionCode,
      'model': ?instance.model,
      'expire_time': ?instance.expireTime,
      'prompted': ?instance.prompted?.toJson(),
      'replicated': ?instance.replicated?.toJson(),
      'sample_audio': ?instance.sampleAudio?.toJson(),
    };

const _$VoiceTypeEnumMap = {
  VoiceType.replicated: 'replicated',
  VoiceType.prompted: 'prompted',
  VoiceType.prebuilt: 'prebuilt',
};

const _$VoicePitchEnumMap = {
  VoicePitch.low: 'low',
  VoicePitch.medium: 'medium',
  VoicePitch.high: 'high',
};

CreateVoiceRequest _$CreateVoiceRequestFromJson(
  Map<String, dynamic> json,
) => CreateVoiceRequest(
  type: $enumDecode(_$VoiceTypeEnumMap, json['type']),
  prompted: json['prompted'] == null
      ? null
      : PromptedVoice.fromJson(json['prompted'] as Map<String, dynamic>),
  replicated: json['replicated'] == null
      ? null
      : ReplicatedVoice.fromJson(json['replicated'] as Map<String, dynamic>),
  sampleAudio: json['sample_audio'] == null
      ? null
      : VoiceAudioData.fromJson(json['sample_audio'] as Map<String, dynamic>),
  store: json['store'] as bool?,
  displayName: json['display_name'] as String?,
  description: json['description'] as String?,
  accent: json['accent'] as String?,
  gender: json['gender'] as String?,
  languageCode: json['language_code'] as String?,
  persona: json['persona'] as String?,
  pitch: $enumDecodeNullable(_$VoicePitchEnumMap, json['pitch']),
  context: json['context'] as String?,
  regionCode: json['region_code'] as String?,
  model: json['model'] as String?,
);

Map<String, dynamic> _$CreateVoiceRequestToJson(CreateVoiceRequest instance) =>
    <String, dynamic>{
      'type': _$VoiceTypeEnumMap[instance.type]!,
      'prompted': ?instance.prompted?.toJson(),
      'replicated': ?instance.replicated?.toJson(),
      'sample_audio': ?instance.sampleAudio?.toJson(),
      'store': ?instance.store,
      'display_name': ?instance.displayName,
      'description': ?instance.description,
      'accent': ?instance.accent,
      'gender': ?instance.gender,
      'language_code': ?instance.languageCode,
      'persona': ?instance.persona,
      'pitch': ?_$VoicePitchEnumMap[instance.pitch],
      'context': ?instance.context,
      'region_code': ?instance.regionCode,
      'model': ?instance.model,
    };

ListVoicesResponse _$ListVoicesResponseFromJson(Map<String, dynamic> json) =>
    ListVoicesResponse(
      voices: (json['voices'] as List<dynamic>?)
          ?.map((e) => VoiceResource.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextPageToken: json['next_page_token'] as String?,
    );

Map<String, dynamic> _$ListVoicesResponseToJson(ListVoicesResponse instance) =>
    <String, dynamic>{
      'voices': ?instance.voices?.map((e) => e.toJson()).toList(),
      'next_page_token': ?instance.nextPageToken,
    };

DeleteVoiceResponse _$DeleteVoiceResponseFromJson(Map<String, dynamic> json) =>
    DeleteVoiceResponse(message: json['message'] as String?);

Map<String, dynamic> _$DeleteVoiceResponseToJson(
  DeleteVoiceResponse instance,
) => <String, dynamic>{'message': ?instance.message};

PrebuiltVoiceConfig _$PrebuiltVoiceConfigFromJson(Map<String, dynamic> json) =>
    PrebuiltVoiceConfig(voiceName: json['voice_name'] as String?);

Map<String, dynamic> _$PrebuiltVoiceConfigToJson(
  PrebuiltVoiceConfig instance,
) => <String, dynamic>{'voice_name': ?instance.voiceName};

VoiceConfig _$VoiceConfigFromJson(Map<String, dynamic> json) => VoiceConfig(
  replicatedVoiceConfig: json['replicated_voice_config'] == null
      ? null
      : ReplicatedVoiceConfig.fromJson(
          json['replicated_voice_config'] as Map<String, dynamic>,
        ),
  prebuiltVoiceConfig: json['prebuilt_voice_config'] == null
      ? null
      : PrebuiltVoiceConfig.fromJson(
          json['prebuilt_voice_config'] as Map<String, dynamic>,
        ),
  voice: json['voice'] as String?,
  promptedVoiceConfig: json['prompted_voice_config'] == null
      ? null
      : PromptedVoice.fromJson(
          json['prompted_voice_config'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$VoiceConfigToJson(VoiceConfig instance) =>
    <String, dynamic>{
      'replicated_voice_config': ?instance.replicatedVoiceConfig?.toJson(),
      'prebuilt_voice_config': ?instance.prebuiltVoiceConfig?.toJson(),
      'voice': ?instance.voice,
      'prompted_voice_config': ?instance.promptedVoiceConfig?.toJson(),
    };

VoiceConsentSignature _$VoiceConsentSignatureFromJson(
  Map<String, dynamic> json,
) => VoiceConsentSignature(signature: json['signature'] as String?);

Map<String, dynamic> _$VoiceConsentSignatureToJson(
  VoiceConsentSignature instance,
) => <String, dynamic>{'signature': ?instance.signature};

ReplicatedVoiceConfig _$ReplicatedVoiceConfigFromJson(
  Map<String, dynamic> json,
) => ReplicatedVoiceConfig(
  mimeType: json['mime_type'] as String?,
  voiceSampleAudio: json['voice_sample_audio'] as String?,
  consentAudio: json['consent_audio'] as String?,
  voiceConsentSignature: json['voice_consent_signature'] == null
      ? null
      : VoiceConsentSignature.fromJson(
          json['voice_consent_signature'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ReplicatedVoiceConfigToJson(
  ReplicatedVoiceConfig instance,
) => <String, dynamic>{
  'mime_type': ?instance.mimeType,
  'voice_sample_audio': ?instance.voiceSampleAudio,
  'consent_audio': ?instance.consentAudio,
  'voice_consent_signature': ?instance.voiceConsentSignature,
};

SpeakerVoiceConfig _$SpeakerVoiceConfigFromJson(Map<String, dynamic> json) =>
    SpeakerVoiceConfig(
      speaker: json['speaker'] as String?,
      voiceConfig: json['voice_config'] == null
          ? null
          : VoiceConfig.fromJson(json['voice_config'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SpeakerVoiceConfigToJson(SpeakerVoiceConfig instance) =>
    <String, dynamic>{
      'speaker': ?instance.speaker,
      'voice_config': ?instance.voiceConfig,
    };

MultiSpeakerVoiceConfig _$MultiSpeakerVoiceConfigFromJson(
  Map<String, dynamic> json,
) => MultiSpeakerVoiceConfig(
  speakerVoiceConfigs: (json['speaker_voice_configs'] as List<dynamic>?)
      ?.map((e) => SpeakerVoiceConfig.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$MultiSpeakerVoiceConfigToJson(
  MultiSpeakerVoiceConfig instance,
) => <String, dynamic>{'speaker_voice_configs': ?instance.speakerVoiceConfigs};

SpeechConfig _$SpeechConfigFromJson(Map<String, dynamic> json) => SpeechConfig(
  voiceConfig: json['voice_config'] == null
      ? null
      : VoiceConfig.fromJson(json['voice_config'] as Map<String, dynamic>),
  languageCode: json['language_code'] as String?,
  multiSpeakerVoiceConfig: json['multi_speaker_voice_config'] == null
      ? null
      : MultiSpeakerVoiceConfig.fromJson(
          json['multi_speaker_voice_config'] as Map<String, dynamic>,
        ),
  voice: json['voice'] as String?,
  textNormalization: $enumDecodeNullable(
    _$TextNormalizationEnumMap,
    json['text_normalization'],
  ),
);

Map<String, dynamic> _$SpeechConfigToJson(SpeechConfig instance) =>
    <String, dynamic>{
      'voice_config': ?instance.voiceConfig?.toJson(),
      'language_code': ?instance.languageCode,
      'multi_speaker_voice_config': ?instance.multiSpeakerVoiceConfig?.toJson(),
      'voice': ?instance.voice,
      'text_normalization':
          ?_$TextNormalizationEnumMap[instance.textNormalization],
    };

const _$TextNormalizationEnumMap = {
  TextNormalization.TEXT_NORMALIZATION_UNSPECIFIED:
      'TEXT_NORMALIZATION_UNSPECIFIED',
  TextNormalization.AUTO: 'AUTO',
  TextNormalization.ENABLED: 'ENABLED',
  TextNormalization.DISABLED: 'DISABLED',
};

ThinkingConfig _$ThinkingConfigFromJson(Map<String, dynamic> json) =>
    ThinkingConfig(
      includeThoughts: json['include_thoughts'] as bool?,
      thinkingBudget: (json['thinking_budget'] as num?)?.toInt(),
      thinkingLevel: $enumDecodeNullable(
        _$ThinkingLevelEnumMap,
        json['thinking_level'],
      ),
    );

Map<String, dynamic> _$ThinkingConfigToJson(ThinkingConfig instance) =>
    <String, dynamic>{
      'include_thoughts': ?instance.includeThoughts,
      'thinking_budget': ?instance.thinkingBudget,
      'thinking_level': ?_$ThinkingLevelEnumMap[instance.thinkingLevel],
    };

const _$ThinkingLevelEnumMap = {
  ThinkingLevel.THINKING_LEVEL_UNSPECIFIED: 'THINKING_LEVEL_UNSPECIFIED',
  ThinkingLevel.MINIMAL: 'MINIMAL',
  ThinkingLevel.LOW: 'LOW',
  ThinkingLevel.MEDIUM: 'MEDIUM',
  ThinkingLevel.HIGH: 'HIGH',
  ThinkingLevel.XHIGH: 'XHIGH',
};

TranslationConfig _$TranslationConfigFromJson(Map<String, dynamic> json) =>
    TranslationConfig(
      echoTargetLanguage: json['echo_target_language'] as bool?,
      targetLanguageCode: json['target_language_code'] as String?,
    );

Map<String, dynamic> _$TranslationConfigToJson(TranslationConfig instance) =>
    <String, dynamic>{
      'echo_target_language': ?instance.echoTargetLanguage,
      'target_language_code': ?instance.targetLanguageCode,
    };

GenerationConfig _$GenerationConfigFromJson(Map<String, dynamic> json) =>
    GenerationConfig(
      temperature: (json['temperature'] as num?)?.toDouble(),
      topK: (json['top_k'] as num?)?.toInt(),
      topP: (json['top_p'] as num?)?.toDouble(),
      maxOutputTokens: (json['max_output_tokens'] as num?)?.toInt(),
      responseModalities: (json['response_modalities'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$ModalityEnumMap, e))
          .toList(),
      mediaResolution: $enumDecodeNullable(
        _$MediaResolutionEnumMap,
        json['media_resolution'],
      ),
      seed: (json['seed'] as num?)?.toInt(),
      speechConfig: json['speech_config'] == null
          ? null
          : SpeechConfig.fromJson(
              json['speech_config'] as Map<String, dynamic>,
            ),
      thinkingConfig: json['thinking_config'] == null
          ? null
          : ThinkingConfig.fromJson(
              json['thinking_config'] as Map<String, dynamic>,
            ),
      enableAffectiveDialog: json['enable_affective_dialog'] as bool?,
      translationConfig: json['translation_config'] == null
          ? null
          : TranslationConfig.fromJson(
              json['translation_config'] as Map<String, dynamic>,
            ),
      audioTranscriptionConfig: json['audio_transcription_config'] == null
          ? null
          : AudioTranscriptionConfig.fromJson(
              json['audio_transcription_config'] as Map<String, dynamic>,
            ),
      labels: (json['labels'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ),
      streamFunctionCallArguments:
          json['stream_function_call_arguments'] as bool?,
      cacheControl: json['cache_control'] == null
          ? null
          : RequestCacheControl.fromJson(
              json['cache_control'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$GenerationConfigToJson(GenerationConfig instance) =>
    <String, dynamic>{
      'temperature': ?instance.temperature,
      'top_k': ?instance.topK,
      'top_p': ?instance.topP,
      'max_output_tokens': ?instance.maxOutputTokens,
      'response_modalities': ?instance.responseModalities
          ?.map((e) => _$ModalityEnumMap[e]!)
          .toList(),
      'media_resolution': ?_$MediaResolutionEnumMap[instance.mediaResolution],
      'seed': ?instance.seed,
      'speech_config': ?instance.speechConfig,
      'thinking_config': ?instance.thinkingConfig,
      'enable_affective_dialog': ?instance.enableAffectiveDialog,
      'translation_config': ?instance.translationConfig,
      'audio_transcription_config': ?instance.audioTranscriptionConfig,
      'labels': ?instance.labels,
      'stream_function_call_arguments': ?instance.streamFunctionCallArguments,
      'cache_control': ?instance.cacheControl?.toJson(),
    };

const _$ModalityEnumMap = {
  Modality.MODALITY_UNSPECIFIED: 'MODALITY_UNSPECIFIED',
  Modality.TEXT: 'TEXT',
  Modality.IMAGE: 'IMAGE',
  Modality.AUDIO: 'AUDIO',
  Modality.VIDEO: 'VIDEO',
};

const _$MediaResolutionEnumMap = {
  MediaResolution.MEDIA_RESOLUTION_UNSPECIFIED: 'MEDIA_RESOLUTION_UNSPECIFIED',
  MediaResolution.MEDIA_RESOLUTION_LOW: 'MEDIA_RESOLUTION_LOW',
  MediaResolution.MEDIA_RESOLUTION_MEDIUM: 'MEDIA_RESOLUTION_MEDIUM',
  MediaResolution.MEDIA_RESOLUTION_HIGH: 'MEDIA_RESOLUTION_HIGH',
};

AutomaticActivityDetection _$AutomaticActivityDetectionFromJson(
  Map<String, dynamic> json,
) => AutomaticActivityDetection(
  disabled: json['disabled'] as bool?,
  startOfSpeechSensitivity: $enumDecodeNullable(
    _$StartSensitivityEnumMap,
    json['start_of_speech_sensitivity'],
  ),
  endOfSpeechSensitivity: $enumDecodeNullable(
    _$EndSensitivityEnumMap,
    json['end_of_speech_sensitivity'],
  ),
  prefixPaddingMs: (json['prefix_padding_ms'] as num?)?.toInt(),
  silenceDurationMs: (json['silence_duration_ms'] as num?)?.toInt(),
);

Map<String, dynamic> _$AutomaticActivityDetectionToJson(
  AutomaticActivityDetection instance,
) => <String, dynamic>{
  'disabled': ?instance.disabled,
  'start_of_speech_sensitivity':
      ?_$StartSensitivityEnumMap[instance.startOfSpeechSensitivity],
  'end_of_speech_sensitivity':
      ?_$EndSensitivityEnumMap[instance.endOfSpeechSensitivity],
  'prefix_padding_ms': ?instance.prefixPaddingMs,
  'silence_duration_ms': ?instance.silenceDurationMs,
};

const _$StartSensitivityEnumMap = {
  StartSensitivity.START_SENSITIVITY_UNSPECIFIED:
      'START_SENSITIVITY_UNSPECIFIED',
  StartSensitivity.START_SENSITIVITY_LOW: 'START_SENSITIVITY_LOW',
  StartSensitivity.START_SENSITIVITY_HIGH: 'START_SENSITIVITY_HIGH',
};

const _$EndSensitivityEnumMap = {
  EndSensitivity.END_SENSITIVITY_UNSPECIFIED: 'END_SENSITIVITY_UNSPECIFIED',
  EndSensitivity.END_SENSITIVITY_LOW: 'END_SENSITIVITY_LOW',
  EndSensitivity.END_SENSITIVITY_HIGH: 'END_SENSITIVITY_HIGH',
};

RealtimeInputConfig _$RealtimeInputConfigFromJson(Map<String, dynamic> json) =>
    RealtimeInputConfig(
      automaticActivityDetection: json['automatic_activity_detection'] == null
          ? null
          : AutomaticActivityDetection.fromJson(
              json['automatic_activity_detection'] as Map<String, dynamic>,
            ),
      activityHandling: $enumDecodeNullable(
        _$ActivityHandlingEnumMap,
        json['activity_handling'],
      ),
      turnCoverage: $enumDecodeNullable(
        _$TurnCoverageEnumMap,
        json['turn_coverage'],
      ),
      interimTranscriptTimestampEnabled:
          json['interim_transcript_timestamp_enabled'] as bool?,
    );

Map<String, dynamic> _$RealtimeInputConfigToJson(
  RealtimeInputConfig instance,
) => <String, dynamic>{
  'automatic_activity_detection': ?instance.automaticActivityDetection,
  'activity_handling': ?_$ActivityHandlingEnumMap[instance.activityHandling],
  'turn_coverage': ?_$TurnCoverageEnumMap[instance.turnCoverage],
  'interim_transcript_timestamp_enabled':
      ?instance.interimTranscriptTimestampEnabled,
};

const _$ActivityHandlingEnumMap = {
  ActivityHandling.ACTIVITY_HANDLING_UNSPECIFIED:
      'ACTIVITY_HANDLING_UNSPECIFIED',
  ActivityHandling.START_OF_ACTIVITY_INTERRUPTS: 'START_OF_ACTIVITY_INTERRUPTS',
  ActivityHandling.NO_INTERRUPTION: 'NO_INTERRUPTION',
  ActivityHandling.START_OF_ACTIVITY_DOES_NOT_INTERRUPT: 'NO_INTERRUPTION',
};

const _$TurnCoverageEnumMap = {
  TurnCoverage.TURN_COVERAGE_UNSPECIFIED: 'TURN_COVERAGE_UNSPECIFIED',
  TurnCoverage.TURN_INCLUDES_ONLY_ACTIVITY: 'TURN_INCLUDES_ONLY_ACTIVITY',
  TurnCoverage.TURN_INCLUDES_ALL_INPUT: 'TURN_INCLUDES_ALL_INPUT',
  TurnCoverage.TURN_INCLUDES_AUDIO_ACTIVITY_AND_ALL_VIDEO:
      'TURN_INCLUDES_AUDIO_ACTIVITY_AND_ALL_VIDEO',
};

SessionResumptionConfig _$SessionResumptionConfigFromJson(
  Map<String, dynamic> json,
) => SessionResumptionConfig(
  handle: json['handle'] as String?,
  transparent: json['transparent'] as bool?,
);

Map<String, dynamic> _$SessionResumptionConfigToJson(
  SessionResumptionConfig instance,
) => <String, dynamic>{
  'handle': ?instance.handle,
  'transparent': ?instance.transparent,
};

SlidingWindow _$SlidingWindowFromJson(Map<String, dynamic> json) =>
    SlidingWindow(targetTokens: json['target_tokens']);

Map<String, dynamic> _$SlidingWindowToJson(SlidingWindow instance) =>
    <String, dynamic>{'target_tokens': ?instance.targetTokens};

ContextWindowCompressionConfig _$ContextWindowCompressionConfigFromJson(
  Map<String, dynamic> json,
) => ContextWindowCompressionConfig(
  triggerTokens: json['trigger_tokens'],
  slidingWindow: json['sliding_window'] == null
      ? null
      : SlidingWindow.fromJson(json['sliding_window'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ContextWindowCompressionConfigToJson(
  ContextWindowCompressionConfig instance,
) => <String, dynamic>{
  'trigger_tokens': ?instance.triggerTokens,
  'sliding_window': ?instance.slidingWindow,
};

LanguageAuto _$LanguageAutoFromJson(Map<String, dynamic> json) =>
    LanguageAuto();

Map<String, dynamic> _$LanguageAutoToJson(LanguageAuto instance) =>
    <String, dynamic>{};

LanguageHints _$LanguageHintsFromJson(Map<String, dynamic> json) =>
    LanguageHints(
      languageCodes: (json['language_codes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$LanguageHintsToJson(LanguageHints instance) =>
    <String, dynamic>{'language_codes': ?instance.languageCodes};

AudioTranscriptionConfig _$AudioTranscriptionConfigFromJson(
  Map<String, dynamic> json,
) => AudioTranscriptionConfig(
  languageCodes: (json['language_codes'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  languageAuto: json['language_auto'] == null
      ? null
      : LanguageAuto.fromJson(json['language_auto'] as Map<String, dynamic>),
  languageHints: json['language_hints'] == null
      ? null
      : LanguageHints.fromJson(json['language_hints'] as Map<String, dynamic>),
  customVocabulary: (json['custom_vocabulary'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  adaptationPhrases: (json['adaptation_phrases'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  wordTimestamp: json['word_timestamp'] as bool?,
  diarization: json['diarization'] as bool?,
  mode: $enumDecodeNullable(
    _$AudioTranscriptionConfigModeEnumMap,
    json['mode'],
  ),
  sourceText: json['source_text'] as String?,
);

Map<String, dynamic> _$AudioTranscriptionConfigToJson(
  AudioTranscriptionConfig instance,
) => <String, dynamic>{
  'language_codes': ?instance.languageCodes,
  'language_auto': ?instance.languageAuto,
  'language_hints': ?instance.languageHints,
  'custom_vocabulary': ?instance.customVocabulary,
  'adaptation_phrases': ?instance.adaptationPhrases,
  'word_timestamp': ?instance.wordTimestamp,
  'diarization': ?instance.diarization,
  'mode': ?_$AudioTranscriptionConfigModeEnumMap[instance.mode],
  'source_text': ?instance.sourceText,
};

SmartTranscriptionMode _$SmartTranscriptionModeFromJson(
  Map<String, dynamic> json,
) => SmartTranscriptionMode(
  type: json['type'] as String? ?? 'smart',
  sourceText: json['source_text'] as String?,
);

Map<String, dynamic> _$SmartTranscriptionModeToJson(
  SmartTranscriptionMode instance,
) => <String, dynamic>{
  'type': instance.type,
  'source_text': ?instance.sourceText,
};

const _$AudioTranscriptionConfigModeEnumMap = {
  AudioTranscriptionConfigMode.MODE_UNSPECIFIED: 'MODE_UNSPECIFIED',
  AudioTranscriptionConfigMode.VERBATIM: 'VERBATIM',
  AudioTranscriptionConfigMode.SMART: 'SMART',
};

ProactivityConfig _$ProactivityConfigFromJson(Map<String, dynamic> json) =>
    ProactivityConfig(
      proactiveAudio: json['proactive_audio'] as bool?,
      proactiveVideo: json['proactive_video'] as bool?,
    );

Map<String, dynamic> _$ProactivityConfigToJson(ProactivityConfig instance) =>
    <String, dynamic>{
      'proactive_audio': ?instance.proactiveAudio,
      'proactive_video': ?instance.proactiveVideo,
    };

HistoryConfig _$HistoryConfigFromJson(Map<String, dynamic> json) =>
    HistoryConfig(
      initialHistoryInClientContent:
          json['initial_history_in_client_content'] as bool?,
    );

Map<String, dynamic> _$HistoryConfigToJson(
  HistoryConfig instance,
) => <String, dynamic>{
  'initial_history_in_client_content': ?instance.initialHistoryInClientContent,
};

SafetySetting _$SafetySettingFromJson(Map<String, dynamic> json) =>
    SafetySetting(
      category: $enumDecodeNullable(_$HarmCategoryEnumMap, json['category']),
      method: $enumDecodeNullable(_$HarmBlockMethodEnumMap, json['method']),
      threshold: $enumDecodeNullable(
        _$HarmBlockThresholdEnumMap,
        json['threshold'],
      ),
    );

Map<String, dynamic> _$SafetySettingToJson(SafetySetting instance) =>
    <String, dynamic>{
      'category': ?_$HarmCategoryEnumMap[instance.category],
      'method': ?_$HarmBlockMethodEnumMap[instance.method],
      'threshold': ?_$HarmBlockThresholdEnumMap[instance.threshold],
    };

const _$HarmCategoryEnumMap = {
  HarmCategory.HARM_CATEGORY_UNSPECIFIED: 'HARM_CATEGORY_UNSPECIFIED',
  HarmCategory.HARM_CATEGORY_HATE_SPEECH: 'HARM_CATEGORY_HATE_SPEECH',
  HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT:
      'HARM_CATEGORY_DANGEROUS_CONTENT',
  HarmCategory.HARM_CATEGORY_HARASSMENT: 'HARM_CATEGORY_HARASSMENT',
  HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT:
      'HARM_CATEGORY_SEXUALLY_EXPLICIT',
  HarmCategory.HARM_CATEGORY_CIVIC_INTEGRITY: 'HARM_CATEGORY_CIVIC_INTEGRITY',
  HarmCategory.HARM_CATEGORY_IMAGE_HATE: 'HARM_CATEGORY_IMAGE_HATE',
  HarmCategory.HARM_CATEGORY_IMAGE_DANGEROUS_CONTENT:
      'HARM_CATEGORY_IMAGE_DANGEROUS_CONTENT',
  HarmCategory.HARM_CATEGORY_IMAGE_HARASSMENT: 'HARM_CATEGORY_IMAGE_HARASSMENT',
  HarmCategory.HARM_CATEGORY_IMAGE_SEXUALLY_EXPLICIT:
      'HARM_CATEGORY_IMAGE_SEXUALLY_EXPLICIT',
  HarmCategory.HARM_CATEGORY_JAILBREAK: 'HARM_CATEGORY_JAILBREAK',
};

const _$HarmBlockMethodEnumMap = {
  HarmBlockMethod.HARM_BLOCK_METHOD_UNSPECIFIED:
      'HARM_BLOCK_METHOD_UNSPECIFIED',
  HarmBlockMethod.SEVERITY: 'SEVERITY',
  HarmBlockMethod.PROBABILITY: 'PROBABILITY',
};

const _$HarmBlockThresholdEnumMap = {
  HarmBlockThreshold.HARM_BLOCK_THRESHOLD_UNSPECIFIED:
      'HARM_BLOCK_THRESHOLD_UNSPECIFIED',
  HarmBlockThreshold.BLOCK_LOW_AND_ABOVE: 'BLOCK_LOW_AND_ABOVE',
  HarmBlockThreshold.BLOCK_MEDIUM_AND_ABOVE: 'BLOCK_MEDIUM_AND_ABOVE',
  HarmBlockThreshold.BLOCK_ONLY_HIGH: 'BLOCK_ONLY_HIGH',
  HarmBlockThreshold.BLOCK_NONE: 'BLOCK_NONE',
  HarmBlockThreshold.OFF: 'OFF',
};

CustomizedAvatar _$CustomizedAvatarFromJson(Map<String, dynamic> json) =>
    CustomizedAvatar(
      imageMimeType: json['image_mime_type'] as String?,
      imageData: json['image_data'] as String?,
    );

Map<String, dynamic> _$CustomizedAvatarToJson(CustomizedAvatar instance) =>
    <String, dynamic>{
      'image_mime_type': ?instance.imageMimeType,
      'image_data': ?instance.imageData,
    };

AvatarConfig _$AvatarConfigFromJson(Map<String, dynamic> json) => AvatarConfig(
  avatarName: json['avatar_name'] as String?,
  customizedAvatar: json['customized_avatar'] == null
      ? null
      : CustomizedAvatar.fromJson(
          json['customized_avatar'] as Map<String, dynamic>,
        ),
  audioBitrateBps: (json['audio_bitrate_bps'] as num?)?.toInt(),
  videoBitrateBps: (json['video_bitrate_bps'] as num?)?.toInt(),
);

Map<String, dynamic> _$AvatarConfigToJson(AvatarConfig instance) =>
    <String, dynamic>{
      'avatar_name': ?instance.avatarName,
      'customized_avatar': ?instance.customizedAvatar,
      'audio_bitrate_bps': ?instance.audioBitrateBps,
      'video_bitrate_bps': ?instance.videoBitrateBps,
    };

LiveClientSetup _$LiveClientSetupFromJson(
  Map<String, dynamic> json,
) => LiveClientSetup(
  model: json['model'] as String,
  generationConfig: json['generation_config'] == null
      ? null
      : GenerationConfig.fromJson(
          json['generation_config'] as Map<String, dynamic>,
        ),
  systemInstruction: json['system_instruction'] == null
      ? null
      : Content.fromJson(json['system_instruction'] as Map<String, dynamic>),
  tools: (json['tools'] as List<dynamic>?)
      ?.map((e) => Tool.fromJson(e as Map<String, dynamic>))
      .toList(),
  realtimeInputConfig: json['realtime_input_config'] == null
      ? null
      : RealtimeInputConfig.fromJson(
          json['realtime_input_config'] as Map<String, dynamic>,
        ),
  sessionResumption: json['session_resumption'] == null
      ? null
      : SessionResumptionConfig.fromJson(
          json['session_resumption'] as Map<String, dynamic>,
        ),
  contextWindowCompression: json['context_window_compression'] == null
      ? null
      : ContextWindowCompressionConfig.fromJson(
          json['context_window_compression'] as Map<String, dynamic>,
        ),
  inputAudioTranscription: json['input_audio_transcription'] == null
      ? null
      : AudioTranscriptionConfig.fromJson(
          json['input_audio_transcription'] as Map<String, dynamic>,
        ),
  outputAudioTranscription: json['output_audio_transcription'] == null
      ? null
      : AudioTranscriptionConfig.fromJson(
          json['output_audio_transcription'] as Map<String, dynamic>,
        ),
  proactivity: json['proactivity'] == null
      ? null
      : ProactivityConfig.fromJson(json['proactivity'] as Map<String, dynamic>),
  explicitVadSignal: json['explicit_vad_signal'] as bool?,
  avatarConfig: json['avatar_config'] == null
      ? null
      : AvatarConfig.fromJson(json['avatar_config'] as Map<String, dynamic>),
  safetySettings: (json['safety_settings'] as List<dynamic>?)
      ?.map((e) => SafetySetting.fromJson(e as Map<String, dynamic>))
      .toList(),
  historyConfig: json['history_config'] == null
      ? null
      : HistoryConfig.fromJson(json['history_config'] as Map<String, dynamic>),
  labels: (json['labels'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
);

Map<String, dynamic> _$LiveClientSetupToJson(LiveClientSetup instance) =>
    <String, dynamic>{
      'model': instance.model,
      'generation_config': ?instance.generationConfig,
      'system_instruction': ?instance.systemInstruction,
      'tools': ?instance.tools,
      'realtime_input_config': ?instance.realtimeInputConfig,
      'session_resumption': ?instance.sessionResumption,
      'context_window_compression': ?instance.contextWindowCompression,
      'input_audio_transcription': ?instance.inputAudioTranscription,
      'output_audio_transcription': ?instance.outputAudioTranscription,
      'proactivity': ?instance.proactivity,
      'explicit_vad_signal': ?instance.explicitVadSignal,
      'avatar_config': ?instance.avatarConfig,
      'safety_settings': ?instance.safetySettings,
      'history_config': ?instance.historyConfig,
      'labels': ?instance.labels,
    };

HttpOptions _$HttpOptionsFromJson(Map<String, dynamic> json) => HttpOptions(
  baseUrl: json['base_url'] as String?,
  apiVersion: json['api_version'] as String?,
  headers: (json['headers'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
  timeout: (json['timeout'] as num?)?.toInt(),
  extraBody: json['extra_body'] as Map<String, dynamic>?,
  retryOptions: json['retry_options'] as Map<String, dynamic>?,
  clientArgs: json['client_args'] as Map<String, dynamic>?,
  asyncClientArgs: json['async_client_args'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$HttpOptionsToJson(HttpOptions instance) =>
    <String, dynamic>{
      'base_url': ?instance.baseUrl,
      'api_version': ?instance.apiVersion,
      'headers': ?instance.headers,
      'timeout': ?instance.timeout,
      'extra_body': ?instance.extraBody,
      'retry_options': ?instance.retryOptions,
      'client_args': ?instance.clientArgs,
      'async_client_args': ?instance.asyncClientArgs,
    };

PartialArg _$PartialArgFromJson(Map<String, dynamic> json) => PartialArg(
  boolValue: json['bool_value'] as bool?,
  jsonPath: json['json_path'] as String?,
  nullValue: json['null_value'] as String?,
  numberValue: (json['number_value'] as num?)?.toDouble(),
  stringValue: json['string_value'] as String?,
  willContinue: json['will_continue'] as bool?,
);

Map<String, dynamic> _$PartialArgToJson(PartialArg instance) =>
    <String, dynamic>{
      'bool_value': ?instance.boolValue,
      'json_path': ?instance.jsonPath,
      'null_value': ?instance.nullValue,
      'number_value': ?instance.numberValue,
      'string_value': ?instance.stringValue,
      'will_continue': ?instance.willContinue,
    };

FunctionCall _$FunctionCallFromJson(Map<String, dynamic> json) => FunctionCall(
  id: json['id'] as String?,
  name: json['name'] as String?,
  args: json['args'] as Map<String, dynamic>?,
  partialArgs: (json['partial_args'] as List<dynamic>?)
      ?.map((e) => PartialArg.fromJson(e as Map<String, dynamic>))
      .toList(),
  willContinue: json['will_continue'] as bool?,
);

Map<String, dynamic> _$FunctionCallToJson(FunctionCall instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': ?instance.name,
      'args': ?instance.args,
      'partial_args': ?instance.partialArgs,
      'will_continue': ?instance.willContinue,
    };

ToolCall _$ToolCallFromJson(Map<String, dynamic> json) => ToolCall(
  id: json['id'] as String?,
  toolType: $enumDecodeNullable(_$ToolTypeEnumMap, json['tool_type']),
  args: json['args'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$ToolCallToJson(ToolCall instance) => <String, dynamic>{
  'id': ?instance.id,
  'tool_type': ?_$ToolTypeEnumMap[instance.toolType],
  'args': ?instance.args,
};

const _$ToolTypeEnumMap = {
  ToolType.TOOL_TYPE_UNSPECIFIED: 'TOOL_TYPE_UNSPECIFIED',
  ToolType.GOOGLE_SEARCH_WEB: 'GOOGLE_SEARCH_WEB',
  ToolType.GOOGLE_SEARCH_IMAGE: 'GOOGLE_SEARCH_IMAGE',
  ToolType.URL_CONTEXT: 'URL_CONTEXT',
  ToolType.GOOGLE_MAPS: 'GOOGLE_MAPS',
  ToolType.FILE_SEARCH: 'FILE_SEARCH',
  ToolType.MEDIA_PROCESSING: 'MEDIA_PROCESSING',
};

ToolResponse _$ToolResponseFromJson(Map<String, dynamic> json) => ToolResponse(
  id: json['id'] as String?,
  toolType: $enumDecodeNullable(_$ToolTypeEnumMap, json['tool_type']),
  response: json['response'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$ToolResponseToJson(ToolResponse instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'tool_type': ?_$ToolTypeEnumMap[instance.toolType],
      'response': ?instance.response,
    };

FunctionResponseBlob _$FunctionResponseBlobFromJson(
  Map<String, dynamic> json,
) => FunctionResponseBlob(
  mimeType: json['mime_type'] as String?,
  data: json['data'] as String?,
  displayName: json['display_name'] as String?,
);

Map<String, dynamic> _$FunctionResponseBlobToJson(
  FunctionResponseBlob instance,
) => <String, dynamic>{
  'mime_type': ?instance.mimeType,
  'data': ?instance.data,
  'display_name': ?instance.displayName,
};

FunctionResponseFileData _$FunctionResponseFileDataFromJson(
  Map<String, dynamic> json,
) => FunctionResponseFileData(
  fileUri: json['file_uri'] as String?,
  mimeType: json['mime_type'] as String?,
  displayName: json['display_name'] as String?,
);

Map<String, dynamic> _$FunctionResponseFileDataToJson(
  FunctionResponseFileData instance,
) => <String, dynamic>{
  'file_uri': ?instance.fileUri,
  'mime_type': ?instance.mimeType,
  'display_name': ?instance.displayName,
};

FunctionResponsePart _$FunctionResponsePartFromJson(
  Map<String, dynamic> json,
) => FunctionResponsePart(
  inlineData: json['inline_data'] == null
      ? null
      : FunctionResponseBlob.fromJson(
          json['inline_data'] as Map<String, dynamic>,
        ),
  fileData: json['file_data'] == null
      ? null
      : FunctionResponseFileData.fromJson(
          json['file_data'] as Map<String, dynamic>,
        ),
  mediaProcessing: $enumDecodeNullable(
    _$MediaProcessingEnumMap,
    json['media_processing'],
  ),
  mediaResolution: json['media_resolution'] == null
      ? null
      : PartMediaResolution.fromJson(
          json['media_resolution'] as Map<String, dynamic>,
        ),
  videoMetadata: json['video_metadata'] == null
      ? null
      : VideoMetadata.fromJson(json['video_metadata'] as Map<String, dynamic>),
  documentMetadata: json['document_metadata'] == null
      ? null
      : DocumentMetadata.fromJson(
          json['document_metadata'] as Map<String, dynamic>,
        ),
  spreadsheetMetadata: json['spreadsheet_metadata'] == null
      ? null
      : SpreadsheetMetadata.fromJson(
          json['spreadsheet_metadata'] as Map<String, dynamic>,
        ),
  audioMetadata: json['audio_metadata'] == null
      ? null
      : AudioMetadata.fromJson(json['audio_metadata'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FunctionResponsePartToJson(
  FunctionResponsePart instance,
) => <String, dynamic>{
  'inline_data': ?instance.inlineData?.toJson(),
  'file_data': ?instance.fileData?.toJson(),
  'media_processing': ?_$MediaProcessingEnumMap[instance.mediaProcessing],
  'media_resolution': ?instance.mediaResolution?.toJson(),
  'video_metadata': ?instance.videoMetadata?.toJson(),
  'document_metadata': ?instance.documentMetadata?.toJson(),
  'spreadsheet_metadata': ?instance.spreadsheetMetadata?.toJson(),
  'audio_metadata': ?instance.audioMetadata?.toJson(),
};

FunctionResponse _$FunctionResponseFromJson(Map<String, dynamic> json) =>
    FunctionResponse(
      id: json['id'] as String?,
      name: json['name'] as String?,
      response: json['response'] as Map<String, dynamic>?,
      willContinue: json['will_continue'] as bool?,
      scheduling: $enumDecodeNullable(
        _$FunctionResponseSchedulingEnumMap,
        json['scheduling'],
      ),
      parts: (json['parts'] as List<dynamic>?)
          ?.map((e) => FunctionResponsePart.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FunctionResponseToJson(FunctionResponse instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': ?instance.name,
      'response': ?instance.response,
      'will_continue': ?instance.willContinue,
      'scheduling': ?_$FunctionResponseSchedulingEnumMap[instance.scheduling],
      'parts': ?instance.parts?.map((e) => e.toJson()).toList(),
    };

const _$FunctionResponseSchedulingEnumMap = {
  FunctionResponseScheduling.SCHEDULING_UNSPECIFIED: 'SCHEDULING_UNSPECIFIED',
  FunctionResponseScheduling.SILENT: 'SILENT',
  FunctionResponseScheduling.WHEN_IDLE: 'WHEN_IDLE',
  FunctionResponseScheduling.INTERRUPT: 'INTERRUPT',
};

FunctionDeclaration _$FunctionDeclarationFromJson(Map<String, dynamic> json) =>
    FunctionDeclaration(
      description: json['description'] as String?,
      name: json['name'] as String?,
      parameters: json['parameters'] as Map<String, dynamic>?,
      parametersJsonSchema: json['parameters_json_schema'],
      response: json['response'] as Map<String, dynamic>?,
      responseJsonSchema: json['response_json_schema'],
      behavior: $enumDecodeNullable(_$BehaviorEnumMap, json['behavior']),
      deferLoading: json['defer_loading'] as bool?,
      shortDescription: json['short_description'] as String?,
    );

Map<String, dynamic> _$FunctionDeclarationToJson(
  FunctionDeclaration instance,
) => <String, dynamic>{
  'description': ?instance.description,
  'name': ?instance.name,
  'parameters': ?instance.parameters,
  'parameters_json_schema': ?instance.parametersJsonSchema,
  'response': ?instance.response,
  'response_json_schema': ?instance.responseJsonSchema,
  'behavior': ?_$BehaviorEnumMap[instance.behavior],
  'defer_loading': ?instance.deferLoading,
  'short_description': ?instance.shortDescription,
};

const _$BehaviorEnumMap = {
  Behavior.UNSPECIFIED: 'UNSPECIFIED',
  Behavior.BLOCKING: 'BLOCKING',
  Behavior.NON_BLOCKING: 'NON_BLOCKING',
};

Interval _$IntervalFromJson(Map<String, dynamic> json) => Interval(
  startTime: json['start_time'] == null
      ? null
      : DateTime.parse(json['start_time'] as String),
  endTime: json['end_time'] == null
      ? null
      : DateTime.parse(json['end_time'] as String),
);

Map<String, dynamic> _$IntervalToJson(Interval instance) => <String, dynamic>{
  'start_time': ?instance.startTime?.toIso8601String(),
  'end_time': ?instance.endTime?.toIso8601String(),
};

WebSearch _$WebSearchFromJson(Map<String, dynamic> json) => WebSearch();

Map<String, dynamic> _$WebSearchToJson(WebSearch instance) =>
    <String, dynamic>{};

ImageSearch _$ImageSearchFromJson(Map<String, dynamic> json) => ImageSearch();

Map<String, dynamic> _$ImageSearchToJson(ImageSearch instance) =>
    <String, dynamic>{};

SearchTypes _$SearchTypesFromJson(Map<String, dynamic> json) => SearchTypes(
  webSearch: json['web_search'] == null
      ? null
      : WebSearch.fromJson(json['web_search'] as Map<String, dynamic>),
  imageSearch: json['image_search'] == null
      ? null
      : ImageSearch.fromJson(json['image_search'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SearchTypesToJson(SearchTypes instance) =>
    <String, dynamic>{
      'web_search': ?instance.webSearch?.toJson(),
      'image_search': ?instance.imageSearch?.toJson(),
    };

GoogleSearch _$GoogleSearchFromJson(Map<String, dynamic> json) => GoogleSearch(
  excludeDomains: (json['exclude_domains'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  timeRangeFilter: json['time_range_filter'] == null
      ? null
      : Interval.fromJson(json['time_range_filter'] as Map<String, dynamic>),
  blockingConfidence: json['blocking_confidence'] as String?,
  searchTypes: json['search_types'] == null
      ? null
      : SearchTypes.fromJson(json['search_types'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GoogleSearchToJson(GoogleSearch instance) =>
    <String, dynamic>{
      'exclude_domains': ?instance.excludeDomains,
      'time_range_filter': ?instance.timeRangeFilter?.toJson(),
      'blocking_confidence': ?instance.blockingConfidence,
      'search_types': ?instance.searchTypes?.toJson(),
    };

DynamicRetrievalConfig _$DynamicRetrievalConfigFromJson(
  Map<String, dynamic> json,
) => DynamicRetrievalConfig(
  dynamicThreshold: (json['dynamic_threshold'] as num?)?.toDouble(),
  mode: json['mode'] as String?,
);

Map<String, dynamic> _$DynamicRetrievalConfigToJson(
  DynamicRetrievalConfig instance,
) => <String, dynamic>{
  'dynamic_threshold': ?instance.dynamicThreshold,
  'mode': ?instance.mode,
};

GoogleSearchRetrieval _$GoogleSearchRetrievalFromJson(
  Map<String, dynamic> json,
) => GoogleSearchRetrieval(
  dynamicRetrievalConfig: json['dynamic_retrieval_config'] == null
      ? null
      : DynamicRetrievalConfig.fromJson(
          json['dynamic_retrieval_config'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GoogleSearchRetrievalToJson(
  GoogleSearchRetrieval instance,
) => <String, dynamic>{
  'dynamic_retrieval_config': ?instance.dynamicRetrievalConfig,
};

AuthConfig _$AuthConfigFromJson(Map<String, dynamic> json) => AuthConfig(
  apiKey: json['api_key'] as String?,
  authType: json['auth_type'] as String?,
);

Map<String, dynamic> _$AuthConfigToJson(AuthConfig instance) =>
    <String, dynamic>{
      'api_key': ?instance.apiKey,
      'auth_type': ?instance.authType,
    };

GoogleMaps _$GoogleMapsFromJson(Map<String, dynamic> json) => GoogleMaps(
  authConfig: json['auth_config'] == null
      ? null
      : AuthConfig.fromJson(json['auth_config'] as Map<String, dynamic>),
  enableWidget: json['enable_widget'] as bool?,
  groundingTypes: (json['grounding_types'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$GoogleMapsToJson(GoogleMaps instance) =>
    <String, dynamic>{
      'auth_config': ?instance.authConfig?.toJson(),
      'enable_widget': ?instance.enableWidget,
      'grounding_types': ?instance.groundingTypes,
    };

StreamableHttpTransport _$StreamableHttpTransportFromJson(
  Map<String, dynamic> json,
) => StreamableHttpTransport(
  url: json['url'] as String?,
  headers: (json['headers'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
  timeout: json['timeout'] as String?,
  sseReadTimeout: json['sse_read_timeout'] as String?,
  terminateOnClose: json['terminate_on_close'] as bool?,
);

Map<String, dynamic> _$StreamableHttpTransportToJson(
  StreamableHttpTransport instance,
) => <String, dynamic>{
  'url': ?instance.url,
  'headers': ?instance.headers,
  'timeout': ?instance.timeout,
  'sse_read_timeout': ?instance.sseReadTimeout,
  'terminate_on_close': ?instance.terminateOnClose,
};

McpServer _$McpServerFromJson(Map<String, dynamic> json) => McpServer(
  name: json['name'] as String?,
  streamableHttpTransport: json['streamable_http_transport'] == null
      ? null
      : StreamableHttpTransport.fromJson(
          json['streamable_http_transport'] as Map<String, dynamic>,
        ),
  deferLoading: json['defer_loading'] as bool?,
);

Map<String, dynamic> _$McpServerToJson(McpServer instance) => <String, dynamic>{
  'name': ?instance.name,
  'streamable_http_transport': ?instance.streamableHttpTransport?.toJson(),
  'defer_loading': ?instance.deferLoading,
};

Tool _$ToolFromJson(Map<String, dynamic> json) => Tool(
  functionDeclarations: (json['function_declarations'] as List<dynamic>?)
      ?.map((e) => FunctionDeclaration.fromJson(e as Map<String, dynamic>))
      .toList(),
  googleSearch: json['google_search'] == null
      ? null
      : GoogleSearch.fromJson(json['google_search'] as Map<String, dynamic>),
  googleSearchRetrieval: json['google_search_retrieval'] == null
      ? null
      : GoogleSearchRetrieval.fromJson(
          json['google_search_retrieval'] as Map<String, dynamic>,
        ),
  codeExecution: json['code_execution'] as Map<String, dynamic>?,
  urlContext: json['url_context'] as Map<String, dynamic>?,
  googleMaps: _googleMapsFromJson(json['google_maps']),
  retrieval: json['retrieval'] as Map<String, dynamic>?,
  computerUse: _computerUseFromJson(json['computer_use']),
  fileSearch: json['file_search'] as Map<String, dynamic>?,
  enterpriseWebSearch: json['enterprise_web_search'] as Map<String, dynamic>?,
  mcpServers: (json['mcp_servers'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  exaAiSearch: json['exa_ai_search'] == null
      ? null
      : ToolExaAiSearch.fromJson(json['exa_ai_search'] as Map<String, dynamic>),
  parallelAiSearch: json['parallel_ai_search'] == null
      ? null
      : ToolParallelAiSearch.fromJson(
          json['parallel_ai_search'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ToolToJson(Tool instance) => <String, dynamic>{
  'function_declarations': ?instance.functionDeclarations,
  'google_search': ?instance.googleSearch,
  'google_search_retrieval': ?instance.googleSearchRetrieval,
  'code_execution': ?instance.codeExecution,
  'url_context': ?instance.urlContext,
  'google_maps': ?_googleMapsToJson(instance.googleMaps),
  'retrieval': ?instance.retrieval,
  'computer_use': ?_computerUseToJson(instance.computerUse),
  'file_search': ?instance.fileSearch,
  'enterprise_web_search': ?instance.enterpriseWebSearch,
  'mcp_servers': ?instance.mcpServers,
  'exa_ai_search': ?instance.exaAiSearch,
  'parallel_ai_search': ?instance.parallelAiSearch,
};

ToolParallelAiSearch _$ToolParallelAiSearchFromJson(
  Map<String, dynamic> json,
) => ToolParallelAiSearch(
  apiKey: json['api_key'] as String?,
  customConfigs: json['custom_configs'] as Map<String, dynamic>?,
  enableDataRetention: json['enable_data_retention'] as bool?,
  enableZeroDataRetention: json['enable_zero_data_retention'] as bool?,
);

Map<String, dynamic> _$ToolParallelAiSearchToJson(
  ToolParallelAiSearch instance,
) => <String, dynamic>{
  'api_key': ?instance.apiKey,
  'custom_configs': ?instance.customConfigs,
  'enable_data_retention': ?instance.enableDataRetention,
  'enable_zero_data_retention': ?instance.enableZeroDataRetention,
};

ToolExaAiSearch _$ToolExaAiSearchFromJson(Map<String, dynamic> json) =>
    ToolExaAiSearch(
      apiKey: json['api_key'] as String?,
      customConfigs: json['custom_configs'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ToolExaAiSearchToJson(ToolExaAiSearch instance) =>
    <String, dynamic>{
      'api_key': ?instance.apiKey,
      'custom_configs': ?instance.customConfigs,
    };

ComputerUse _$ComputerUseFromJson(Map<String, dynamic> json) => ComputerUse(
  environment: $enumDecodeNullable(_$EnvironmentEnumMap, json['environment']),
  excludedPredefinedFunctions:
      (json['excluded_predefined_functions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
  enablePromptInjectionDetection:
      json['enable_prompt_injection_detection'] as bool?,
  disabledSafetyPolicies: (json['disabled_safety_policies'] as List<dynamic>?)
      ?.map((e) => $enumDecode(_$SafetyPolicyEnumMap, e))
      .toList(),
);

Map<String, dynamic> _$ComputerUseToJson(
  ComputerUse instance,
) => <String, dynamic>{
  'environment': ?_$EnvironmentEnumMap[instance.environment],
  'excluded_predefined_functions': ?instance.excludedPredefinedFunctions,
  'enable_prompt_injection_detection': ?instance.enablePromptInjectionDetection,
  'disabled_safety_policies': ?instance.disabledSafetyPolicies
      ?.map((e) => _$SafetyPolicyEnumMap[e]!)
      .toList(),
};

const _$EnvironmentEnumMap = {
  Environment.ENVIRONMENT_UNSPECIFIED: 'ENVIRONMENT_UNSPECIFIED',
  Environment.ENVIRONMENT_BROWSER: 'ENVIRONMENT_BROWSER',
  Environment.ENVIRONMENT_MOBILE: 'ENVIRONMENT_MOBILE',
  Environment.ENVIRONMENT_DESKTOP: 'ENVIRONMENT_DESKTOP',
};

const _$SafetyPolicyEnumMap = {
  SafetyPolicy.SAFETY_POLICY_UNSPECIFIED: 'SAFETY_POLICY_UNSPECIFIED',
  SafetyPolicy.FINANCIAL_TRANSACTIONS: 'FINANCIAL_TRANSACTIONS',
  SafetyPolicy.SENSITIVE_DATA_MODIFICATION: 'SENSITIVE_DATA_MODIFICATION',
  SafetyPolicy.COMMUNICATION_TOOL: 'COMMUNICATION_TOOL',
  SafetyPolicy.ACCOUNT_CREATION: 'ACCOUNT_CREATION',
  SafetyPolicy.DATA_MODIFICATION: 'DATA_MODIFICATION',
  SafetyPolicy.USER_CONSENT_MANAGEMENT: 'USER_CONSENT_MANAGEMENT',
  SafetyPolicy.LEGAL_TERMS_AND_AGREEMENTS: 'LEGAL_TERMS_AND_AGREEMENTS',
};

ActivityStart _$ActivityStartFromJson(Map<String, dynamic> json) =>
    ActivityStart();

Map<String, dynamic> _$ActivityStartToJson(ActivityStart instance) =>
    <String, dynamic>{};

ActivityEnd _$ActivityEndFromJson(Map<String, dynamic> json) => ActivityEnd();

Map<String, dynamic> _$ActivityEndToJson(ActivityEnd instance) =>
    <String, dynamic>{};

LiveClientMessage _$LiveClientMessageFromJson(Map<String, dynamic> json) =>
    LiveClientMessage(
      setup: json['setup'] == null
          ? null
          : LiveClientSetup.fromJson(json['setup'] as Map<String, dynamic>),
      clientContent: json['clientContent'] == null
          ? null
          : LiveClientContent.fromJson(
              json['clientContent'] as Map<String, dynamic>,
            ),
      realtimeInput: json['realtimeInput'] == null
          ? null
          : LiveClientRealtimeInput.fromJson(
              json['realtimeInput'] as Map<String, dynamic>,
            ),
      toolResponse: json['toolResponse'] == null
          ? null
          : LiveClientToolResponse.fromJson(
              json['toolResponse'] as Map<String, dynamic>,
            ),
      contextUpdate: json['contextUpdate'] == null
          ? null
          : LiveClientContextUpdate.fromJson(
              json['contextUpdate'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$LiveClientMessageToJson(LiveClientMessage instance) =>
    <String, dynamic>{
      'setup': ?instance.setup,
      'clientContent': ?instance.clientContent,
      'realtimeInput': ?instance.realtimeInput,
      'toolResponse': ?instance.toolResponse,
      'contextUpdate': ?instance.contextUpdate,
    };

LiveServerSetupComplete _$LiveServerSetupCompleteFromJson(
  Map<String, dynamic> json,
) => LiveServerSetupComplete(
  sessionId: json['sessionId'] as String?,
  voiceConsentSignature: json['voiceConsentSignature'] == null
      ? null
      : VoiceConsentSignature.fromJson(
          json['voiceConsentSignature'] as Map<String, dynamic>,
        ),
);

WordInfo _$WordInfoFromJson(Map<String, dynamic> json) => WordInfo(
  word: json['word'] as String?,
  startOffset: json['startOffset'] as String?,
  endOffset: json['endOffset'] as String?,
  languageCode: json['languageCode'] as String?,
);

Transcription _$TranscriptionFromJson(Map<String, dynamic> json) =>
    Transcription(
      text: json['text'] as String?,
      finished: json['finished'] as bool?,
      languageCode: json['languageCode'] as String?,
      speakerLabel: json['speakerLabel'] as String?,
      words: (json['words'] as List<dynamic>?)
          ?.map((e) => WordInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      startOffset: json['startOffset'] as String?,
      endOffset: json['endOffset'] as String?,
    );

ExecutableCode _$ExecutableCodeFromJson(Map<String, dynamic> json) =>
    ExecutableCode(
      language: json['language'] as String?,
      code: json['code'] as String?,
      id: json['id'] as String?,
    );

Map<String, dynamic> _$ExecutableCodeToJson(ExecutableCode instance) =>
    <String, dynamic>{
      'language': ?instance.language,
      'code': ?instance.code,
      'id': ?instance.id,
    };

CodeExecutionResult _$CodeExecutionResultFromJson(Map<String, dynamic> json) =>
    CodeExecutionResult(
      outcome: json['outcome'] as String?,
      output: json['output'] as String?,
      content: (json['content'] as List<dynamic>?)
          ?.map((e) => Content.fromJson(e as Map<String, dynamic>))
          .toList(),
      isError: json['isError'] as bool?,
      signature: json['signature'] as String?,
      id: json['id'] as String?,
    );

Map<String, dynamic> _$CodeExecutionResultToJson(
  CodeExecutionResult instance,
) => <String, dynamic>{
  'outcome': ?instance.outcome,
  'output': ?instance.output,
  'content': ?instance.content?.map((e) => e.toJson()).toList(),
  'isError': ?instance.isError,
  'signature': ?instance.signature,
  'id': ?instance.id,
};

LiveServerContent _$LiveServerContentFromJson(Map<String, dynamic> json) =>
    LiveServerContent(
      modelTurn: json['modelTurn'] == null
          ? null
          : Content.fromJson(json['modelTurn'] as Map<String, dynamic>),
      turnComplete: json['turnComplete'] as bool?,
      interrupted: json['interrupted'] as bool?,
      groundingMetadata: json['groundingMetadata'] as Map<String, dynamic>?,
      inputTranscription: json['inputTranscription'] == null
          ? null
          : Transcription.fromJson(
              json['inputTranscription'] as Map<String, dynamic>,
            ),
      outputTranscription: json['outputTranscription'] == null
          ? null
          : Transcription.fromJson(
              json['outputTranscription'] as Map<String, dynamic>,
            ),
      generationComplete: json['generationComplete'] as bool?,
      urlContextMetadata: json['urlContextMetadata'] as Map<String, dynamic>?,
      turnCompleteReason: $enumDecodeNullable(
        _$TurnCompleteReasonEnumMap,
        json['turnCompleteReason'],
      ),
      waitingForInput: json['waitingForInput'] as bool?,
      interimInputTranscription: json['interimInputTranscription'] == null
          ? null
          : Transcription.fromJson(
              json['interimInputTranscription'] as Map<String, dynamic>,
            ),
      interactionStatus: $enumDecodeNullable(
        _$InteractionStatusEnumMap,
        json['interactionStatus'],
      ),
      continuationToken: json['continuationToken'] as String?,
      continuationIds: (json['continuationIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

const _$TurnCompleteReasonEnumMap = {
  TurnCompleteReason.TURN_COMPLETE_REASON_UNSPECIFIED:
      'TURN_COMPLETE_REASON_UNSPECIFIED',
  TurnCompleteReason.MALFORMED_FUNCTION_CALL: 'MALFORMED_FUNCTION_CALL',
  TurnCompleteReason.RESPONSE_REJECTED: 'RESPONSE_REJECTED',
  TurnCompleteReason.NEED_MORE_INPUT: 'NEED_MORE_INPUT',
  TurnCompleteReason.PROHIBITED_INPUT_CONTENT: 'PROHIBITED_INPUT_CONTENT',
  TurnCompleteReason.IMAGE_PROHIBITED_INPUT_CONTENT:
      'IMAGE_PROHIBITED_INPUT_CONTENT',
  TurnCompleteReason.INPUT_TEXT_CONTAIN_PROMINENT_PERSON_PROHIBITED:
      'INPUT_TEXT_CONTAIN_PROMINENT_PERSON_PROHIBITED',
  TurnCompleteReason.INPUT_IMAGE_CELEBRITY: 'INPUT_IMAGE_CELEBRITY',
  TurnCompleteReason.INPUT_IMAGE_PHOTO_REALISTIC_CHILD_PROHIBITED:
      'INPUT_IMAGE_PHOTO_REALISTIC_CHILD_PROHIBITED',
  TurnCompleteReason.INPUT_TEXT_NCII_PROHIBITED: 'INPUT_TEXT_NCII_PROHIBITED',
  TurnCompleteReason.INPUT_OTHER: 'INPUT_OTHER',
  TurnCompleteReason.INPUT_IP_PROHIBITED: 'INPUT_IP_PROHIBITED',
  TurnCompleteReason.BLOCKLIST: 'BLOCKLIST',
  TurnCompleteReason.UNSAFE_PROMPT_FOR_IMAGE_GENERATION:
      'UNSAFE_PROMPT_FOR_IMAGE_GENERATION',
  TurnCompleteReason.GENERATED_IMAGE_SAFETY: 'GENERATED_IMAGE_SAFETY',
  TurnCompleteReason.GENERATED_CONTENT_SAFETY: 'GENERATED_CONTENT_SAFETY',
  TurnCompleteReason.GENERATED_AUDIO_SAFETY: 'GENERATED_AUDIO_SAFETY',
  TurnCompleteReason.GENERATED_VIDEO_SAFETY: 'GENERATED_VIDEO_SAFETY',
  TurnCompleteReason.GENERATED_CONTENT_PROHIBITED:
      'GENERATED_CONTENT_PROHIBITED',
  TurnCompleteReason.GENERATED_CONTENT_BLOCKLIST: 'GENERATED_CONTENT_BLOCKLIST',
  TurnCompleteReason.GENERATED_IMAGE_PROHIBITED: 'GENERATED_IMAGE_PROHIBITED',
  TurnCompleteReason.GENERATED_IMAGE_CELEBRITY: 'GENERATED_IMAGE_CELEBRITY',
  TurnCompleteReason.GENERATED_IMAGE_PROMINENT_PEOPLE_DETECTED_BY_REWRITER:
      'GENERATED_IMAGE_PROMINENT_PEOPLE_DETECTED_BY_REWRITER',
  TurnCompleteReason.GENERATED_IMAGE_IDENTIFIABLE_PEOPLE:
      'GENERATED_IMAGE_IDENTIFIABLE_PEOPLE',
  TurnCompleteReason.GENERATED_IMAGE_MINORS: 'GENERATED_IMAGE_MINORS',
  TurnCompleteReason.OUTPUT_IMAGE_IP_PROHIBITED: 'OUTPUT_IMAGE_IP_PROHIBITED',
  TurnCompleteReason.GENERATED_OTHER: 'GENERATED_OTHER',
  TurnCompleteReason.MAX_REGENERATION_REACHED: 'MAX_REGENERATION_REACHED',
  TurnCompleteReason.TOO_MANY_TOOL_CALLS: 'TOO_MANY_TOOL_CALLS',
};

const _$InteractionStatusEnumMap = {
  InteractionStatus.INTERACTION_STATUS_UNSPECIFIED:
      'INTERACTION_STATUS_UNSPECIFIED',
  InteractionStatus.IN_PROGRESS: 'IN_PROGRESS',
  InteractionStatus.REQUIRES_ACTION: 'REQUIRES_ACTION',
  InteractionStatus.REQUIRES_CONTINUATION: 'REQUIRES_CONTINUATION',
  InteractionStatus.IDLE: 'IDLE',
};

LiveServerToolCall _$LiveServerToolCallFromJson(Map<String, dynamic> json) =>
    LiveServerToolCall(
      functionCalls: (json['functionCalls'] as List<dynamic>?)
          ?.map((e) => FunctionCall.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

LiveServerToolCallCancellation _$LiveServerToolCallCancellationFromJson(
  Map<String, dynamic> json,
) => LiveServerToolCallCancellation(
  ids: (json['ids'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

LiveServerGoAway _$LiveServerGoAwayFromJson(Map<String, dynamic> json) =>
    LiveServerGoAway(
      timeLeft: json['timeLeft'] as String?,
      reason: json['reason'] as String?,
    );

LiveServerSessionResumptionUpdate _$LiveServerSessionResumptionUpdateFromJson(
  Map<String, dynamic> json,
) => LiveServerSessionResumptionUpdate(
  newHandle: json['newHandle'] as String?,
  resumable: json['resumable'] as bool?,
  lastConsumedClientMessageIndex:
      json['lastConsumedClientMessageIndex'] as String?,
);

VoiceActivityDetectionSignal _$VoiceActivityDetectionSignalFromJson(
  Map<String, dynamic> json,
) => VoiceActivityDetectionSignal(
  vadSignalType: $enumDecodeNullable(
    _$VadSignalTypeEnumMap,
    json['vadSignalType'],
  ),
);

const _$VadSignalTypeEnumMap = {
  VadSignalType.VAD_SIGNAL_TYPE_UNSPECIFIED: 'VAD_SIGNAL_TYPE_UNSPECIFIED',
  VadSignalType.VAD_SIGNAL_TYPE_SOS: 'VAD_SIGNAL_TYPE_SOS',
  VadSignalType.VAD_SIGNAL_TYPE_EOS: 'VAD_SIGNAL_TYPE_EOS',
};

VoiceActivity _$VoiceActivityFromJson(Map<String, dynamic> json) =>
    VoiceActivity(
      voiceActivityType: $enumDecodeNullable(
        _$VoiceActivityTypeEnumMap,
        json['voiceActivityType'],
      ),
      audioOffset: json['audioOffset'] as String?,
    );

const _$VoiceActivityTypeEnumMap = {
  VoiceActivityType.TYPE_UNSPECIFIED: 'TYPE_UNSPECIFIED',
  VoiceActivityType.ACTIVITY_START: 'ACTIVITY_START',
  VoiceActivityType.ACTIVITY_END: 'ACTIVITY_END',
};

ModalityTokenCount _$ModalityTokenCountFromJson(Map<String, dynamic> json) =>
    ModalityTokenCount(
      modality: $enumDecodeNullable(_$MediaModalityEnumMap, json['modality']),
      tokenCount: (json['tokenCount'] as num?)?.toInt(),
    );

const _$MediaModalityEnumMap = {
  MediaModality.MODALITY_UNSPECIFIED: 'MODALITY_UNSPECIFIED',
  MediaModality.TEXT: 'TEXT',
  MediaModality.IMAGE: 'IMAGE',
  MediaModality.VIDEO: 'VIDEO',
  MediaModality.AUDIO: 'AUDIO',
  MediaModality.DOCUMENT: 'DOCUMENT',
};

UsageMetadata _$UsageMetadataFromJson(
  Map<String, dynamic> json,
) => UsageMetadata(
  initialPromptTokenCount: (json['initialPromptTokenCount'] as num?)?.toInt(),
  promptTokenCount: (json['promptTokenCount'] as num?)?.toInt(),
  cachedContentTokenCount: (json['cachedContentTokenCount'] as num?)?.toInt(),
  responseTokenCount: (json['responseTokenCount'] as num?)?.toInt(),
  toolUsePromptTokenCount: (json['toolUsePromptTokenCount'] as num?)?.toInt(),
  thoughtsTokenCount: (json['thoughtsTokenCount'] as num?)?.toInt(),
  totalTokenCount: (json['totalTokenCount'] as num?)?.toInt(),
  promptTokensDetails: (json['promptTokensDetails'] as List<dynamic>?)
      ?.map((e) => ModalityTokenCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  cacheTokensDetails: (json['cacheTokensDetails'] as List<dynamic>?)
      ?.map((e) => ModalityTokenCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  responseTokensDetails: (json['responseTokensDetails'] as List<dynamic>?)
      ?.map((e) => ModalityTokenCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  toolUsePromptTokensDetails:
      (json['toolUsePromptTokensDetails'] as List<dynamic>?)
          ?.map((e) => ModalityTokenCount.fromJson(e as Map<String, dynamic>))
          .toList(),
  trafficType: $enumDecodeNullable(_$TrafficTypeEnumMap, json['trafficType']),
  serviceTier: $enumDecodeNullable(_$ServiceTierEnumMap, json['serviceTier']),
);

const _$TrafficTypeEnumMap = {
  TrafficType.TRAFFIC_TYPE_UNSPECIFIED: 'TRAFFIC_TYPE_UNSPECIFIED',
  TrafficType.ON_DEMAND: 'ON_DEMAND',
  TrafficType.ON_DEMAND_PRIORITY: 'ON_DEMAND_PRIORITY',
  TrafficType.ON_DEMAND_FLEX: 'ON_DEMAND_FLEX',
  TrafficType.ON_DEMAND_OFFPEAK: 'ON_DEMAND_OFFPEAK',
  TrafficType.PROVISIONED_THROUGHPUT: 'PROVISIONED_THROUGHPUT',
};

const _$ServiceTierEnumMap = {
  ServiceTier.UNSPECIFIED: 'unspecified',
  ServiceTier.FLEX: 'flex',
  ServiceTier.STANDARD: 'standard',
  ServiceTier.PRIORITY: 'priority',
  ServiceTier.DEFERRED: 'deferred',
};

LiveServerError _$LiveServerErrorFromJson(Map<String, dynamic> json) =>
    LiveServerError(
      code: (json['code'] as num?)?.toInt(),
      message: json['message'] as String?,
      status: json['status'] as String?,
    );

LiveServerMessage _$LiveServerMessageFromJson(
  Map<String, dynamic> json,
) => LiveServerMessage(
  setupComplete: json['setupComplete'] == null
      ? null
      : LiveServerSetupComplete.fromJson(
          json['setupComplete'] as Map<String, dynamic>,
        ),
  serverContent: json['serverContent'] == null
      ? null
      : LiveServerContent.fromJson(
          json['serverContent'] as Map<String, dynamic>,
        ),
  usageMetadata: json['usageMetadata'] == null
      ? null
      : UsageMetadata.fromJson(json['usageMetadata'] as Map<String, dynamic>),
  toolCall: json['toolCall'] == null
      ? null
      : LiveServerToolCall.fromJson(json['toolCall'] as Map<String, dynamic>),
  toolCallCancellation: json['toolCallCancellation'] == null
      ? null
      : LiveServerToolCallCancellation.fromJson(
          json['toolCallCancellation'] as Map<String, dynamic>,
        ),
  goAway: json['goAway'] == null
      ? null
      : LiveServerGoAway.fromJson(json['goAway'] as Map<String, dynamic>),
  sessionResumptionUpdate: json['sessionResumptionUpdate'] == null
      ? null
      : LiveServerSessionResumptionUpdate.fromJson(
          json['sessionResumptionUpdate'] as Map<String, dynamic>,
        ),
  voiceActivityDetectionSignal: json['voiceActivityDetectionSignal'] == null
      ? null
      : VoiceActivityDetectionSignal.fromJson(
          json['voiceActivityDetectionSignal'] as Map<String, dynamic>,
        ),
  voiceActivity: json['voiceActivity'] == null
      ? null
      : VoiceActivity.fromJson(json['voiceActivity'] as Map<String, dynamic>),
  error: json['error'] == null
      ? null
      : LiveServerError.fromJson(json['error'] as Map<String, dynamic>),
);

AuthToken _$AuthTokenFromJson(Map<String, dynamic> json) => AuthToken(
  name: json['name'] as String?,
  expireTime: json['expire_time'] as String?,
  newSessionExpireTime: json['new_session_expire_time'] as String?,
  uses: (json['uses'] as num?)?.toInt(),
);

Map<String, dynamic> _$AuthTokenToJson(AuthToken instance) => <String, dynamic>{
  'name': ?instance.name,
  'expire_time': ?instance.expireTime,
  'new_session_expire_time': ?instance.newSessionExpireTime,
  'uses': ?instance.uses,
};

LiveConnectConstraints _$LiveConnectConstraintsFromJson(
  Map<String, dynamic> json,
) => LiveConnectConstraints(
  model: json['model'] as String?,
  config: json['config'],
  systemInstruction: json['system_instruction'] == null
      ? null
      : Content.fromJson(json['system_instruction'] as Map<String, dynamic>),
  tools: (json['tools'] as List<dynamic>?)
      ?.map((e) => Tool.fromJson(e as Map<String, dynamic>))
      .toList(),
  realtimeInputConfig: json['realtime_input_config'] == null
      ? null
      : RealtimeInputConfig.fromJson(
          json['realtime_input_config'] as Map<String, dynamic>,
        ),
  sessionResumption: json['session_resumption'] == null
      ? null
      : SessionResumptionConfig.fromJson(
          json['session_resumption'] as Map<String, dynamic>,
        ),
  contextWindowCompression: json['context_window_compression'] == null
      ? null
      : ContextWindowCompressionConfig.fromJson(
          json['context_window_compression'] as Map<String, dynamic>,
        ),
  inputAudioTranscription: json['input_audio_transcription'] == null
      ? null
      : AudioTranscriptionConfig.fromJson(
          json['input_audio_transcription'] as Map<String, dynamic>,
        ),
  outputAudioTranscription: json['output_audio_transcription'] == null
      ? null
      : AudioTranscriptionConfig.fromJson(
          json['output_audio_transcription'] as Map<String, dynamic>,
        ),
  proactivity: json['proactivity'] == null
      ? null
      : ProactivityConfig.fromJson(json['proactivity'] as Map<String, dynamic>),
  avatarConfig: json['avatar_config'] == null
      ? null
      : AvatarConfig.fromJson(json['avatar_config'] as Map<String, dynamic>),
  safetySettings: (json['safety_settings'] as List<dynamic>?)
      ?.map((e) => SafetySetting.fromJson(e as Map<String, dynamic>))
      .toList(),
  historyConfig: json['history_config'] == null
      ? null
      : HistoryConfig.fromJson(json['history_config'] as Map<String, dynamic>),
  translationConfig: json['translation_config'] == null
      ? null
      : TranslationConfig.fromJson(
          json['translation_config'] as Map<String, dynamic>,
        ),
  labels: (json['labels'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
);

Map<String, dynamic> _$LiveConnectConstraintsToJson(
  LiveConnectConstraints instance,
) => <String, dynamic>{
  'model': ?instance.model,
  'config': ?instance.config,
  'system_instruction': ?instance.systemInstruction,
  'tools': ?instance.tools,
  'realtime_input_config': ?instance.realtimeInputConfig,
  'session_resumption': ?instance.sessionResumption,
  'context_window_compression': ?instance.contextWindowCompression,
  'input_audio_transcription': ?instance.inputAudioTranscription,
  'output_audio_transcription': ?instance.outputAudioTranscription,
  'proactivity': ?instance.proactivity,
  'avatar_config': ?instance.avatarConfig,
  'safety_settings': ?instance.safetySettings,
  'history_config': ?instance.historyConfig,
  'translation_config': ?instance.translationConfig,
  'labels': ?instance.labels,
};

CreateAuthTokenConfig _$CreateAuthTokenConfigFromJson(
  Map<String, dynamic> json,
) => CreateAuthTokenConfig(
  expireTime: json['expire_time'] as String?,
  newSessionExpireTime: json['new_session_expire_time'] as String?,
  uses: (json['uses'] as num?)?.toInt(),
  liveConnectConstraints: json['live_connect_constraints'] == null
      ? null
      : LiveConnectConstraints.fromJson(
          json['live_connect_constraints'] as Map<String, dynamic>,
        ),
  lockAdditionalFields: (json['lock_additional_fields'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  httpOptions: json['http_options'] == null
      ? null
      : HttpOptions.fromJson(json['http_options'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreateAuthTokenConfigToJson(
  CreateAuthTokenConfig instance,
) => <String, dynamic>{
  'expire_time': ?instance.expireTime,
  'new_session_expire_time': ?instance.newSessionExpireTime,
  'uses': ?instance.uses,
  'live_connect_constraints': ?instance.liveConnectConstraints,
  'lock_additional_fields': ?instance.lockAdditionalFields,
  'http_options': ?instance.httpOptions,
};

WeightedPrompt _$WeightedPromptFromJson(Map<String, dynamic> json) =>
    WeightedPrompt(
      text: json['text'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$WeightedPromptToJson(WeightedPrompt instance) =>
    <String, dynamic>{'text': ?instance.text, 'weight': ?instance.weight};

LiveMusicGenerationConfig _$LiveMusicGenerationConfigFromJson(
  Map<String, dynamic> json,
) => LiveMusicGenerationConfig(
  temperature: (json['temperature'] as num?)?.toDouble(),
  topK: (json['topK'] as num?)?.toInt(),
  seed: (json['seed'] as num?)?.toInt(),
  guidance: (json['guidance'] as num?)?.toDouble(),
  bpm: (json['bpm'] as num?)?.toInt(),
  density: (json['density'] as num?)?.toDouble(),
  brightness: (json['brightness'] as num?)?.toDouble(),
  scale: $enumDecodeNullable(_$ScaleEnumMap, json['scale']),
  muteBass: json['muteBass'] as bool?,
  muteDrums: json['muteDrums'] as bool?,
  onlyBassAndDrums: json['onlyBassAndDrums'] as bool?,
  musicGenerationMode: $enumDecodeNullable(
    _$MusicGenerationModeEnumMap,
    json['musicGenerationMode'],
  ),
);

Map<String, dynamic> _$LiveMusicGenerationConfigToJson(
  LiveMusicGenerationConfig instance,
) => <String, dynamic>{
  'temperature': ?instance.temperature,
  'topK': ?instance.topK,
  'seed': ?instance.seed,
  'guidance': ?instance.guidance,
  'bpm': ?instance.bpm,
  'density': ?instance.density,
  'brightness': ?instance.brightness,
  'scale': ?_$ScaleEnumMap[instance.scale],
  'muteBass': ?instance.muteBass,
  'muteDrums': ?instance.muteDrums,
  'onlyBassAndDrums': ?instance.onlyBassAndDrums,
  'musicGenerationMode':
      ?_$MusicGenerationModeEnumMap[instance.musicGenerationMode],
};

const _$ScaleEnumMap = {
  Scale.SCALE_UNSPECIFIED: 'SCALE_UNSPECIFIED',
  Scale.C_MAJOR_A_MINOR: 'C_MAJOR_A_MINOR',
  Scale.D_FLAT_MAJOR_B_FLAT_MINOR: 'D_FLAT_MAJOR_B_FLAT_MINOR',
  Scale.D_MAJOR_B_MINOR: 'D_MAJOR_B_MINOR',
  Scale.E_FLAT_MAJOR_C_MINOR: 'E_FLAT_MAJOR_C_MINOR',
  Scale.E_MAJOR_D_FLAT_MINOR: 'E_MAJOR_D_FLAT_MINOR',
  Scale.F_MAJOR_D_MINOR: 'F_MAJOR_D_MINOR',
  Scale.G_FLAT_MAJOR_E_FLAT_MINOR: 'G_FLAT_MAJOR_E_FLAT_MINOR',
  Scale.G_MAJOR_E_MINOR: 'G_MAJOR_E_MINOR',
  Scale.A_FLAT_MAJOR_F_MINOR: 'A_FLAT_MAJOR_F_MINOR',
  Scale.A_MAJOR_G_FLAT_MINOR: 'A_MAJOR_G_FLAT_MINOR',
  Scale.B_FLAT_MAJOR_G_MINOR: 'B_FLAT_MAJOR_G_MINOR',
  Scale.B_MAJOR_A_FLAT_MINOR: 'B_MAJOR_A_FLAT_MINOR',
};

const _$MusicGenerationModeEnumMap = {
  MusicGenerationMode.MUSIC_GENERATION_MODE_UNSPECIFIED:
      'MUSIC_GENERATION_MODE_UNSPECIFIED',
  MusicGenerationMode.QUALITY: 'QUALITY',
  MusicGenerationMode.DIVERSITY: 'DIVERSITY',
  MusicGenerationMode.VOCALIZATION: 'VOCALIZATION',
};

LiveMusicClientSetup _$LiveMusicClientSetupFromJson(
  Map<String, dynamic> json,
) => LiveMusicClientSetup(model: json['model'] as String?);

Map<String, dynamic> _$LiveMusicClientSetupToJson(
  LiveMusicClientSetup instance,
) => <String, dynamic>{'model': ?instance.model};

LiveMusicClientContent _$LiveMusicClientContentFromJson(
  Map<String, dynamic> json,
) => LiveMusicClientContent(
  weightedPrompts: (json['weightedPrompts'] as List<dynamic>?)
      ?.map((e) => WeightedPrompt.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LiveMusicClientContentToJson(
  LiveMusicClientContent instance,
) => <String, dynamic>{'weightedPrompts': ?instance.weightedPrompts};

LiveMusicClientMessage _$LiveMusicClientMessageFromJson(
  Map<String, dynamic> json,
) => LiveMusicClientMessage(
  setup: json['setup'] == null
      ? null
      : LiveMusicClientSetup.fromJson(json['setup'] as Map<String, dynamic>),
  clientContent: json['clientContent'] == null
      ? null
      : LiveMusicClientContent.fromJson(
          json['clientContent'] as Map<String, dynamic>,
        ),
  musicGenerationConfig: json['musicGenerationConfig'] == null
      ? null
      : LiveMusicGenerationConfig.fromJson(
          json['musicGenerationConfig'] as Map<String, dynamic>,
        ),
  playbackControl: $enumDecodeNullable(
    _$LiveMusicPlaybackControlEnumMap,
    json['playbackControl'],
  ),
);

Map<String, dynamic> _$LiveMusicClientMessageToJson(
  LiveMusicClientMessage instance,
) => <String, dynamic>{
  'setup': ?instance.setup,
  'clientContent': ?instance.clientContent,
  'musicGenerationConfig': ?instance.musicGenerationConfig,
  'playbackControl':
      ?_$LiveMusicPlaybackControlEnumMap[instance.playbackControl],
};

const _$LiveMusicPlaybackControlEnumMap = {
  LiveMusicPlaybackControl.PLAYBACK_CONTROL_UNSPECIFIED:
      'PLAYBACK_CONTROL_UNSPECIFIED',
  LiveMusicPlaybackControl.PLAY: 'PLAY',
  LiveMusicPlaybackControl.PAUSE: 'PAUSE',
  LiveMusicPlaybackControl.STOP: 'STOP',
  LiveMusicPlaybackControl.RESET_CONTEXT: 'RESET_CONTEXT',
};

LiveMusicServerSetupComplete _$LiveMusicServerSetupCompleteFromJson(
  Map<String, dynamic> json,
) => LiveMusicServerSetupComplete();

Map<String, dynamic> _$LiveMusicServerSetupCompleteToJson(
  LiveMusicServerSetupComplete instance,
) => <String, dynamic>{};

LiveMusicSourceMetadata _$LiveMusicSourceMetadataFromJson(
  Map<String, dynamic> json,
) => LiveMusicSourceMetadata(
  clientContent: json['clientContent'] == null
      ? null
      : LiveMusicClientContent.fromJson(
          json['clientContent'] as Map<String, dynamic>,
        ),
  musicGenerationConfig: json['musicGenerationConfig'] == null
      ? null
      : LiveMusicGenerationConfig.fromJson(
          json['musicGenerationConfig'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$LiveMusicSourceMetadataToJson(
  LiveMusicSourceMetadata instance,
) => <String, dynamic>{
  'clientContent': ?instance.clientContent,
  'musicGenerationConfig': ?instance.musicGenerationConfig,
};

AudioChunk _$AudioChunkFromJson(Map<String, dynamic> json) => AudioChunk(
  data: json['data'] as String?,
  mimeType: json['mimeType'] as String?,
  sourceMetadata: json['sourceMetadata'] == null
      ? null
      : LiveMusicSourceMetadata.fromJson(
          json['sourceMetadata'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$AudioChunkToJson(AudioChunk instance) =>
    <String, dynamic>{
      'data': ?instance.data,
      'mimeType': ?instance.mimeType,
      'sourceMetadata': ?instance.sourceMetadata,
    };

LiveMusicServerContent _$LiveMusicServerContentFromJson(
  Map<String, dynamic> json,
) => LiveMusicServerContent(
  audioChunks: (json['audioChunks'] as List<dynamic>?)
      ?.map((e) => AudioChunk.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$LiveMusicServerContentToJson(
  LiveMusicServerContent instance,
) => <String, dynamic>{'audioChunks': ?instance.audioChunks};

LiveMusicFilteredPrompt _$LiveMusicFilteredPromptFromJson(
  Map<String, dynamic> json,
) => LiveMusicFilteredPrompt(
  text: json['text'] as String?,
  filteredReason: json['filteredReason'] as String?,
);

Map<String, dynamic> _$LiveMusicFilteredPromptToJson(
  LiveMusicFilteredPrompt instance,
) => <String, dynamic>{
  'text': ?instance.text,
  'filteredReason': ?instance.filteredReason,
};

LiveMusicServerMessage _$LiveMusicServerMessageFromJson(
  Map<String, dynamic> json,
) => LiveMusicServerMessage(
  setupComplete: json['setupComplete'] == null
      ? null
      : LiveMusicServerSetupComplete.fromJson(
          json['setupComplete'] as Map<String, dynamic>,
        ),
  serverContent: json['serverContent'] == null
      ? null
      : LiveMusicServerContent.fromJson(
          json['serverContent'] as Map<String, dynamic>,
        ),
  filteredPrompt: json['filteredPrompt'] == null
      ? null
      : LiveMusicFilteredPrompt.fromJson(
          json['filteredPrompt'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$LiveMusicServerMessageToJson(
  LiveMusicServerMessage instance,
) => <String, dynamic>{
  'setupComplete': ?instance.setupComplete,
  'serverContent': ?instance.serverContent,
  'filteredPrompt': ?instance.filteredPrompt,
};
