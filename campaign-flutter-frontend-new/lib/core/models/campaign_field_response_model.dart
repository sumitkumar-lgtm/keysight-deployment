class CampaignFieldResponse {
  CampaignFieldResponse({
    this.dataMap,
    this.dataList,
    this.nestedMap,
    this.listMap,
    this.tacticSubtypeData,
    this.displayCampaignMetaDetails,
    this.displayCampaignMetaDetails2,
  });

  factory CampaignFieldResponse.fromJson(final Map<String, dynamic> json) {
    final dynamic data = json['data'];

    final displayMeta =
        json['displayCampaignMetaDetails'] as Map<String, dynamic>?;

// Unified holder: can be flat or nested
    Map<String, DisplayCampaignMetaDetail>? displayCampaignMetaDetailsflat;
    Map<String, Map<String, DisplayCampaignMetaDetail>>?
        displayCampaignMetaDetailsNested;

    if (displayMeta != null) {
      final firstValue = displayMeta.values.first;

      if (firstValue is Map && firstValue.values.first is Map) {
        // Nested map case
        displayCampaignMetaDetailsNested = {};
        displayMeta.forEach((final outerKey, final innerValue) {
          if (innerValue is Map<String, dynamic>) {
            final innerMap = <String, DisplayCampaignMetaDetail>{};
            innerValue.forEach((final innerKey, final value) {
              if (value is Map<String, dynamic>) {
                innerMap[innerKey] = DisplayCampaignMetaDetail.fromJson(value);
              }
            });
            displayCampaignMetaDetailsNested![outerKey] = innerMap;
          }
        });
      } else {
        // Flat map case
        displayCampaignMetaDetailsflat = displayMeta.map(
          (final key, final value) =>
              MapEntry(key, DisplayCampaignMetaDetail.fromJson(value)),
        );
      }
    }

    if (data is Map) {
      final nestedEntries = <String, Map<String, String>>{};
      final flatEntries = <String, String>{};
      final listEntries = <String, List<String>>{};

      data.forEach((final key, final value) {
        if (value is Map) {
          nestedEntries[key.toString()] = Map<String, String>.from(value);
        } else if (value is List) {
          listEntries[key.toString()] =
              value.map((final e) => e.toString()).toList();
        } else {
          flatEntries[key.toString()] = value.toString();
        }
      });

      return CampaignFieldResponse(
        nestedMap: nestedEntries.isNotEmpty ? nestedEntries : null,
        listMap: listEntries.isNotEmpty ? listEntries : null,
        dataMap: flatEntries.isNotEmpty ? flatEntries : null,
        displayCampaignMetaDetails: displayCampaignMetaDetailsflat,
        displayCampaignMetaDetails2: displayCampaignMetaDetailsNested,
      );
    } else if (data is List) {
      // Detect if it's tacticSubtypeData (complex objects with _id / campaignValues etc.)
      if (data.isNotEmpty && data.first is Map && data.first['_id'] != null) {
        return CampaignFieldResponse(
          tacticSubtypeData:
              data.map((final e) => TacticField.fromJson(e)).toList(),
          displayCampaignMetaDetails: displayCampaignMetaDetailsflat,
          displayCampaignMetaDetails2: displayCampaignMetaDetailsNested,
        );
      }

      return CampaignFieldResponse(
        dataList: data.map((final e) => e.toString()).toList(),
        displayCampaignMetaDetails: displayCampaignMetaDetailsflat,
        displayCampaignMetaDetails2: displayCampaignMetaDetailsNested,
      );
    } else {
      throw Exception('Invalid data format: ${data.runtimeType}');
    }
  }

  final Map<String, String>? dataMap; // simple map
  final List<String>? dataList; // flat list
  final Map<String, Map<String, String>>? nestedMap; // nested map
  final Map<String, List<String>>? listMap; // map of lists
  final List<TacticField>? tacticSubtypeData; // NEW: typed complex data
  final Map<String, DisplayCampaignMetaDetail>? displayCampaignMetaDetails;
  Map<String, Map<String, DisplayCampaignMetaDetail>>?
      displayCampaignMetaDetails2;

  Map<String, dynamic> toJson() {
    final result = <String, dynamic>{};

    if (tacticSubtypeData != null) {
      result['data'] = tacticSubtypeData!.map((final e) => e.toJson()).toList();
    } else if (nestedMap != null) {
      result['data'] = nestedMap;
    } else if (listMap != null) {
      result['data'] = listMap;
    } else if (dataMap != null) {
      result['data'] = dataMap;
    } else if (dataList != null) {
      result['data'] = dataList;
    }

    if (displayCampaignMetaDetails != null) {
      result['displayCampaignMetaDetails'] = displayCampaignMetaDetails!
          .map((final k, final v) => MapEntry(k, v.toJson()));
    }

    return result;
  }
}

