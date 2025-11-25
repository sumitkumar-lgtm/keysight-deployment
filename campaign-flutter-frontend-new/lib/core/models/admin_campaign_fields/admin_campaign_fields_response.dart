class AdminCampaignFieldsResponse {
  AdminCampaignFieldsResponse({this.success, this.data});

  factory AdminCampaignFieldsResponse.fromJson(
    final Map<String, dynamic> json,
  ) {
    return AdminCampaignFieldsResponse(
      success: json["success"],
      data: json["data"] != null
          ? (json["data"] as List)
              .map((final data) => CampaignField.fromMap(data))
              .toList()
          : [],
    );
  }

  final bool? success;
  final List<CampaignField>? data;

  FieldValidationData findByField(final String field) {
    if (data == null || data!.isEmpty) {
      return FieldValidationData(isRequired: false, isInclude: false);
    }

    try {
      final fieldData = data!.firstWhere((final element) {
        return element.field == field;
      });

      return FieldValidationData(
        isRequired: fieldData.isRequired ?? false,
        isInclude: fieldData.isInclude ?? false,
      );
    } on Exception catch (_) {
      return FieldValidationData(isRequired: false, isInclude: false);
    }
  }
}

class FieldValidationData {
  FieldValidationData({required this.isRequired, required this.isInclude});
  final bool isRequired;
  final bool isInclude;
}

class CampaignField {
  CampaignField({
    this.id,
    this.field,
    this.fieldType,
    this.description,
    this.fieldColumn,
    this.isInclude,
    this.isRequired,
    this.isAdminUsed,
    this.isFieldNameUpdatable,
    this.dependency,
    this.valuesDependOn,
  });

  factory CampaignField.fromMap(final Map<String, dynamic> map) {
    return CampaignField(
      id: map["_id"],
      field: map["field"],
      fieldType: map["fieldType"],
      description: map["description"],
      fieldColumn: map["fieldColumn"],
      isInclude: map["isInclude"],
      isRequired: map["isRequired"],
      isAdminUsed: map["isAdminUsed"],
      isFieldNameUpdatable: map['isFieldNameUpdatable'],
      dependency: map['dependency'] ?? "",
      valuesDependOn: map['valuesDependOn'] ?? "",
    );
  }

  final String? id;
  final String? field;
  final String? fieldType;
  final String? description;
  final String? fieldColumn;
  bool? isInclude;
  bool? isRequired;
  final bool? isAdminUsed;
  final bool? isFieldNameUpdatable;
  final String? dependency;
  final String? valuesDependOn;

  Map<String, dynamic> toMap() {
    return {
      "field": field,
      "isInclude": isInclude,
      "isRequired": isRequired,
      "isFieldNameUpdatable": isFieldNameUpdatable,
    };
  }

  CampaignField copyWith({
    final String? id,
    final String? field,
    final String? fieldType,
    final String? description,
    final String? fieldColumn,
    final bool? isInclude,
    final bool? isRequired,
    final bool? isAdminUsed,
    final bool? isFieldNameUpdatable,
    final String? dependency,
    final String? valuesDependOn,
  }) {
    return CampaignField(
      id: id ?? this.id,
      field: field ?? this.field,
      fieldType: fieldType ?? this.fieldType,
      description: description ?? this.description,
      fieldColumn: fieldColumn ?? this.fieldColumn,
      isInclude: isInclude ?? this.isInclude,
      isRequired: isRequired ?? this.isRequired,
      isAdminUsed: isAdminUsed ?? this.isAdminUsed,
      isFieldNameUpdatable: isFieldNameUpdatable ?? this.isFieldNameUpdatable,
      dependency: dependency ?? this.dependency,
      valuesDependOn: valuesDependOn ?? this.valuesDependOn,
    );
  }
}
