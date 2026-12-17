// ignore_for_file: constant_identifier_names

part of '../models.dart';

// ============================================================================
// Interactions Static Media Processing Models
// ============================================================================

/// Content layer identifiers extractable from video inputs in static processing.
abstract final class VideoContentLayer {
  /// Sampled video frames (`'frames'`).
  static const String frames = 'frames';

  /// Extracted audio track (`'audio'`).
  static const String audio = 'audio';

  /// Extracted speech transcript (`'transcript'`).
  static const String transcript = 'transcript';
}

/// Video processing mode string constants for [VideoContent.processing].
abstract final class VideoContentProcessing {
  /// Fixed-rate static frame/audio extraction (`'static'`).
  static const String staticMode = 'static';

  /// Model-driven dynamic video navigation (`'agentic'`).
  static const String agentic = 'agentic';

  /// Server automatically selects `'static'` or `'agentic'` based on video
  /// duration (`'auto'`).
  static const String auto = 'auto';
}

/// Static video media processing options for the Interactions API.
class StaticMediaProcessing {
  /// Fixed discriminator (`'static'`).
  final String type;

  /// Optional content layers to extract (`'frames'`, `'audio'`, `'transcript'`).
  final List<String>? contentLayers;

  /// Optional segment start time relative to the video stream (e.g., `'10.5s'`).
  final String? startOffset;

  /// Optional segment end time relative to the video stream (e.g., `'30s'`).
  final String? endOffset;

  /// Optional frame-rate sampling density in frames per second.
  final double? fps;

  /// Creates [StaticMediaProcessing] options for video inputs.
  const StaticMediaProcessing({
    this.type = 'static',
    this.contentLayers,
    this.startOffset,
    this.endOffset,
    this.fps,
  });

  /// Creates [StaticMediaProcessing] from a JSON map.
  factory StaticMediaProcessing.fromJson(Map<String, dynamic> json) {
    final rawLayers = json['content_layers'] ?? json['contentLayers'];
    final rawFps = json['fps'];
    return StaticMediaProcessing(
      type: (json['type'] as String?) ?? 'static',
      contentLayers: rawLayers is List
          ? rawLayers.map((e) => e.toString()).toList()
          : null,
      startOffset: (json['start_offset'] ?? json['startOffset']) as String?,
      endOffset: (json['end_offset'] ?? json['endOffset']) as String?,
      fps: rawFps is num ? rawFps.toDouble() : null,
    );
  }

  /// Serializes this [StaticMediaProcessing] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (contentLayers != null) 'content_layers': contentLayers,
    if (startOffset != null) 'start_offset': startOffset,
    if (endOffset != null) 'end_offset': endOffset,
    if (fps != null) 'fps': fps,
  };
}

/// Static audio media processing options for the Interactions API.
class AudioStaticMediaProcessing {
  /// Fixed discriminator (`'static'`).
  final String type;

  /// Optional segment start time relative to the start of the audio stream
  /// (for example, `'10.5s'`).
  final String? startOffset;

  /// Optional segment end time relative to the start of the audio stream
  /// (for example, `'30s'`).
  final String? endOffset;

  /// Creates [AudioStaticMediaProcessing] options for audio inputs.
  const AudioStaticMediaProcessing({
    this.type = 'static',
    this.startOffset,
    this.endOffset,
  });

  /// Creates [AudioStaticMediaProcessing] from a JSON map.
  factory AudioStaticMediaProcessing.fromJson(Map<String, dynamic> json) =>
      AudioStaticMediaProcessing(
        type: (json['type'] as String?) ?? 'static',
        startOffset: (json['start_offset'] ?? json['startOffset']) as String?,
        endOffset: (json['end_offset'] ?? json['endOffset']) as String?,
      );

  /// Serializes this [AudioStaticMediaProcessing] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (startOffset != null) 'start_offset': startOffset,
    if (endOffset != null) 'end_offset': endOffset,
  };
}

/// Content layer identifiers extractable from paginated documents.
abstract final class PageContentLayer {
  /// Rendered page image layer (`'page_image'`).
  static const String pageImage = 'page_image';

  /// Extracted page text layer (`'page_text'`).
  static const String pageText = 'page_text';
}

/// Processing options for paginated documents such as PDFs, Office documents,
/// and presentations.
class PageProcessingOptions {
  /// Optional content layers to extract (`'page_image'`, `'page_text'`).
  final List<String>? contentLayers;

  /// Optional 1-indexed inclusive start page.
  final int? startPage;

  /// Optional 1-indexed inclusive end page (must be `>= startPage` if set).
  final int? endPage;

  /// Creates [PageProcessingOptions] for paginated documents.
  const PageProcessingOptions({
    this.contentLayers,
    this.startPage,
    this.endPage,
  });

  /// Creates [PageProcessingOptions] from a JSON map.
  factory PageProcessingOptions.fromJson(Map<String, dynamic> json) {
    final rawLayers = json['content_layers'] ?? json['contentLayers'];
    final rawStart = json['start_page'] ?? json['startPage'];
    final rawEnd = json['end_page'] ?? json['endPage'];
    return PageProcessingOptions(
      contentLayers: rawLayers is List
          ? rawLayers.map((e) => e.toString()).toList()
          : null,
      startPage: rawStart is num ? rawStart.toInt() : null,
      endPage: rawEnd is num ? rawEnd.toInt() : null,
    );
  }

  /// Serializes this [PageProcessingOptions] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (contentLayers != null) 'content_layers': contentLayers,
    if (startPage != null) 'start_page': startPage,
    if (endPage != null) 'end_page': endPage,
  };
}

/// Content layer identifiers extractable from spreadsheets.
abstract final class SpreadsheetContentLayer {
  /// Visual sheet rendering layer (`'visual'`).
  static const String visual = 'visual';

  /// Cell values data layer (`'data'`).
  static const String data = 'data';

  /// Cell formulas layer (`'formulas'`).
  static const String formulas = 'formulas';
}

/// Processing options for spreadsheets in the Interactions API.
class SpreadsheetProcessingOptions {
  /// Optional content layers to extract (`'visual'`, `'data'`, `'formulas'`).
  final List<String>? contentLayers;

  /// Optional 1-indexed sheet index in workbook order.
  ///
  /// When omitted, all sheets are extracted.
  final int? sheetIndex;

  /// Optional range of cells to extract in A1 notation (for example, `'A1:D10'`).
  final String? visibleCells;

  /// Creates [SpreadsheetProcessingOptions] for spreadsheets.
  const SpreadsheetProcessingOptions({
    this.contentLayers,
    this.sheetIndex,
    this.visibleCells,
  });

  /// Creates [SpreadsheetProcessingOptions] from a JSON map.
  factory SpreadsheetProcessingOptions.fromJson(Map<String, dynamic> json) {
    final rawLayers = json['content_layers'] ?? json['contentLayers'];
    final rawSheet = json['sheet_index'] ?? json['sheetIndex'];
    return SpreadsheetProcessingOptions(
      contentLayers: rawLayers is List
          ? rawLayers.map((e) => e.toString()).toList()
          : null,
      sheetIndex: rawSheet is num ? rawSheet.toInt() : null,
      visibleCells:
          (json['visible_cells'] ?? json['visibleCells']) as String?,
    );
  }

  /// Serializes this [SpreadsheetProcessingOptions] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (contentLayers != null) 'content_layers': contentLayers,
    if (sheetIndex != null) 'sheet_index': sheetIndex,
    if (visibleCells != null) 'visible_cells': visibleCells,
  };
}

/// Static document media processing options for paginated documents and
/// spreadsheets in the Interactions API.
class DocumentStaticMediaProcessing {
  /// Fixed discriminator (`'static'`).
  final String type;

  /// Optional processing options for paginated documents (PDFs, Office docs,
  /// and presentations).
  final PageProcessingOptions? pageOptions;

  /// Optional processing options for spreadsheets.
  final SpreadsheetProcessingOptions? spreadsheetOptions;

  /// Creates [DocumentStaticMediaProcessing] options for document inputs.
  const DocumentStaticMediaProcessing({
    this.type = 'static',
    this.pageOptions,
    this.spreadsheetOptions,
  });

