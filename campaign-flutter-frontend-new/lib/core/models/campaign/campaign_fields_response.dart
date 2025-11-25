class CampaignFieldsResponse {
  CampaignFieldsResponse({required this.campaignField, required this.success});

  factory CampaignFieldsResponse.fromJson(final Map<String, dynamic> json) {
    return CampaignFieldsResponse(
      campaignField: CampaignFields.fromJson(json['campaignField'] ?? {}),
      success: json['success'] ?? false,
    );
  }

  final bool? success;
  final CampaignFields? campaignField;
}

class CampaignFields {
  CampaignFields({
    this.primaryCampaign,
    this.topic,
    this.programFamily,
    this.offerType,
    this.country,
    this.tactics,
    this.assetType,
    this.region,
    this.fiscalYear,
    this.campaignProducts,
    this.campaignProduct,
    this.campaignProductSubtype,
    this.offerSubtype,
    this.primarySalesChannel,
    this.programImplementation,
    this.segmentUsed,
    this.audience,
    this.marcomImplementationLead,
    this.mIMUser,
    this.emailGroup,
    this.funnelType,
    this.campaignServices,
    this.campaignSoftware,
    this.campaignTopics,
    this.tactic,
    this.campaignTactics,
    this.campaignRegion,
    this.offerTypeToSubTypes,
    this.emailSpecialist,
    this.webinarSpecialist,
    this.parentProgramDescriptor,
    this.tacticSubtype,
    this.numberOfTouches,
    this.routingInstructions,
    this.product,
    this.plannedStartDate,
    this.customerViewableCampName,
    this.campaignSummary,
    this.eventLocationCityState,
    this.eventEndDate,
    this.eventStartDate,
    this.campaignEndDate,
    this.websiteLink,
    this.additionalCampaignDescriptor,
    this.offerSubType,
    this.languageUsedInCampaign,
  });

  factory CampaignFields.fromJson(final Map<String, dynamic> json) {
    return CampaignFields(
      primaryCampaign: MapField.fromJson(json['Primary Campaign'] ?? {}),
      topic: MapField.fromJson(json['Topic'] ?? {}),
      programFamily: ListField.fromJson(json['Program Family'] ?? {}),
      offerType: MapField.fromJson(json['Offer Type'] ?? {}),
      country: MapField.fromJson(json['Country'] ?? {}),
      tactics: ListField.fromJson(json['Tactic'] ?? {}),
      assetType: MapField.fromJson(json['assetTypeMap'] ?? {}),
      region: ListField.fromJson(json['Region'] ?? {}),
      fiscalYear: MapField.fromJson(json['fiscalYearMap'] ?? {}),
      campaignProducts: MapListField.fromJson(json['Campaign Products'] ?? {}),
      campaignProduct: MapFieldValue.fromJson(json['Campaign: Product']),
      campaignProductSubtype:
          ListField.fromJson(json['Campaign Product Sub-Type'] ?? {}),
      offerSubtype: ListField.fromJson(json['Offer Sub-type'] ?? {}),
      primarySalesChannel:
          ListField.fromJson(json['Primary Sales Channel'] ?? {}),
      programImplementation:
          ListField.fromJson(json['Program Implementation'] ?? {}),
      segmentUsed: ListField.fromJson(json['Segment Used'] ?? {}),
      audience: ListField.fromJson(json['Audience'] ?? {}),
      marcomImplementationLead:
          ListField.fromJson(json['Marcom / Implementation Lead'] ?? {}),
      mIMUser: ListField.fromJson(json['MIM User'] ?? {}),
      emailGroup: ListField.fromJson(json['Email Group'] ?? {}),
      funnelType: ListField.fromJson(json['Funnel Type'] ?? {}),
      campaignServices: ListField.fromJson(json['Campaign: Services'] ?? {}),
      campaignSoftware: ListField.fromJson(json['Campaign: Software'] ?? {}),
      campaignTopics: MapMapField.fromJson(json['Campaign Topics'] ?? {}),
      campaignTactics: MapMapField.fromJson(json['Campaign Tactics'] ?? {}),
      tactic: ListField.fromJson(json['Tactic'] ?? {}),
      campaignRegion: MapMapField.fromJson(json['Campaign Region'] ?? {}),
      offerTypeToSubTypes:
          MapListField.fromJson(json['OfferTypeToSubTypes'] ?? {}),
      emailSpecialist: ListField.fromJson(json['Email Specialist'] ?? {}),
      webinarSpecialist: ListField.fromJson(json['Webinar Specialist'] ?? {}),
      parentProgramDescriptor:
          MapField.fromJson(json['Parent Program Descriptor'] ?? {}),
      tacticSubtype: MapFieldValue.fromJson(json['Tactic Subtype'] ?? {}),
      numberOfTouches: MapFieldValue.fromJson(json['Number of touches'] ?? {}),
      routingInstructions:
          MapFieldValue.fromJson(json['Routing Instructions'] ?? {}),
      product: MapFieldValue.fromJson(json['Product']),
      plannedStartDate:
          MapFieldValue.fromJson(json['Planned Start Date'] ?? {}),
      customerViewableCampName:
          MapFieldValue.fromJson(json['Customer viewable Camp Name'] ?? {}),
      campaignSummary: MapFieldValue.fromJson(json['Campaign Summary'] ?? {}),
      eventLocationCityState:
          MapFieldValue.fromJson(json['Event Location (City, State)'] ?? {}),
      eventStartDate: MapFieldValue.fromJson(json['Event Start Date'] ?? {}),
      eventEndDate: MapFieldValue.fromJson(json['Event End Date'] ?? {}),
      campaignEndDate: MapFieldValue.fromJson(json['Campaign End Date'] ?? {}),
      websiteLink: MapFieldValue.fromJson(json['Website Link'] ?? {}),
      additionalCampaignDescriptor:
          MapFieldValue.fromJson(json['Additional Campaign Descriptor'] ?? {}),
      offerSubType: MapFieldValue.fromJson(json['Offer Sub-type'] ?? {}),
      languageUsedInCampaign:
          ListField.fromJson(json['Languages used in Campaign'] ?? {}),
    );
  }