class TacticField {
  TacticField({
    required this.id,
    required this.field,
    required this.v,
    required this.campaignValues,
    required this.createdAt,
    required this.updatedAt,
    required this.fieldType,
    required this.isInclude,
    required this.isRequired,
    required this.useBy,
    required this.isAdminUsed,
    required this.displayCampaignValues,
    required this.displayCampaignValuesMap,
  });

  factory TacticField.fromJson(final Map<String, dynamic> json) {
    final campaignValuesJson = json['campaignValues'] as Map<String, dynamic>?;

    final campaignValues = <String, Map<String, CampaignValue>>{};
    campaignValuesJson?.forEach((final outerKey, final innerMap) {
      if (innerMap is Map<String, dynamic>) {
        campaignValues[outerKey] = {};
        innerMap.forEach((final innerKey, final value) {
          campaignValues[outerKey]![innerKey] = CampaignValue.fromJson(
            value as Map<String, dynamic>,
            innerKey,
            json['displayCampaignValues'],
          );
        });
      }
    });

    // Handle displayCampaignMetaDetails separately
    final displayMeta = json['displayCampaignValues'] as Map<String, dynamic>?;

    Map<String, DisplayCampaignMetaDetail>? displayCampaignValues;
    if (displayMeta != null) {
      displayCampaignValues = displayMeta.map(
        (final key, final value) => MapEntry(
          key,
          DisplayCampaignMetaDetail.fromJson(value),
        ),
      );
    }

    return TacticField(
      id: json['_id'] ?? '',
      displayCampaignValues: displayCampaignValues,
      field: json['field'] ?? '',
      v: json['__v'] ?? 0,
      campaignValues: campaignValues,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
      fieldType: json['fieldType'] ?? '',
      isInclude: json['isInclude'] ?? false,
      isRequired: json['isRequired'] ?? false,
      useBy: json['useBy'] ?? '',
      isAdminUsed: json['isAdminUsed'] ?? false,
      displayCampaignValuesMap: json['displayCampaignValues'],
    );
  }

  final String id;
  final String field;
  final int v;
  final Map<String, Map<String, CampaignValue>> campaignValues;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String fieldType;
  final bool isInclude;
  final bool isRequired;
  final String useBy;
  final bool isAdminUsed;
  final Map<String, DisplayCampaignMetaDetail>? displayCampaignValues;
  final Map displayCampaignValuesMap;

  Map<String, dynamic> toJson() => {
        "_id": id,
        "field": field,
        "__v": v,
        "campaignValues": campaignValues.map(
          (final outerKey, final innerMap) => MapEntry(
            outerKey,
            innerMap.map(
              (final innerKey, final value) =>
                  MapEntry(innerKey, value.toJson()),
            ),
          ),
        ),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "fieldType": fieldType,
        "isInclude": isInclude,
        "isRequired": isRequired,
        "useBy": useBy,
        "isAdminUsed": isAdminUsed,
      };
}