  /// Creates [DocumentStaticMediaProcessing] from a JSON map.
  factory DocumentStaticMediaProcessing.fromJson(Map<String, dynamic> json) {
    final rawPage = json['page_options'] ?? json['pageOptions'];
    final rawSpreadsheet =
        json['spreadsheet_options'] ?? json['spreadsheetOptions'];
    return DocumentStaticMediaProcessing(
      type: (json['type'] as String?) ?? 'static',
      pageOptions: rawPage is Map
          ? PageProcessingOptions.fromJson(Map<String, dynamic>.from(rawPage))
          : null,
      spreadsheetOptions: rawSpreadsheet is Map
          ? SpreadsheetProcessingOptions.fromJson(
              Map<String, dynamic>.from(rawSpreadsheet),
            )
          : null,
    );
  }

  /// Serializes this [DocumentStaticMediaProcessing] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (pageOptions != null) 'page_options': pageOptions!.toJson(),
    if (spreadsheetOptions != null)
      'spreadsheet_options': spreadsheetOptions!.toJson(),
  };
}

// ============================================================================
// Interactions Tool Search & Deferred Function Loading Models
// ============================================================================

/// Execution mode for an Interactions [ToolSearch] tool.
abstract final class ToolSearchExecution {
  /// Server-managed tool search execution (`'server'`).
  static const String server = 'server';

  /// Client-managed tool search execution (`'client'`).
  static const String client = 'client';
}

/// An Interactions API function tool definition supporting deferred loading.
class InteractionFunction {
  /// Fixed discriminator (`'function'`).
  final String type;

  /// Function identifier.
  final String? name;

  /// Full description of the function.
  final String? description;

  /// Brief summary shown to the model when [deferLoading] is `true`.
  final String? shortDescription;

  /// Whether loading of the full function schema is deferred until requested
  /// via [ToolSearch].
  final bool? deferLoading;

  /// JSON Schema describing the function parameters.
  final Object? parameters;

  /// Creates an [InteractionFunction] definition.
  const InteractionFunction({
    this.type = 'function',
    this.name,
    this.description,
    this.shortDescription,
    this.deferLoading,
    this.parameters,
  });

  /// Creates an [InteractionFunction] from a JSON map.
  factory InteractionFunction.fromJson(Map<String, dynamic> json) =>
      InteractionFunction(
        type: (json['type'] as String?) ?? 'function',
        name: json['name'] as String?,
        description: json['description'] as String?,
        shortDescription:
            (json['short_description'] ?? json['shortDescription']) as String?,
        deferLoading:
            (json['defer_loading'] ?? json['deferLoading']) as bool?,
        parameters: json['parameters'],
      );

  /// Serializes this [InteractionFunction] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (shortDescription != null) 'short_description': shortDescription,
    if (deferLoading != null) 'defer_loading': deferLoading,
    if (parameters != null) 'parameters': parameters,
  };
}

/// A tool that allows the model to dynamically search for and load deferred
/// tool definitions into context on demand.
class ToolSearch {
  /// Fixed discriminator (`'tool_search'`).
  final String type;

  /// Execution mode (`'server'` or `'client'`).
  final String? execution;

  /// Function name (set only for client-side execution).
  final String? name;

  /// Function description (set only for client-side execution).
  final String? description;

  /// JSON Schema for the search function's parameters (client-side execution).
  final Object? parameters;

  /// Creates a [ToolSearch] configuration.
  const ToolSearch({
    this.type = 'tool_search',
    this.execution,
    this.name,
    this.description,
    this.parameters,
  });

  /// Creates a [ToolSearch] from a JSON map.
  factory ToolSearch.fromJson(Map<String, dynamic> json) => ToolSearch(
    type: (json['type'] as String?) ?? 'tool_search',
    execution: json['execution'] as String?,
    name: json['name'] as String?,
    description: json['description'] as String?,
    parameters: json['parameters'],
  );

  /// Serializes this [ToolSearch] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (execution != null) 'execution': execution,
    if (name != null) 'name': name,
    if (description != null) 'description': description,
    if (parameters != null) 'parameters': parameters,
  };
}

/// Arguments passed to a [ToolSearchCallStep] or [ToolSearchCallDelta].
class ToolSearchCallArguments {
  /// Explicit list of function names requested to be loaded into context.
  final List<String>? functionNames;

  /// Creates [ToolSearchCallArguments].
  const ToolSearchCallArguments({this.functionNames});

  /// Creates [ToolSearchCallArguments] from a JSON map.
  factory ToolSearchCallArguments.fromJson(Map<String, dynamic> json) {
    final rawNames = json['function_names'] ?? json['functionNames'];
    return ToolSearchCallArguments(
      functionNames: rawNames is List
          ? rawNames.map((e) => e.toString()).toList()
          : null,
    );
  }

  /// Serializes this [ToolSearchCallArguments] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (functionNames != null) 'function_names': functionNames,
  };
}

/// Completed Interactions step representing a dynamic tool search invocation.
class ToolSearchCallStep {
  /// Fixed discriminator (`'tool_search_call'`).
  final String type;

  /// Unique identifier for this tool search call.
  final String id;

  /// Arguments specifying which functions to load.
  final ToolSearchCallArguments arguments;

  /// Optional backend validation signature hash.
  final String? signature;

  /// Creates a [ToolSearchCallStep].
  const ToolSearchCallStep({
    this.type = 'tool_search_call',
    required this.id,
    required this.arguments,
    this.signature,
  });

  /// Creates a [ToolSearchCallStep] from a JSON map.
  factory ToolSearchCallStep.fromJson(Map<String, dynamic> json) {
    final rawArgs = json['arguments'];
    return ToolSearchCallStep(
      type: (json['type'] as String?) ?? 'tool_search_call',
      id: json['id'] as String,
      arguments: rawArgs is Map
          ? ToolSearchCallArguments.fromJson(
              Map<String, dynamic>.from(rawArgs),
            )
          : const ToolSearchCallArguments(),
      signature: json['signature'] as String?,
    );
  }

  /// Serializes this [ToolSearchCallStep] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    'id': id,
    'arguments': arguments.toJson(),
    if (signature != null) 'signature': signature,
  };
}

/// Completed Interactions step containing retrieved function definitions for a
/// [ToolSearchCallStep].
class ToolSearchResultStep {
  /// Fixed discriminator (`'tool_search_result'`).
  final String type;

  /// Identifier matching [ToolSearchCallStep.id].
  final String callId;

  /// Retrieved [InteractionFunction] definitions loaded into context.
  final List<InteractionFunction>? result;

  /// Optional backend validation signature hash.
  final String? signature;

  /// Creates a [ToolSearchResultStep].
  const ToolSearchResultStep({
    this.type = 'tool_search_result',
    required this.callId,
    this.result,
    this.signature,
  });

  /// Creates a [ToolSearchResultStep] from a JSON map.
  factory ToolSearchResultStep.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    return ToolSearchResultStep(
      type: (json['type'] as String?) ?? 'tool_search_result',
      callId: (json['call_id'] ?? json['callId']) as String,
      result: rawResult is List
          ? rawResult
                .whereType<Map>()
                .map(
                  (e) =>
                      InteractionFunction.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : null,
      signature: json['signature'] as String?,
    );
  }

  /// Serializes this [ToolSearchResultStep] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    'call_id': callId,
    if (result != null) 'result': result!.map((e) => e.toJson()).toList(),
    if (signature != null) 'signature': signature,
  };
}

/// Incremental streaming delta for a [ToolSearchCallStep].
class ToolSearchCallDelta {
  /// Fixed discriminator (`'tool_search_call'`).
  final String type;

  /// Partial or complete tool search call arguments.
  final ToolSearchCallArguments? arguments;

  /// Optional backend validation signature hash.
  final String? signature;

  /// Creates a [ToolSearchCallDelta].
  const ToolSearchCallDelta({
    this.type = 'tool_search_call',
    this.arguments,
    this.signature,
  });

  /// Creates a [ToolSearchCallDelta] from a JSON map.
  factory ToolSearchCallDelta.fromJson(Map<String, dynamic> json) {
    final rawArgs = json['arguments'];
    return ToolSearchCallDelta(
      type: (json['type'] as String?) ?? 'tool_search_call',
      arguments: rawArgs is Map
          ? ToolSearchCallArguments.fromJson(
              Map<String, dynamic>.from(rawArgs),
            )
          : null,
      signature: json['signature'] as String?,
    );
  }

  /// Serializes this [ToolSearchCallDelta] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (arguments != null) 'arguments': arguments!.toJson(),
    if (signature != null) 'signature': signature,
  };
}

/// Incremental streaming delta for a [ToolSearchResultStep].
class ToolSearchResultDelta {
  /// Fixed discriminator (`'tool_search_result'`).
  final String type;

  /// Retrieved [InteractionFunction] definitions emitted in this delta.
  final List<InteractionFunction>? result;

  /// Optional backend validation signature hash.
  final String? signature;