  final MapField? primaryCampaign;
  final MapField? topic;
  final ListField? programFamily;
  final MapField? offerType;
  final MapField? country;
  final ListField? tactics;
  final MapField? assetType;
  final ListField? region;
  final MapField? fiscalYear;
  final MapListField? campaignProducts;
  final MapFieldValue? campaignProduct;
  final ListField? campaignProductSubtype;
  final ListField? offerSubtype;
  final ListField? primarySalesChannel;
  final ListField? programImplementation;
  final ListField? segmentUsed;
  final ListField? marcomImplementationLead;
  final ListField? mIMUser;
  final ListField? emailGroup;
  final ListField? funnelType;
  final ListField? campaignServices;
  final ListField? campaignSoftware;
  final MapMapField? campaignTopics;
  final ListField? tactic;
  final MapMapField? campaignTactics;
  final MapMapField? campaignRegion;
  final MapListField? offerTypeToSubTypes;
  final ListField? emailSpecialist;
  final ListField? webinarSpecialist;
  final MapField? parentProgramDescriptor;
  final ListField? audience;
  final MapFieldValue? tacticSubtype;
  final MapFieldValue? numberOfTouches;
  final MapFieldValue? routingInstructions;
  final MapFieldValue? product;
  final MapFieldValue? plannedStartDate;
  final MapFieldValue? customerViewableCampName;
  final MapFieldValue? campaignSummary;
  final MapFieldValue? eventLocationCityState;
  final MapFieldValue? eventStartDate;
  final MapFieldValue? eventEndDate;
  final MapFieldValue? campaignEndDate;
  final MapFieldValue? websiteLink;
  final MapFieldValue? additionalCampaignDescriptor;
  final MapFieldValue? offerSubType;
  final ListField? languageUsedInCampaign;
}

class MapField {
  MapField({
    this.isInclude,
    this.isRequired,
    this.fieldColumn,
    this.values,
    this.description,
  });

  factory MapField.fromJson(final Map<String, dynamic> json) {
    return MapField(
      isInclude: json['isInclude'] ?? false,
      fieldColumn: json['fieldColumn'] ?? "",
      isRequired: json['isRequired'] ?? false,
      values: (json['value'] as Map<String, dynamic>?)
          ?.map((final k, final v) => MapEntry(k, v.toString())),
      description: json["description"],
    );
  }

  bool? isInclude;
  bool? isRequired;
  String? fieldColumn;
  Map<String, dynamic>? values;
  String? description;
}

class MapFieldValue {
  MapFieldValue({
    this.isInclude,
    this.isRequired,
    this.fieldColumn,
    this.description,
  });

  factory MapFieldValue.fromJson(final Map<String, dynamic> json) {
    return MapFieldValue(
      isInclude: json['isInclude'] ?? true,
      isRequired: json['isRequired'] ?? false,
      fieldColumn: json['fieldColumn'] ?? '',
      description: json['description'],
    );
  }
  bool? isInclude;
  bool? isRequired;
  String? fieldColumn;
  String? description;
}

class MapMapField {
  MapMapField({
    this.isInclude,
    this.isRequired,
    this.fieldColumn,
    this.values,
  });

  factory MapMapField.fromJson(final Map<String, dynamic> json) {
    return MapMapField(
      isInclude: json['isInclude'] ?? true,
      isRequired: json['isRequired'] ?? false,
      fieldColumn: json['fieldColumn'] ?? '',
      values: json['value'] == null
          ? null
          : Map<String, Map<String, String>?>.from(
              json['value'].map(
                (final key, final value) => MapEntry(
                  key,
                  value is Map ? Map<String, String>.from(value) : null,
                ),
              ),
            ),
    );
  }

  bool? isInclude;
  bool? isRequired;
  String? fieldColumn;
  Map<String, Map<String, String>?>? values;
}

class MapListField {
  MapListField({
    this.isInclude,
    this.isRequired,
    this.fieldColumn,
    this.values,
  });

  factory MapListField.fromJson(final Map<String, dynamic> json) {
    return MapListField(
      isInclude: json['isInclude'] ?? true,
      isRequired: json['isRequired'] ?? false,
      fieldColumn: json['fieldColumn'] ?? '',
      values: json['value'] == null
          ? null
          : Map<String, List<String>?>.from(
              json['value'].map(
                (final key, final value) => MapEntry(
                  key,
                  value is List ? List<String>.from(value) : null,
                ),
              ),
            ),
    );
  }

  bool? isInclude;
  bool? isRequired;
  String? fieldColumn;
  Map<String, List<String>?>? values;
}

class ListField {
  ListField({
    this.isInclude,
    this.isRequired,
    this.fieldColumn,
    this.values,
    this.description,
  });

  factory ListField.fromJson(final Map<String, dynamic> json) {
    return ListField(
      isInclude: json['isInclude'] ?? true,
      isRequired: json['isRequired'] ?? false,
      fieldColumn: json['fieldColumn'] ?? '',
      values: json['value'] == null ? null : List.from(json['value']),
      description: json['description'],
    );
  }

  bool? isInclude;
  bool? isRequired;
  String? fieldColumn;
  List<String>? values;
  String? description;
}