class CampaignValue {
  CampaignValue({
    this.displayValue,
    required this.campaignKey,
    required this.name,
    required this.canvases,
    this.isEdit = false,
    this.isNew = false,
    required this.displayCampaignValues,
  });

  factory CampaignValue.fromJson(
    final Map<String, dynamic> json,
    final String campaignKey,
    final Map? displayCampaignValues,
  ) {
    return CampaignValue(
      displayValue: json['displayValue'] ?? '',
      campaignKey: campaignKey,
      name: json['name'] ?? '',
      displayCampaignValues: displayCampaignValues ?? {},
      canvases: (json['canvases'] as List<dynamic>?)
              ?.map((final e) => CanvasItem.fromJson(e))
              .toList() ??
          [],
    );
  }

  final String? displayValue;
  final String campaignKey;
  final String name;
  final bool isEdit;
  final bool isNew;
  final List<CanvasItem> canvases;
  final Map displayCampaignValues;

  CampaignValue copyWith({
    final String? campaignKey,
    final String? name,
    final String? displayValue,
    final bool? isEdit,
    final bool? isNew,
    final List<CanvasItem>? canvases,
    final Map? displayCampaignValues,
  }) {
    return CampaignValue(
      displayValue: displayValue ?? this.displayValue,
      campaignKey: campaignKey ?? this.campaignKey,
      name: name ?? this.name,
      isEdit: isEdit ?? this.isEdit,
      isNew: isNew ?? this.isNew,
      displayCampaignValues:
          displayCampaignValues ?? this.displayCampaignValues,
      canvases: canvases ?? List<CanvasItem>.from(this.canvases),
    );
  }

  Map<String, dynamic> toJson() => {
        "displayValue": displayValue,
        "campaignKey": campaignKey,
        "name": name,
        "canvases": canvases.map((final e) => e.toJson()).toList(),
        "displayCampaignValues": displayCampaignValues,
      };
}

class CanvasItem {
  CanvasItem({
    this.isNew,
    this.oldTypeField,
    required this.type,
    required this.count,
    required this.emailGroup,
    this.optional,
  });

  factory CanvasItem.fromJson(final Map<String, dynamic> json) {
    return CanvasItem(
      oldTypeField: json['oldTypeField'] ?? '',
      type: json['type'] ?? '',
      count: json['count'] ?? 0,
      emailGroup: json['emailGroup'] ?? '',
      optional: json['optional'],
    );
  }

  final bool? isNew;
  final String? oldTypeField;
  final String type;
  final int count;
  final String emailGroup;
  final bool? optional;

  CanvasItem copyWith({
    final String? oldTypeField,
    final String? type,
    final int? count,
    final String? emailGroup,
    final bool? optional,
  }) {
    return CanvasItem(
      oldTypeField: oldTypeField ?? this.oldTypeField,
      type: type ?? this.type,
      count: count ?? this.count,
      emailGroup: emailGroup ?? this.emailGroup,
      optional: optional ?? this.optional,
    );
  }

  Map<String, dynamic> toJson() => {
        if (oldTypeField != null && oldTypeField!.isNotEmpty)
          "oldTypeField": oldTypeField,
        if (type.isNotEmpty) "type": type,
        "count": count,
        if (emailGroup.isNotEmpty) "emailGroup": emailGroup,
        if (optional != null) "optional": optional,
      };
}

class DisplayCampaignMetaDetail {
  DisplayCampaignMetaDetail({
    required this.name,
    required this.isInclude,
  });

  factory DisplayCampaignMetaDetail.fromJson(final Map<String, dynamic> json) {
    return DisplayCampaignMetaDetail(
      name: json['name'] ?? '',
      isInclude: json['isInclude'] ?? false,
    );
  }

  final String name;
  final bool isInclude;

  Map<String, dynamic> toJson() => {
        "name": name,
        "isInclude": isInclude,
      };
}