  /// Creates a [ToolSearchResultDelta].
  const ToolSearchResultDelta({
    this.type = 'tool_search_result',
    this.result,
    this.signature,
  });

  /// Creates a [ToolSearchResultDelta] from a JSON map.
  factory ToolSearchResultDelta.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    return ToolSearchResultDelta(
      type: (json['type'] as String?) ?? 'tool_search_result',
      result: rawResult is List
          ? rawResult
                .whereType<Map>()
                .map(
                  (e) =>
                      InteractionFunction.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : null,
      signature: json['signature'] as String?,
    );
  }

  /// Serializes this [ToolSearchResultDelta] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (result != null) 'result': result!.map((e) => e.toJson()).toList(),
    if (signature != null) 'signature': signature,
  };
}

// ============================================================================
// Recursive JSON Schema Processor ($defs / $ref)
// ============================================================================

/// Normalizes JSON Schema maps (including `$defs`, `$ref`, nullable `anyOf`
/// unions, and `property_ordering`) into Gemini API-compatible schema payloads.
abstract final class JsonSchemaTransformer {
  /// Processes [schema] in place, resolving `$defs` and `$ref` definitions per
  /// recursion path so shared union branches stay intact and cyclic back-edges
  /// terminate cleanly as `{}`.
  static void processSchema(
    Map<String, dynamic> schema, {
    bool orderProperties = true,
  }) {
    _processSchemaInternal(
      schema,
      defs: null,
      orderProperties: orderProperties,
      visitedMapsPath: Set<Map<String, dynamic>>.identity(),
      visitedRefs: <String>{},
    );
  }

  static void _processSchemaInternal(
    Map<String, dynamic> schema, {
    required Map<String, dynamic>? defs,
    required bool orderProperties,
    required Set<Map<String, dynamic>> visitedMapsPath,
    required Set<String> visitedRefs,
  }) {
    if (visitedMapsPath.contains(schema)) {
      return;
    }
    visitedMapsPath.add(schema);

    const fieldAliases = <(String, String)>[
      ('additional_properties', 'additionalProperties'),
      ('any_of', 'anyOf'),
      ('prefix_items', 'prefixItems'),
      ('property_ordering', 'propertyOrdering'),
    ];
    for (final (fromName, toName) in fieldAliases) {
      if (schema.containsKey(fromName)) {
        final value = schema.remove(fromName);
        if (value != null) {
          schema[toName] = value;
        }
      }
    }

    var effectiveDefs = defs;
    if (effectiveDefs == null) {
      final rawDefs = schema.remove(r'$defs');
      effectiveDefs = rawDefs is Map
          ? Map<String, dynamic>.from(rawDefs)
          : <String, dynamic>{};
    }

    Map<String, dynamic>? resolveRef(String ref) {
      final refName = ref.split('defs/').last;
      if (visitedRefs.contains(refName)) {
        return null;
      }
      final target = effectiveDefs![refName];
      if (target is! Map) {
        return null;
      }
      final refSchema = _deepCopyMap(Map<String, dynamic>.from(target));
      visitedRefs.add(refName);
      try {
        _processSchemaInternal(
          refSchema,
          defs: effectiveDefs,
          orderProperties: orderProperties,
          visitedMapsPath: visitedMapsPath,
          visitedRefs: visitedRefs,
        );
      } finally {
        visitedRefs.remove(refName);
      }
      return refSchema;
    }

    _handleNullFields(schema);

    final directRef = schema.remove(r'$ref');
    if (directRef is String) {
      final resolved = resolveRef(directRef);
      if (resolved != null) {
        schema.addAll(resolved);
      }
      visitedMapsPath.remove(schema);
      return;
    }

    Map<String, dynamic> recurse(Map<String, dynamic> subSchema) {
      final subRef = subSchema.remove(r'$ref');
      if (subRef is String) {
        final resolved = resolveRef(subRef);
        if (resolved == null) {
          return subSchema.isEmpty ? <String, dynamic>{} : subSchema;
        }
        return <String, dynamic>{...subSchema, ...resolved};
      }
      if (visitedMapsPath.contains(subSchema)) {
        return <String, dynamic>{};
      }
      _processSchemaInternal(
        subSchema,
        defs: effectiveDefs,
        orderProperties: orderProperties,
        visitedMapsPath: visitedMapsPath,
        visitedRefs: visitedRefs,
      );
      return subSchema;
    }

    final rawAnyOf = schema['anyOf'];
    if (rawAnyOf is List) {
      schema['anyOf'] = rawAnyOf
          .map(
            (item) => item is Map
                ? recurse(Map<String, dynamic>.from(item))
                : item,
          )
          .toList();
      visitedMapsPath.remove(schema);
      return;
    }

    final rawType = schema['type'];
    final schemaType = rawType is String ? rawType.toUpperCase() : null;

    if (schema.containsKey('const')) {
      final constValue = schema['const'];
      if (constValue != null) {
        if (schemaType == 'STRING') {
          schema['enum'] = <Object>[constValue];
          schema.remove('const');
        } else {
          throw ArgumentError.value(
            constValue,
            'const',
            'Literal const schema values must have STRING type.',
          );
        }
      }
    }

    if (schemaType == 'OBJECT') {
      final rawProps = schema['properties'];
      if (rawProps is Map) {
        final props = rawProps is Map<String, dynamic>
            ? rawProps
            : Map<String, dynamic>.from(rawProps);
        schema['properties'] = props;
        for (final key in props.keys.toList()) {
          final sub = props[key];
          if (sub is Map) {
            props[key] = recurse(
              sub is Map<String, dynamic> ? sub : Map<String, dynamic>.from(sub),
            );
          }
        }
        if (props.length > 1 &&
            orderProperties &&
            !schema.containsKey('propertyOrdering') &&
            !schema.containsKey('property_ordering')) {
          schema['property_ordering'] = props.keys.toList();
        }
      }
      final additional = schema['additionalProperties'];
      if (additional is Map) {
        schema['additionalProperties'] = recurse(
          additional is Map<String, dynamic>
              ? additional
              : Map<String, dynamic>.from(additional),
        );
      }
    } else if (schemaType == 'ARRAY') {
      final rawItems = schema['items'];
      if (rawItems is Map) {
        schema['items'] = recurse(
          rawItems is Map<String, dynamic>
              ? rawItems
              : Map<String, dynamic>.from(rawItems),
        );
      }
      final rawPrefixItems = schema['prefixItems'];
      if (rawPrefixItems is List) {
        schema['prefixItems'] = rawPrefixItems
            .map(
              (item) => item is Map
                  ? recurse(Map<String, dynamic>.from(item))
                  : item,
            )
            .toList();
      }
    }

    visitedMapsPath.remove(schema);
  }

  static void _handleNullFields(Map<String, dynamic> schema) {
    final rawType = schema['type'];
    if (rawType is String && rawType.toLowerCase() == 'null') {
      schema['nullable'] = true;
      schema.remove('type');
      return;
    }
    if (rawType is List) {
      final filtered = rawType
          .where((t) => !(t is String && t.toLowerCase() == 'null'))
          .toList();
      if (filtered.length != rawType.length) {
        schema['nullable'] = true;
        if (filtered.isEmpty) {
          schema.remove('type');
        } else if (filtered.length == 1) {
          schema['type'] = filtered.single;
        } else {
          schema['type'] = filtered;
        }
      }
    }
    final rawAnyOf = schema['anyOf'];
    if (rawAnyOf is List) {
      final nonNullItems = <dynamic>[];
      var foundNull = false;
      for (final item in rawAnyOf) {
        if (item is Map &&
            item.length == 1 &&
            item['type'] is String &&
            (item['type'] as String).toLowerCase() == 'null') {
          foundNull = true;
        } else {
          nonNullItems.add(item);
        }
      }
      if (foundNull) {
        schema['nullable'] = true;
        if (nonNullItems.length == 1 && nonNullItems.single is Map) {
          final single = Map<String, dynamic>.from(nonNullItems.single as Map);
          schema.remove('anyOf');
          schema.addAll(single);
        } else {
          schema['anyOf'] = nonNullItems;
        }
      }
    }
  }

  static Map<String, dynamic> _deepCopyMap(Map<String, dynamic> source) {
    final copy = <String, dynamic>{};
    for (final entry in source.entries) {
      copy[entry.key] = _deepCopyValue(entry.value);
    }
    return copy;
  }

  static dynamic _deepCopyValue(dynamic value) {
    if (value is Map) {
      return _deepCopyMap(Map<String, dynamic>.from(value));
    }
    if (value is List) {
      return value.map(_deepCopyValue).toList();
    }
    return value;
  }
}


