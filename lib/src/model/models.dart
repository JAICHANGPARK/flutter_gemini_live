// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

part 'models/model_ids.dart';
part 'models/enums.dart';
part 'models/content.dart';
part 'models/voice.dart';
part 'models/config.dart';
part 'models/tools.dart';
part 'models/client_content.dart';
part 'models/server_content.dart';
part 'models/parameters.dart';
part 'models/auth_token.dart';
part 'models/decisions.dart';
part 'models/interactions.dart';
part 'models/live_interactions.dart';
part 'models/music.dart';

Object? _computerUseFromJson(Object? json) => json;

Object? _computerUseToJson(Object? value) {
  if (value is ComputerUse) {
    return value.toJson();
  }
  return value;
}

Object? _googleMapsFromJson(Object? json) {
  if (json is Map<String, dynamic>) {
    return GoogleMaps.fromJson(json);
  }
  return json;
}

Object? _googleMapsToJson(Object? value) {
  if (value is GoogleMaps) {
    return value.toJson();
  }
  return value;
}

/// Returns a shallow copy of [json] with any missing target keys populated
/// from their alias keys in [aliasToTarget] (`{sourceKey: targetKey}`).
///
/// Returns [json] directly when no alias keys need to be copied.
Map<String, dynamic> _normalizeJsonKeyAliases(
  Map<String, dynamic> json,
  Map<String, String> aliasToTarget,
) {
  Map<String, dynamic>? normalized;
  for (final entry in aliasToTarget.entries) {
    final sourceKey = entry.key;
    final targetKey = entry.value;
    if (!json.containsKey(targetKey) && json.containsKey(sourceKey)) {
      normalized ??= Map<String, dynamic>.of(json);
      normalized[targetKey] = json[sourceKey];
    }
  }
  return normalized ?? json;
}

/// Recursively normalizes typed media/tool objects (`ImageContent`,
/// `DocumentContent`, `AudioContent`, `VideoContent`, `Tool`), lists, and
/// maps into JSON-serializable payloads.
///
/// When [encodeBinaryDataField] is `true`, raw binary values (`List<int>` or
/// `TypedData`) stored under a `'data'` map key are base64-encoded via
/// [encodeBase64FileInput].
Object? _normalizeWirePayload(
  Object? value, {
  bool encodeBinaryDataField = false,
}) {
  if (value is ImageContent) return value.toJson();
  if (value is DocumentContent) return value.toJson();
  if (value is AudioContent) return value.toJson();
  if (value is VideoContent) return value.toJson();
  if (value is Tool) return value.toJson();
  if (value is List) {
    return value
        .map(
          (e) => e == null
              ? null
              : _normalizeWirePayload(
                  e,
                  encodeBinaryDataField: encodeBinaryDataField,
                ),
        )
        .toList();
  }
  if (value is Map) {
    final result = <String, dynamic>{};
    value.forEach((key, entryValue) {
      final k = key.toString();
      if (encodeBinaryDataField &&
          k == 'data' &&
          (entryValue is List<int> || entryValue is TypedData)) {
        result[k] = encodeBase64FileInput(entryValue);
      } else {
        result[k] = _normalizeWirePayload(
          entryValue,
          encodeBinaryDataField: encodeBinaryDataField,
        );
      }
    });
    return result;
  }
  return value;
}