// ============================================================================
// Live Interactions Auth Tokens & Wire Event Models
// ============================================================================

/// Parameters for creating a short-lived auth token bound to an interaction.
class InteractionAuthTokenCreateParams {
  /// Optional RFC 3339 hard deadline after which client messages are rejected.
  final String? expireTime;

  /// Creates [InteractionAuthTokenCreateParams].
  const InteractionAuthTokenCreateParams({this.expireTime});

  /// Creates [InteractionAuthTokenCreateParams] from a JSON map.
  factory InteractionAuthTokenCreateParams.fromJson(
    Map<String, dynamic> json,
  ) => InteractionAuthTokenCreateParams(
    expireTime: (json['expire_time'] ?? json['expireTime']) as String?,
  );

  /// Serializes this [InteractionAuthTokenCreateParams] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (expireTime != null) 'expire_time': expireTime,
  };
}

/// Short-lived authentication token minted for a Live Interaction session.
class InteractionAuthToken {
  /// Opaque authentication token string.
  final String? authToken;

  /// RFC 3339 expiration timestamp of [authToken].
  final String? expiresAt;

  /// Creates an [InteractionAuthToken].
  const InteractionAuthToken({this.authToken, this.expiresAt});

  /// Creates an [InteractionAuthToken] from a JSON map.
  factory InteractionAuthToken.fromJson(Map<String, dynamic> json) =>
      InteractionAuthToken(
        authToken: (json['auth_token'] ?? json['authToken']) as String?,
        expiresAt: (json['expires_at'] ?? json['expiresAt']) as String?,
      );

  /// Serializes this [InteractionAuthToken] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (authToken != null) 'auth_token': authToken,
    if (expiresAt != null) 'expires_at': expiresAt,
  };
}

/// Client wire event that starts a new Live Interaction.
class CreateInteractionEvent {
  /// Fixed wire event discriminator (`'interaction.create'`).
  final String eventType;

  /// Optional configuration parameters for model interactions.
  final Map<String, dynamic>? generationConfig;

  /// Optional initial input for the interaction (`String`, content block, or
  /// list of content blocks).
  final Object? input;

  /// Optional initial turn delivery mode (`'immediate'` or `'silent'`).
  final String? inputMode;

  /// Optional model identifier for the live interaction.
  final String? model;

  /// Optional previous completed interaction ID whose output is prepended.
  final String? previousInteractionId;

  /// Whether to store the interaction for later retrieval.
  final bool? store;

  /// Optional system instruction for the interaction.
  final String? systemInstruction;

  /// Optional list of tool declarations (maps or serialized [Tool] payloads).
  final List<Map<String, dynamic>>? tools;

  /// Creates a [CreateInteractionEvent].
  const CreateInteractionEvent({
    this.eventType = 'interaction.create',
    this.generationConfig,
    this.input,
    this.inputMode,
    this.model,
    this.previousInteractionId,
    this.store,
    this.systemInstruction,
    this.tools,
  });

  /// Creates a [CreateInteractionEvent] from a JSON map.
  factory CreateInteractionEvent.fromJson(Map<String, dynamic> json) {
    final rawGenConfig = json['generation_config'] ?? json['generationConfig'];
    final rawTools = json['tools'];
    return CreateInteractionEvent(
      eventType:
          (json['event_type'] ?? json['eventType']) as String? ??
          'interaction.create',
      generationConfig: rawGenConfig is Map
          ? Map<String, dynamic>.from(rawGenConfig)
          : null,
      input: json['input'],
      inputMode: (json['input_mode'] ?? json['inputMode']) as String?,
      model: json['model'] as String?,
      previousInteractionId:
          (json['previous_interaction_id'] ?? json['previousInteractionId'])
              as String?,
      store: json['store'] as bool?,
      systemInstruction:
          (json['system_instruction'] ?? json['systemInstruction']) as String?,
      tools: rawTools is List
          ? rawTools
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
          : null,
    );
  }

  /// Serializes this [CreateInteractionEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (generationConfig != null) 'generation_config': generationConfig,
    if (input != null) 'input': _normalizeInteractionWireObject(input),
    if (inputMode != null) 'input_mode': inputMode,
    if (model != null) 'model': model,
    if (previousInteractionId != null)
      'previous_interaction_id': previousInteractionId,
    if (store != null) 'store': store,
    if (systemInstruction != null) 'system_instruction': systemInstruction,
    if (tools != null) 'tools': tools,
  };
}

/// Client wire event that reconnects to an existing Live Interaction.
class ConnectInteractionEvent {
  /// Fixed wire event discriminator (`'interaction.connect'`).
  final String eventType;

  /// Existing interaction identifier to reconnect to.
  final String? id;

  /// Whether the client intends to disconnect while the server keeps running.
  final bool? background;

  /// Creates a [ConnectInteractionEvent].
  const ConnectInteractionEvent({
    this.eventType = 'interaction.connect',
    this.id,
    this.background,
  });

  /// Creates a [ConnectInteractionEvent] from a JSON map.
  factory ConnectInteractionEvent.fromJson(Map<String, dynamic> json) =>
      ConnectInteractionEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.connect',
        id: json['id'] as String?,
        background: json['background'] as bool?,
      );

  /// Serializes this [ConnectInteractionEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (id != null) 'id': id,
    if (background != null) 'background': background,
  };
}

/// Client wire event that half-closes input while awaiting remaining output.
class CompleteInteractionEvent {
  /// Fixed wire event discriminator (`'interaction.complete'`).
  final String eventType;

  /// Creates a [CompleteInteractionEvent].
  const CompleteInteractionEvent({this.eventType = 'interaction.complete'});

  /// Creates a [CompleteInteractionEvent] from a JSON map.
  factory CompleteInteractionEvent.fromJson(Map<String, dynamic> json) =>
      CompleteInteractionEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.complete',
      );

  /// Serializes this [CompleteInteractionEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Client wire event that permanently aborts an in-flight Live Interaction.
class CancelInteractionEvent {
  /// Fixed wire event discriminator (`'interaction.cancel'`).
  final String eventType;

  /// Creates a [CancelInteractionEvent].
  const CancelInteractionEvent({this.eventType = 'interaction.cancel'});

  /// Creates a [CancelInteractionEvent] from a JSON map.
  factory CancelInteractionEvent.fromJson(Map<String, dynamic> json) =>
      CancelInteractionEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.cancel',
      );

  /// Serializes this [CancelInteractionEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Client wire event requesting graceful disconnection without ending the
/// interaction.
class DisconnectEvent {
  /// Fixed wire event discriminator (`'interaction.disconnect'`).
  final String eventType;

  /// Creates a [DisconnectEvent].
  const DisconnectEvent({this.eventType = 'interaction.disconnect'});

  /// Creates a [DisconnectEvent] from a JSON map.
  factory DisconnectEvent.fromJson(Map<String, dynamic> json) =>
      DisconnectEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.disconnect',
      );

  /// Serializes this [DisconnectEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Server wire event confirming that a new Live Interaction was created.
class LiveInteractionCreatedEvent {
  /// Fixed wire event discriminator (`'interaction.created'`).
  final String eventType;

  /// Identifier of the newly created interaction.
  final String? interactionId;

  /// Creates a [LiveInteractionCreatedEvent].
  const LiveInteractionCreatedEvent({
    this.eventType = 'interaction.created',
    this.interactionId,
  });

  /// Creates a [LiveInteractionCreatedEvent] from a JSON map.
  factory LiveInteractionCreatedEvent.fromJson(Map<String, dynamic> json) =>
      LiveInteractionCreatedEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.created',
        interactionId:
            (json['interaction_id'] ?? json['interactionId']) as String?,
      );

  /// Serializes this [LiveInteractionCreatedEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (interactionId != null) 'interaction_id': interactionId,
  };
}

/// Server wire event confirming reconnection to an existing Live Interaction.
class InteractionConnectedEvent {
  /// Fixed wire event discriminator (`'interaction.connected'`).
  final String eventType;

  /// Creates an [InteractionConnectedEvent].
  const InteractionConnectedEvent({this.eventType = 'interaction.connected'});

  /// Creates an [InteractionConnectedEvent] from a JSON map.
  factory InteractionConnectedEvent.fromJson(Map<String, dynamic> json) =>
      InteractionConnectedEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.connected',
      );

  /// Serializes this [InteractionConnectedEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Server wire event signaling that a Live Interaction completed.
class LiveInteractionCompletedEvent {
  /// Fixed wire event discriminator (`'interaction.completed'`).
  final String eventType;

  /// Optional ISO 8601 creation timestamp.
  final String? created;

  /// Optional ISO 8601 last-update timestamp.
  final String? updated;

  /// Optional RPC status payload describing terminal status or error details.
  final Map<String, dynamic>? status;

  /// Optional token usage statistics payload.
  final Map<String, dynamic>? usage;

  /// Creates a [LiveInteractionCompletedEvent].
  const LiveInteractionCompletedEvent({
    this.eventType = 'interaction.completed',
    this.created,
    this.updated,
    this.status,
    this.usage,
  });

  /// Creates a [LiveInteractionCompletedEvent] from a JSON map.
  factory LiveInteractionCompletedEvent.fromJson(Map<String, dynamic> json) =>
      LiveInteractionCompletedEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.completed',
        created: json['created'] as String?,
        updated: json['updated'] as String?,
        status: json['status'] is Map
            ? Map<String, dynamic>.from(json['status'] as Map)
            : null,
        usage: json['usage'] is Map
            ? Map<String, dynamic>.from(json['usage'] as Map)
            : null,
      );

  /// Serializes this [LiveInteractionCompletedEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (created != null) 'created': created,
    if (updated != null) 'updated': updated,
    if (status != null) 'status': status,
    if (usage != null) 'usage': usage,
  };
}

/// Server wire event signaling that a Live Interaction was cancelled.
class InteractionCancelledEvent {
  /// Fixed wire event discriminator (`'interaction.cancelled'`).
  final String eventType;

  /// Optional token usage statistics payload.
  final Map<String, dynamic>? usage;

  /// Creates an [InteractionCancelledEvent].
  const InteractionCancelledEvent({
    this.eventType = 'interaction.cancelled',
    this.usage,
  });

  /// Creates an [InteractionCancelledEvent] from a JSON map.
  factory InteractionCancelledEvent.fromJson(Map<String, dynamic> json) =>
      InteractionCancelledEvent(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'interaction.cancelled',
        usage: json['usage'] is Map
            ? Map<String, dynamic>.from(json['usage'] as Map)
            : null,
      );

  /// Serializes this [InteractionCancelledEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (usage != null) 'usage': usage,
  };
}

/// Text prompt describing a simulated world for [WorldSetupEvent].
class WorldPromptContent {
  /// Required text content describing the world to simulate.
  final String text;

  /// Creates a [WorldPromptContent].
  const WorldPromptContent({required this.text});

  /// Creates a [WorldPromptContent] from a JSON map.
  factory WorldPromptContent.fromJson(Map<String, dynamic> json) =>
      WorldPromptContent(text: json['text'] as String);

  /// Serializes this [WorldPromptContent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'text': text};
}

/// Reference image initializing the first frame of a [WorldSetupEvent].
class WorldReferenceImage {
  /// Optional base64-encoded image bytes.
  final String? data;

  /// Optional image MIME type (for example, `'image/jpeg'` or `'image/png'`).
  final String? mimeType;

  /// Optional URI referencing the image.
  final String? uri;

  /// Creates a [WorldReferenceImage].
  const WorldReferenceImage({this.data, this.mimeType, this.uri});

  /// Creates a [WorldReferenceImage] by base64-encoding raw [bytes].
  factory WorldReferenceImage.fromBytes({
    required List<int> bytes,
    String? mimeType,
    String? uri,
  }) => WorldReferenceImage(
    data: base64Encode(bytes),
    mimeType: mimeType,
    uri: uri,
  );

  /// Creates a [WorldReferenceImage] from a JSON map.
  ///
  /// Accepts `data` as either a base64-encoded [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), base64-encoding raw bytes
  /// automatically.
  factory WorldReferenceImage.fromJson(Map<String, dynamic> json) {
    return WorldReferenceImage(
      data: encodeBase64FileInput(json['data']),
      mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      uri: json['uri'] as String?,
    );
  }

  /// Serializes this [WorldReferenceImage] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (uri != null) 'uri': uri,
  };
}

/// World setup configuration sent after [CreateInteractionEvent] for
/// world-simulation models.
class WorldSetupEvent {
  /// Fixed wire event discriminator (`'world_setup'`).
  final String eventType;

  /// Optional reference image for the initial world frame.
  final WorldReferenceImage? referenceImage;

  /// Optional text prompt describing the world (`String` or
  /// [WorldPromptContent]).
  final Object? worldPrompt;

  /// Creates a [WorldSetupEvent].
  const WorldSetupEvent({
    this.eventType = 'world_setup',
    this.referenceImage,
    this.worldPrompt,
  });

  /// Creates a [WorldSetupEvent] from a JSON map.
  factory WorldSetupEvent.fromJson(Map<String, dynamic> json) {
    final rawRef = json['reference_image'] ?? json['referenceImage'];
    final rawPrompt = json['world_prompt'] ?? json['worldPrompt'];
    return WorldSetupEvent(
      eventType:
          (json['event_type'] ?? json['eventType']) as String? ?? 'world_setup',
      referenceImage: rawRef is Map
          ? WorldReferenceImage.fromJson(Map<String, dynamic>.from(rawRef))
          : null,
      worldPrompt: rawPrompt is Map
          ? WorldPromptContent.fromJson(Map<String, dynamic>.from(rawPrompt))
          : rawPrompt,
    );
  }

  /// Serializes this [WorldSetupEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (referenceImage != null) 'reference_image': referenceImage!.toJson(),
    if (worldPrompt != null)
      'world_prompt': worldPrompt is WorldPromptContent
          ? (worldPrompt! as WorldPromptContent).toJson()
          : worldPrompt,
  };
}

/// Interactive action types for [UserActionInput].
abstract final class UserActionType {
  /// Key press down (`'key_down'`).
  static const String keyDown = 'key_down';

  /// Key release (`'key_up'`).
  static const String keyUp = 'key_up';

  /// Discrete key press and release (`'key_click'`).
  static const String keyClick = 'key_click';
}

/// Interactive keyboard targets for [UserActionInput].
abstract final class UserActionKey {
  /// Down arrow key (`'arrow_down'`).
  static const String arrowDown = 'arrow_down';

  /// Left arrow key (`'arrow_left'`).
  static const String arrowLeft = 'arrow_left';

  /// Right arrow key (`'arrow_right'`).
  static const String arrowRight = 'arrow_right';

  /// Up arrow key (`'arrow_up'`).
  static const String arrowUp = 'arrow_up';

  /// Letter A key (`'key_a'`).
  static const String keyA = 'key_a';

  /// Letter D key (`'key_d'`).
  static const String keyD = 'key_d';

  /// Letter E key (`'key_e'`).
  static const String keyE = 'key_e';

  /// Letter S key (`'key_s'`).
  static const String keyS = 'key_s';

  /// Letter W key (`'key_w'`).
  static const String keyW = 'key_w';

  /// Spacebar key (`'space'`).
  static const String space = 'space';
}

/// Interactive client user action event for world simulation and interactive
/// media sessions.
class UserActionInput {
  /// Fixed wire event discriminator (`'user_action'`).
  final String eventType;

  /// Optional action type (`'key_down'`, `'key_up'`, `'key_click'`).
  final String? action;

  /// Optional target key identifier (see [UserActionKey]).
  final String? input;

  /// Creates a [UserActionInput] event.
  const UserActionInput({
    this.eventType = 'user_action',
    this.action,
    this.input,
  });

  /// Creates a [UserActionInput] from a JSON map.
  factory UserActionInput.fromJson(Map<String, dynamic> json) =>
      UserActionInput(
        eventType:
            (json['event_type'] ?? json['eventType']) as String? ??
            'user_action',
        action: json['action'] as String?,
        input: json['input'] as String?,
      );

  /// Serializes this [UserActionInput] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'event_type': eventType,
    if (action != null) 'action': action,
    if (input != null) 'input': input,
  };
}


/// Configuration for multi-speaker and speech generation in the Interactions
/// API, including text normalization control.
class SpeakerConfig {
  /// Individual speaker speech configurations.
  final List<SpeechConfig>? speakers;

  /// Controls text normalization before speech synthesis (`'auto'`,
  /// `'enabled'`, or `'disabled'`).
  final String? textNormalization;

  /// Creates a [SpeakerConfig].
  const SpeakerConfig({this.speakers, this.textNormalization});

  /// Creates a [SpeakerConfig] from a JSON map.
  factory SpeakerConfig.fromJson(Map<String, dynamic> json) {
    final rawSpeakers = json['speakers'];
    final rawNorm = json['text_normalization'] ?? json['textNormalization'];
    return SpeakerConfig(
      speakers: rawSpeakers is List
          ? rawSpeakers
                .whereType<Map>()
                .map((e) => SpeechConfig.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : null,
      textNormalization: rawNorm is TextNormalization
          ? rawNorm.name.toLowerCase()
          : rawNorm as String?,
    );
  }

  /// Serializes this [SpeakerConfig] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (speakers != null) 'speakers': speakers!.map((e) => e.toJson()).toList(),
    if (textNormalization != null) 'text_normalization': textNormalization,
  };
}


/// A step representing mid-conversation developer instructions and dynamic
/// tool updates in the Interactions API.
class SystemInputStep {
  /// Fixed step discriminator (`'system_input'`).
  final String type;

  /// Content parts of the system input step.
  final List<Map<String, dynamic>>? content;

  /// Optional tools dynamically added at this point in the conversation.
  final List<Map<String, dynamic>>? addedTools;

  /// Optional tools dynamically removed at this point in the conversation.
  final List<Map<String, dynamic>>? removedTools;

  /// Creates a [SystemInputStep].
  const SystemInputStep({
    this.type = 'system_input',
    this.content,
    this.addedTools,
    this.removedTools,
  });

  /// Creates a [SystemInputStep] from a JSON map.
  factory SystemInputStep.fromJson(Map<String, dynamic> json) {
    final rawContent = json['content'];
    final rawAdded = json['added_tools'] ?? json['addedTools'];
    final rawRemoved = json['removed_tools'] ?? json['removedTools'];
    List<Map<String, dynamic>>? toMapList(Object? raw) => raw is List
        ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : null;
    return SystemInputStep(
      type: (json['type'] as String?) ?? 'system_input',
      content: toMapList(rawContent),
      addedTools: toMapList(rawAdded),
      removedTools: toMapList(rawRemoved),
    );
  }

  /// Serializes this [SystemInputStep] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (content != null) 'content': content,
    if (addedTools != null) 'added_tools': addedTools,
    if (removedTools != null) 'removed_tools': removedTools,
  };
}

/// Server wire event requesting client reconnection before closing the
/// Live Interaction stream cleanly.
class InteractionRequiresReconnectionEvent {
  /// Fixed wire event discriminator (`'interaction.requires_reconnection'`).
  final String eventType;

  /// Creates an [InteractionRequiresReconnectionEvent].
  const InteractionRequiresReconnectionEvent({
    this.eventType = 'interaction.requires_reconnection',
  });

  /// Creates an [InteractionRequiresReconnectionEvent] from a JSON map.
  factory InteractionRequiresReconnectionEvent.fromJson(
    Map<String, dynamic> json,
  ) => InteractionRequiresReconnectionEvent(
    eventType:
        (json['event_type'] ?? json['eventType']) as String? ??
        'interaction.requires_reconnection',
  );

  /// Serializes this [InteractionRequiresReconnectionEvent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'event_type': eventType};
}

/// Wire event discriminators and connection-lifecycle helpers for Live
/// Interactions streams.
abstract final class LiveInteractionEventTypes {
  /// Client event starting a new Live Interaction (`'interaction.create'`).
  static const String interactionCreate = 'interaction.create';

  /// Client event reconnecting to an existing Live Interaction
  /// (`'interaction.connect'`).
  static const String interactionConnect = 'interaction.connect';

  /// Client event signaling half-close of input (`'interaction.complete'`).
  static const String interactionComplete = 'interaction.complete';

  /// Client event aborting an in-flight Live Interaction
  /// (`'interaction.cancel'`).
  static const String interactionCancel = 'interaction.cancel';

  /// Client event requesting graceful disconnection
  /// (`'interaction.disconnect'`).
  static const String interactionDisconnect = 'interaction.disconnect';

  /// Server event confirming creation (`'interaction.created'`).
  static const String interactionCreated = 'interaction.created';

  /// Server event confirming reconnection (`'interaction.connected'`).
  static const String interactionConnected = 'interaction.connected';

  /// Server event signaling completion (`'interaction.completed'`).
  static const String interactionCompleted = 'interaction.completed';

  /// Server event signaling cancellation (`'interaction.cancelled'`).
  static const String interactionCancelled = 'interaction.cancelled';

  /// Server event signaling cancellation with US spelling
  /// (`'interaction.canceled'`).
  static const String interactionCanceled = 'interaction.canceled';

  /// Server event requesting reconnection (`'interaction.requires_reconnection'`).
  static const String interactionRequiresReconnection =
      'interaction.requires_reconnection';

  /// Client world-setup event (`'world_setup'`).
  static const String worldSetup = 'world_setup';

  /// Client interactive user-action event (`'user_action'`).
  static const String userAction = 'user_action';

  /// Client realtime audio stop event (`'input.audio.stop'`).
  static const String inputAudioStop = 'input.audio.stop';

  /// Client atomic input event (`'input'`).
  static const String input = 'input';

  /// Client realtime audio chunk event (`'input.audio.append'`).
  static const String inputAudioAppend = 'input.audio.append';

  /// Client manual-VAD speech start event (`'input.audio.activity_start'`).
  static const String inputAudioActivityStart = 'input.audio.activity_start';

  /// Client manual-VAD speech end event (`'input.audio.activity_end'`).
  static const String inputAudioActivityEnd = 'input.audio.activity_end';

  /// Client realtime video frame event (`'input.video.append'`).
  static const String inputVideoAppend = 'input.video.append';

  /// Client live configuration update event (`'interaction.update'`).
  static const String interactionUpdate = 'interaction.update';

  /// Client function call result event (`'function_result'`).
  static const String functionResult = 'function_result';

  /// Server function call invocation event (`'function_call'`).
  static const String functionCall = 'function_call';

  /// Server live status & cumulative usage update event
  /// (`'interaction.status_update'`).
  static const String interactionStatusUpdate = 'interaction.status_update';

  /// Server media active event (`'media.active'`).
  static const String mediaActive = 'media.active';

  /// Server media standby event (`'media.standby'`).
  static const String mediaStandby = 'media.standby';

  /// Server output audio stream start event (`'output.audio.start'`).
  static const String outputAudioStart = 'output.audio.start';

  /// Server output audio chunk event (`'output.audio.append'`).
  static const String outputAudioAppend = 'output.audio.append';

  /// Server output audio stream stop event (`'output.audio.stop'`).
  static const String outputAudioStop = 'output.audio.stop';

  /// Server output interrupted event (`'output.interrupted'`).
  static const String outputInterrupted = 'output.interrupted';

  /// Server live speech transcript start event (`'output.transcript.start'`).
  static const String outputTranscriptStart = 'output.transcript.start';

  /// Server live speech transcript delta event (`'output.transcript.delta'`).
  static const String outputTranscriptDelta = 'output.transcript.delta';

  /// Server live speech transcript stop event (`'output.transcript.stop'`).
  static const String outputTranscriptStop = 'output.transcript.stop';

  /// Returns whether [eventType] is a terminal server lifecycle event.
  ///
  /// Only `'interaction.completed'`, `'interaction.canceled'`, and
  /// `'interaction.cancelled'` are terminal; `'interaction.requires_reconnection'`
  /// is not terminal.
  static bool isTerminalServerEvent(String? eventType) =>
      eventType == interactionCompleted ||
      eventType == interactionCanceled ||
      eventType == interactionCancelled;

  /// Returns whether a WebSocket close with [closeCode] after
  /// [reconnectionRequested] represents a clean server-requested reconnection
  /// close (`code == 1000` and [connectionError] is `null`).
  static bool isReconnectionCleanClose({
    required bool reconnectionRequested,
    required int closeCode,
    Object? connectionError,
  }) =>
      reconnectionRequested && closeCode == 1000 && connectionError == null;
}

// ============================================================================
// Interactions & Decisions Inline Media Content Models
// ============================================================================

/// Converts raw binary byte inputs into a standard base64 ASCII string,
/// while passing pre-encoded base64 [String] values through unchanged.
///
/// Accepts `null`, a pre-encoded base64 [String], [Uint8List], [ByteData],
/// byte-oriented [TypedData] (`elementSizeInBytes == 1`), or `List<int>`.
/// Raw byte inputs are always base64-encoded even if they resemble ASCII
/// base64 text. Throws [ArgumentError] for non-byte [TypedData] (such as
/// [Int32List]) or unsupported input types.
String? encodeBase64FileInput(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is Uint8List) return base64Encode(value);
  if (value is ByteData) {
    return base64Encode(
      value.buffer.asUint8List(value.offsetInBytes, value.lengthInBytes),
    );
  }
  if (value is TypedData) {
    if (value.elementSizeInBytes != 1) {
      throw ArgumentError.value(
        value,
        'value',
        'Expected a byte-oriented TypedData buffer (elementSizeInBytes == 1).',
      );
    }
    return base64Encode(
      value.buffer.asUint8List(value.offsetInBytes, value.lengthInBytes),
    );
  }
  if (value is List<int>) {
    return base64Encode(value);
  }
  throw ArgumentError.value(
    value,
    'value',
    'Expected a base64 String or raw binary bytes (List<int>, Uint8List, ByteData).',
  );
}

/// An image content block for the Interactions and Decisions APIs.
class ImageContent {
  /// Fixed content block discriminator (`'image'`).
  final String type;

  /// Optional base64-encoded image content.
  final String? data;

  /// Optional MIME type of the image (for example, `'image/png'`).
  final String? mimeType;

  /// Optional media sampling resolution.
  final String? resolution;

  /// Optional URI referencing the image.
  final String? uri;

  /// Optional metadata and annotations for this image
  /// ([ImageMetadata], [ImageUrlCitation], or raw `Map<String, dynamic>`).
  final List<Object>? annotations;

  /// Creates an [ImageContent] block.
  ///
  /// [data] may be a pre-encoded base64 [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), which are base64-encoded
  /// automatically via [encodeBase64FileInput].
  ImageContent({
    Object? data,
    this.mimeType,
    this.resolution,
    this.uri,
    this.annotations,
    this.type = 'image',
  }) : data = encodeBase64FileInput(data);

  /// Creates an [ImageContent] block by base64-encoding raw [bytes].
  factory ImageContent.fromBytes({
    required List<int> bytes,
    String? mimeType,
    String? resolution,
    String? uri,
    List<Object>? annotations,
  }) => ImageContent(
    data: bytes,
    mimeType: mimeType,
    resolution: resolution,
    uri: uri,
    annotations: annotations,
  );

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates an [ImageContent] from a JSON map.
  factory ImageContent.fromJson(Map<String, dynamic> json) {
    final rawAnnotations = json['annotations'];
    return ImageContent(
      type: (json['type'] as String?) ?? 'image',
      data: json['data'],
      mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      resolution: json['resolution'] as String?,
      uri: json['uri'] as String?,
      annotations: rawAnnotations is List
          ? _parseImageAnnotations(rawAnnotations)
          : null,
    );
  }

  /// Serializes this [ImageContent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (resolution != null) 'resolution': resolution,
    if (uri != null) 'uri': uri,
    if (annotations != null)
      'annotations': annotations!.map(_serializeImageAnnotation).toList(),
  };
}

/// A document content block for the Interactions and Decisions APIs.
class DocumentContent {
  /// Fixed content block discriminator (`'document'`).
  final String type;

  /// Optional base64-encoded document content.
  final String? data;

  /// Optional MIME type of the document (for example, `'application/pdf'`).
  final String? mimeType;

  /// Optional processing options (`'static'` or [DocumentStaticMediaProcessing]).
  final Object? processing;

  /// Optional media sampling resolution.
  final String? resolution;

  /// Optional URI referencing the document.
  final String? uri;

  /// Creates a [DocumentContent] block.
  ///
  /// [data] may be a pre-encoded base64 [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), which are base64-encoded
  /// automatically via [encodeBase64FileInput].
  DocumentContent({
    Object? data,
    this.mimeType,
    this.processing,
    this.resolution,
    this.uri,
    this.type = 'document',
  }) : data = encodeBase64FileInput(data);

  /// Creates a [DocumentContent] block by base64-encoding raw [bytes].
  factory DocumentContent.fromBytes({
    required List<int> bytes,
    String? mimeType,
    Object? processing,
    String? resolution,
    String? uri,
  }) => DocumentContent(
    data: bytes,
    mimeType: mimeType,
    processing: processing,
    resolution: resolution,
    uri: uri,
  );

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates a [DocumentContent] from a JSON map.
  factory DocumentContent.fromJson(Map<String, dynamic> json) {
    final rawProcessing = json['processing'];
    return DocumentContent(
      type: (json['type'] as String?) ?? 'document',
      data: json['data'],
      mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      processing: rawProcessing is Map
          ? DocumentStaticMediaProcessing.fromJson(
              Map<String, dynamic>.from(rawProcessing),
            )
          : rawProcessing,
      resolution: json['resolution'] as String?,
      uri: json['uri'] as String?,
    );
  }

  /// Serializes this [DocumentContent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (processing != null)
      'processing': processing is DocumentStaticMediaProcessing
          ? (processing! as DocumentStaticMediaProcessing).toJson()
          : processing,
    if (resolution != null) 'resolution': resolution,
    if (uri != null) 'uri': uri,
  };
}

/// An audio content block for the Interactions API.
class AudioContent {
  /// Fixed content block discriminator (`'audio'`).
  final String type;

  /// Optional number of audio channels.
  final int? channels;

  /// Optional base64-encoded audio content.
  final String? data;

  /// Optional MIME type of the audio (for example, `'audio/wav'`).
  final String? mimeType;

  /// Optional processing options (`'static'` or [AudioStaticMediaProcessing]).
  final Object? processing;

  /// Optional sample rate of the audio in Hz.
  final int? sampleRate;

  /// Optional URI referencing the audio.
  final String? uri;

  /// Creates an [AudioContent] block.
  ///
  /// [data] may be a pre-encoded base64 [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), which are base64-encoded
  /// automatically via [encodeBase64FileInput].
  AudioContent({
    this.channels,
    Object? data,
    this.mimeType,
    this.processing,
    this.sampleRate,
    this.uri,
    this.type = 'audio',
  }) : data = encodeBase64FileInput(data);

  /// Creates an [AudioContent] block by base64-encoding raw [bytes].
  factory AudioContent.fromBytes({
    required List<int> bytes,
    int? channels,
    String? mimeType,
    Object? processing,
    int? sampleRate,
    String? uri,
  }) => AudioContent(
    channels: channels,
    data: bytes,
    mimeType: mimeType,
    processing: processing,
    sampleRate: sampleRate,
    uri: uri,
  );

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates an [AudioContent] from a JSON map.
  factory AudioContent.fromJson(Map<String, dynamic> json) {
    final rawChannels = json['channels'];
    final rawSampleRate = json['sample_rate'] ?? json['sampleRate'];
    final rawProcessing = json['processing'];
    return AudioContent(
      type: (json['type'] as String?) ?? 'audio',
      channels: rawChannels is num ? rawChannels.toInt() : null,
      data: json['data'],
      mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      processing: rawProcessing is Map
          ? AudioStaticMediaProcessing.fromJson(
              Map<String, dynamic>.from(rawProcessing),
            )
          : rawProcessing,
      sampleRate: rawSampleRate is num ? rawSampleRate.toInt() : null,
      uri: json['uri'] as String?,
    );
  }

  /// Serializes this [AudioContent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (channels != null) 'channels': channels,
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (processing != null)
      'processing': processing is AudioStaticMediaProcessing
          ? (processing! as AudioStaticMediaProcessing).toJson()
          : processing,
    if (sampleRate != null) 'sample_rate': sampleRate,
    if (uri != null) 'uri': uri,
  };
}

/// A video content block for the Interactions API.
class VideoContent {
  /// Fixed content block discriminator (`'video'`).
  final String type;

  /// Optional base64-encoded video content.
  final String? data;

  /// Optional MIME type of the video (for example, `'video/mp4'`).
  final String? mimeType;

  /// Optional user-defined name for this content block.
  final String? name;

  /// Optional processing options (`'static'`, `'agentic'`, `'auto'`, or [StaticMediaProcessing]).
  final Object? processing;

  /// Optional media sampling resolution.
  final String? resolution;

  /// Optional URI referencing the video.
  final String? uri;

  /// Creates a [VideoContent] block.
  ///
  /// [data] may be a pre-encoded base64 [String] or raw binary bytes
  /// (`List<int>`, `Uint8List`, `ByteData`), which are base64-encoded
  /// automatically via [encodeBase64FileInput].
  VideoContent({
    Object? data,
    this.mimeType,
    this.name,
    this.processing,
    this.resolution,
    this.uri,
    this.type = 'video',
  }) : data = encodeBase64FileInput(data);

  /// Creates a [VideoContent] block by base64-encoding raw [bytes].
  factory VideoContent.fromBytes({
    required List<int> bytes,
    String? mimeType,
    String? name,
    Object? processing,
    String? resolution,
    String? uri,
  }) => VideoContent(
    data: bytes,
    mimeType: mimeType,
    name: name,
    processing: processing,
    resolution: resolution,
    uri: uri,
  );

  /// Decodes the base64 [data] payload into raw bytes, if present.
  Uint8List? get bytes => data == null ? null : base64Decode(data!);

  /// Creates a [VideoContent] from a JSON map.
  factory VideoContent.fromJson(Map<String, dynamic> json) {
    final rawProcessing = json['processing'];
    return VideoContent(
      type: (json['type'] as String?) ?? 'video',
      data: json['data'],
      mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      name: json['name'] as String?,
      processing: rawProcessing is Map
          ? StaticMediaProcessing.fromJson(
              Map<String, dynamic>.from(rawProcessing),
            )
          : rawProcessing,
      resolution: json['resolution'] as String?,
      uri: json['uri'] as String?,
    );
  }

  /// Serializes this [VideoContent] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (data != null) 'data': data,
    if (mimeType != null) 'mime_type': mimeType,
    if (name != null) 'name': name,
    if (processing != null)
      'processing': processing is StaticMediaProcessing
          ? (processing! as StaticMediaProcessing).toJson()
          : processing,
    if (resolution != null) 'resolution': resolution,
    if (uri != null) 'uri': uri,
  };
}

List<Object> _parseImageAnnotations(List<dynamic> rawAnnotations) {
  return rawAnnotations.map<Object>((item) {
    if (item is ImageMetadata || item is ImageUrlCitation) return item as Object;
    if (item is Map) {
      final map = Map<String, dynamic>.from(item);
      return switch (map['type']) {
        'image_metadata' => ImageMetadata.fromJson(map),
        'url_citation' => ImageUrlCitation.fromJson(map),
        _ => map,
      };
    }
    return item as Object;
  }).toList();
}

Object _serializeImageAnnotation(Object item) {
  if (item is ImageMetadata) {
    return <String, dynamic>{...item.toJson(), 'type': 'image_metadata'};
  }
  if (item is ImageUrlCitation) {
    return item.toJson();
  }
  return item;
}

/// Configuration for image interactions in the Interactions API.
class ImageConfig {
  /// Optional aspect ratio of the generated image (e.g. `'1:1'`, `'16:9'`).
  final String? aspectRatio;

  /// Optional generated image size (e.g. `'512'`, `'1K'`, `'2K'`, `'4K'`, `'8K'`).
  final String? imageSize;

  /// Controls whether the model can generate images of people
  /// (`'allow_all'`, `'allow_adult'`, `'allow_none'`).
  final String? personGeneration;

  /// Controls whether the model can generate images of prominent people
  /// (`'allow'`, `'block'`).
  final String? prominentPeople;

  /// Optional background transparency mode (`'auto'`, `'transparent'`, `'opaque'`).
  final String? background;

  /// Optional image task (`'upscale'`, `'svg_layering'`).
  final String? task;

  /// Creates an [ImageConfig].
  ///
  /// [background] and [task] accept either a wire [String] or an
  /// [ImageBackground] / [ImageTask] enum value.
  ImageConfig({
    this.aspectRatio,
    this.imageSize,
    this.personGeneration,
    this.prominentPeople,
    Object? background,
    Object? task,
  }) : background = _normalizeImageEnumWire(background),
       task = _normalizeImageEnumWire(task);

  static String? _normalizeImageEnumWire(Object? value) {
    if (value == null) return null;
    if (value is ImageBackground) return value.name.toLowerCase();
    if (value is ImageTask) return value.name.toLowerCase();
    return value.toString();
  }

  /// Creates an [ImageConfig] from a JSON map.
  factory ImageConfig.fromJson(Map<String, dynamic> json) => ImageConfig(
    aspectRatio: (json['aspect_ratio'] ?? json['aspectRatio']) as String?,
    imageSize: (json['image_size'] ?? json['imageSize']) as String?,
    personGeneration:
        (json['person_generation'] ?? json['personGeneration']) as String?,
    prominentPeople:
        (json['prominent_people'] ?? json['prominentPeople']) as String?,
    background: json['background'],
    task: json['task'],
  );

  /// Serializes this [ImageConfig] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (aspectRatio != null) 'aspect_ratio': aspectRatio,
    if (imageSize != null) 'image_size': imageSize,
    if (personGeneration != null) 'person_generation': personGeneration,
    if (prominentPeople != null) 'prominent_people': prominentPeople,
    if (background != null) 'background': background,
    if (task != null) 'task': task,
  };
}

/// Configuration for image output format in the Interactions API.
class ImageResponseFormat {
  /// Optional aspect ratio for the image output.
  final String? aspectRatio;

  /// Optional background transparency mode (`'auto'`, `'transparent'`, `'opaque'`).
  final String? background;

  /// Optional delivery mode for the image output.
  final String? delivery;

  /// Optional Cloud Storage URI to write the image output to.
  final String? gcsUri;

  /// Optional size of the image output (`'1K'`, `'2K'`, `'4K'`, `'8K'`).
  final String? imageSize;

  /// Optional MIME type of the image output (`'image/jpeg'`, `'image/png'`).
  final String? mimeType;

  /// Creates an [ImageResponseFormat].
  ImageResponseFormat({
    this.aspectRatio,
    Object? background,
    this.delivery,
    this.gcsUri,
    this.imageSize,
    this.mimeType,
  }) : background = ImageConfig._normalizeImageEnumWire(background);

  /// Creates an [ImageResponseFormat] from a JSON map.
  factory ImageResponseFormat.fromJson(Map<String, dynamic> json) =>
      ImageResponseFormat(
        aspectRatio: (json['aspect_ratio'] ?? json['aspectRatio']) as String?,
        background: json['background'],
        delivery: json['delivery'] as String?,
        gcsUri: (json['gcs_uri'] ?? json['gcsUri']) as String?,
        imageSize: (json['image_size'] ?? json['imageSize']) as String?,
        mimeType: (json['mime_type'] ?? json['mimeType']) as String?,
      );

  /// Serializes this [ImageResponseFormat] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (aspectRatio != null) 'aspect_ratio': aspectRatio,
    if (background != null) 'background': background,
    if (delivery != null) 'delivery': delivery,
    if (gcsUri != null) 'gcs_uri': gcsUri,
    if (imageSize != null) 'image_size': imageSize,
    if (mimeType != null) 'mime_type': mimeType,
  };
}

/// A URL citation annotation for an [ImageContent] block.
class ImageUrlCitation {
  /// Fixed discriminator (`'url_citation'`).
  final String type;

  /// Optional URL of the grounding source.
  final String? url;

  /// Optional title of the grounding source.
  final String? title;

  /// Optional URL of the image from the source used for grounding.
  final String? imageUrl;

  /// Creates an [ImageUrlCitation].
  const ImageUrlCitation({
    this.type = 'url_citation',
    this.url,
    this.title,
    this.imageUrl,
  });

  /// Creates an [ImageUrlCitation] from a JSON map.
  factory ImageUrlCitation.fromJson(Map<String, dynamic> json) =>
      ImageUrlCitation(
        type: (json['type'] as String?) ?? 'url_citation',
        url: json['url'] as String?,
        title: json['title'] as String?,
        imageUrl: (json['image_url'] ?? json['imageUrl']) as String?,
      );

  /// Serializes this [ImageUrlCitation] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (url != null) 'url': url,
    if (title != null) 'title': title,
    if (imageUrl != null) 'image_url': imageUrl,
  };
}

/// Streaming annotation delta emitted for model-generated image content.
class ImageAnnotationDelta {
  /// Fixed discriminator (`'image_annotation_delta'`).
  final String type;

  /// Citation and metadata annotations for model-generated image content.
  final List<Object>? annotations;

  /// Creates an [ImageAnnotationDelta].
  const ImageAnnotationDelta({
    this.type = 'image_annotation_delta',
    this.annotations,
  });

  /// Creates an [ImageAnnotationDelta] from a JSON map.
  factory ImageAnnotationDelta.fromJson(Map<String, dynamic> json) {
    final rawAnnotations = json['annotations'];
    return ImageAnnotationDelta(
      type: (json['type'] as String?) ?? 'image_annotation_delta',
      annotations: rawAnnotations is List
          ? _parseImageAnnotations(rawAnnotations)
          : null,
    );
  }

  /// Serializes this [ImageAnnotationDelta] to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    if (annotations != null)
      'annotations': annotations!.map(_serializeImageAnnotation).toList(),
  };
}
