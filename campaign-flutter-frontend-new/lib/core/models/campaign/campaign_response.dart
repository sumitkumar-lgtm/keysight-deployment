import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/utils/date_parser.dart';
import 'campaign_request.dart';

class CampaignResponse {
  CampaignResponse({required this.success});

  factory CampaignResponse.fromJson(final Map<String, dynamic> json) {
    return CampaignResponse(
      success: json['success'] ?? false,
    );
  }

  final bool? success;
}

class Campaign {
  Campaign({
    required this.id,
    this.fiscalYear,
    this.userId,
    this.primaryCampaign,
    this.topic,
    this.canvasType,
    this.isAdditionalFieldAdded,
    this.parentProgramDescriptor,
    this.additionalCampaignDescriptor,
    this.offerType,
    this.programFamily,
    this.campaignProduct,
    this.product,
    this.offerSubType,
    this.campaignProductSubtype,
    this.primarySalesChannel,
    this.programImplementation,
    this.audience,
    this.marcomLead,
    this.mimUser,
    this.emailGroup,
    this.funnelType,
    this.campaignServices,
    this.campaignSoftware,
    this.numberOfTouches,
    this.campaignSummary,
    this.isTranslationRequired,
    this.languageUsed,
    this.routingInstructions,
    this.plannedStartDate,
    this.customerViewableCampName,
    this.webSiteLink,
    this.eventLocation,
    this.eventStartDate,
    this.eventEndDate,
    this.location,
    this.campaignName,
    this.tactic,
    this.tacticSubType,
    this.status,
    this.draftId,
    this.parentProgram,
    this.campaignEndDate,
    this.campaignPreview,
    this.reason,
    this.reviewBy,
    this.updatedAt,
    this.allowParentEdit,
    this.isDuplicateCampaignName,
  });

  factory Campaign.fromJson(final Map<String, dynamic> json) {
    return Campaign(
      id: json['_id'],
      fiscalYear: json['fiscalYear'],
      userId: json['userId'],
      primaryCampaign: json['primaryCampaign'],
      topic: json['topic'],
      canvasType: json['canvasType'],
      isAdditionalFieldAdded:
          json['isAdditionalFieldAdded'].toString() == "true" ? true : false,
      parentProgramDescriptor: json['parentProgramDescriptor'],
      additionalCampaignDescriptor: json['additionalCampaignDescriptor'],
      offerType: json['offerType'],
      programFamily: json['programFamily'],
      campaignProduct: json['campaignProduct'],
      product: json['product'],
      offerSubType: json['offerSubType'],
      campaignProductSubtype: json['campaignProductSubtype'],
      primarySalesChannel: json['primarySalesChannel'],
      programImplementation: json['programImplementation'],
      audience: json['audience'],
      marcomLead: json['marcomLead'],
      mimUser: json['mimUser'],
      emailGroup: json['emailGroup'],
      funnelType: json['funnelType'],
      campaignServices: json['campaignServices'],
      campaignSoftware: json['campaignSoftware'],
      numberOfTouches: json['numberOfTouches'],
      campaignSummary: json['campaignSummary'],
      isTranslationRequired: json['isTranslationRequired'],
      languageUsed: json['languageUsed'],
      routingInstructions: json['routingInstructions'],
      plannedStartDate: extractDate(json['plannedStartDate']),
      customerViewableCampName: json['customerViewableCampName'],
      webSiteLink: json['webSiteLink'],
      eventLocation: json['eventLocation'],
      eventStartDate: extractDate(json['eventStartDate']),
      eventEndDate: extractDate(json['eventEndDate']),
      location:
          json['location'] != null ? Location.fromJson(json['location']) : null,
      campaignName: json['campaignName'],
      tactic: json['tactic'],
      tacticSubType: json['tacticSubType'],
      status: json['status'],
      draftId: json['draftId'],
      parentProgram: json['parentProgram'],
      campaignEndDate: json['campaignEndDate'],
      campaignPreview: json['campaignPreview'],
      reason: json['reason'],
      reviewBy: json['reviewBy'],
      updatedAt: json['updatedAt'],
      allowParentEdit: json['allowParentEdit'],
      isDuplicateCampaignName:
          "${json['isDuplicateCampaignName']}" == "true" ? true : false,
    );
  }

  final String id;
  final String? fiscalYear;
  final String? userId;
  final String? primaryCampaign;
  final String? topic;
  final String? canvasType;
  final bool? isAdditionalFieldAdded;
  final String? parentProgramDescriptor;
  final String? additionalCampaignDescriptor;
  final String? offerType;
  final String? programFamily;
  final String? campaignProduct;
  final String? product;
  final String? offerSubType;
  final String? campaignProductSubtype;
  final String? primarySalesChannel;
  final String? programImplementation;
  final String? audience;
  final String? marcomLead;
  final String? mimUser;
  final String? emailGroup;
  final String? funnelType;
  final String? campaignServices;
  final String? campaignSoftware;
  final int? numberOfTouches;
  final String? campaignSummary;
  final bool? isTranslationRequired;
  final String? languageUsed;
  final String? routingInstructions;
  final String? plannedStartDate;
  final String? customerViewableCampName;
  final String? webSiteLink;
  final String? eventLocation;
  final String? eventStartDate;
  final String? eventEndDate;
  final Location? location;
  final String? campaignName;
  final String? tactic;
  final String? tacticSubType;
  final String? status;
  final String? draftId;
  final String? parentProgram;
  final String? campaignEndDate;
  final String? campaignPreview;
  final String? reason;
  final String? reviewBy;
  final String? updatedAt;
  final bool? allowParentEdit;
  final bool? isDuplicateCampaignName;

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      '_id': id,
    };

    void putIfNotNull(final String key, final dynamic value) {
      if (value != null) data[key] = value;
    }

    putIfNotNull('fiscalYear', fiscalYear);
    putIfNotNull('userId', userId);
    putIfNotNull('primaryCampaign', primaryCampaign);
    putIfNotNull('topic', topic);
    putIfNotNull('canvasType', canvasType);
    putIfNotNull('isAdditionalFieldAdded', isAdditionalFieldAdded);
    putIfNotNull('parentProgramDescriptor', parentProgramDescriptor);
    putIfNotNull('additionalCampaignDescriptor', additionalCampaignDescriptor);
    putIfNotNull('offerType', offerType);
    putIfNotNull('programFamily', programFamily);
    putIfNotNull('campaignProduct', campaignProduct);
    putIfNotNull('product', product);
    putIfNotNull('offerSubType', offerSubType);
    putIfNotNull('campaignProductSubtype', campaignProductSubtype);
    putIfNotNull('primarySalesChannel', primarySalesChannel);
    putIfNotNull('programImplementation', programImplementation);
    putIfNotNull('audience', audience);
    putIfNotNull('marcomLead', marcomLead);
    putIfNotNull('mimUser', mimUser);
    putIfNotNull('emailGroup', emailGroup);
    putIfNotNull('funnelType', funnelType);
    putIfNotNull('campaignServices', campaignServices);
    putIfNotNull('campaignSoftware', campaignSoftware);
    putIfNotNull('numberOfTouches', numberOfTouches);
    putIfNotNull('campaignSummary', campaignSummary);
    putIfNotNull('isTranslationRequired', isTranslationRequired);
    if (languageUsed != null && languageUsed!.isNotEmpty) {
      data['languageUsed'] = languageUsed;
    }
    putIfNotNull('routingInstructions', routingInstructions);
    putIfNotNull('plannedStartDate', plannedStartDate);
    putIfNotNull('customerViewableCampName', customerViewableCampName);
    putIfNotNull('webSiteLink', webSiteLink);
    putIfNotNull('eventLocation', eventLocation);
    putIfNotNull('eventStartDate', eventStartDate);
    putIfNotNull('eventEndDate', eventEndDate);
    putIfNotNull('location', location?.toJson());
    putIfNotNull('campaignName', campaignName);
    putIfNotNull('tactic', tactic);
    putIfNotNull('tacticSubType', tacticSubType);
    putIfNotNull('status', status);
    putIfNotNull('draftId', draftId);
    putIfNotNull('parentProgram', parentProgram);
    putIfNotNull('reason', reason);
    putIfNotNull('reviewBy', reviewBy);
    putIfNotNull('updatedAt', updatedAt);
    putIfNotNull('campaignEndDate', campaignEndDate);
    putIfNotNull('campaignPreview', campaignPreview);
    putIfNotNull('allowParentEdit', allowParentEdit);
    return data;
  }

  Map<String, dynamic> toJsonPayload({
    final bool draftUse = true,
    final bool canvasTypeUse = true,
    final bool isAdditionalFieldAdded = true,
  }) {
    final data = <String, dynamic>{};

    void putIfNotNull(final String key, final dynamic value) {
      if (value != null) data[key] = value;
    }

    putIfNotNull('_id', id);
    putIfNotNull('offerType', offerType);
    putIfNotNull('fiscalYear', fiscalYear);
    // putIfNotNull('userId', userId);
    putIfNotNull('primaryCampaign', primaryCampaign);
    putIfNotNull('topic', topic);
    if (canvasTypeUse) putIfNotNull('canvasType', canvasType);
    if (isAdditionalFieldAdded) {
      putIfNotNull('isAdditionalFieldAdded', isAdditionalFieldAdded);
    }
    putIfNotNull('parentProgramDescriptor', parentProgramDescriptor);
    putIfNotNull('additionalCampaignDescriptor', additionalCampaignDescriptor);
    putIfNotNull('offerType', offerType);
    putIfNotNull('programFamily', programFamily);
    putIfNotNull('campaignProduct', campaignProduct);
    putIfNotNull('product', product);
    putIfNotNull('offerSubType', offerSubType);
    putIfNotNull('campaignProductSubtype', campaignProductSubtype);
    putIfNotNull('primarySalesChannel', primarySalesChannel);
    putIfNotNull('programImplementation', programImplementation);
    putIfNotNull('audience', audience);
    putIfNotNull('marcomLead', marcomLead);
    putIfNotNull('mimUser', mimUser);
    putIfNotNull('emailGroup', emailGroup);
    putIfNotNull('funnelType', funnelType);
    putIfNotNull('campaignServices', campaignServices);
    putIfNotNull('campaignSoftware', campaignSoftware);
    putIfNotNull('numberOfTouches', numberOfTouches);
    putIfNotNull('campaignSummary', campaignSummary);
    putIfNotNull('isTranslationRequired', isTranslationRequired);
    if (languageUsed != null && languageUsed!.isNotEmpty) {
      data['languageUsed'] = languageUsed;
    }
    putIfNotNull('routingInstructions', routingInstructions);
    putIfNotNull('plannedStartDate', plannedStartDate);
    putIfNotNull('customerViewableCampName', customerViewableCampName);
    putIfNotNull('webSiteLink', webSiteLink);
    putIfNotNull('eventLocation', eventLocation);
    putIfNotNull('eventStartDate', eventStartDate);
    putIfNotNull('eventEndDate', eventEndDate);
    putIfNotNull('location', location?.toJson());
    putIfNotNull('campaignName', campaignName);
    putIfNotNull('tactic', tactic);
    putIfNotNull('tacticSubType', tacticSubType);
    putIfNotNull('status', status);
    putIfNotNull('reason', reason);
    putIfNotNull('reviewBy', reviewBy);
    putIfNotNull('updatedAt', updatedAt);
    putIfNotNull('campaignEndDate', campaignEndDate);
    if (draftUse) putIfNotNull('draftId', draftId);
    putIfNotNull('campaignPreview', campaignPreview);
    putIfNotNull('allowParentEdit', allowParentEdit);

    return data;
  }

  Campaign copyWith({
    final String? id,
    final String? fiscalYear,
    final String? userId,
    final String? primaryCampaign,
    final String? topic,
    final String? canvasType,
    final bool? isAdditionalFieldAdded,
    final String? parentProgramDescriptor,
    final String? additionalCampaignDescriptor,
    final String? offerType,
    final String? programFamily,
    final String? campaignProduct,
    final String? product,
    final String? offerSubType,
    final String? campaignProductSubtype,
    final String? primarySalesChannel,
    final String? programImplementation,
    final String? audience,
    final String? marcomLead,
    final String? mimUser,
    final String? emailGroup,
    final String? funnelType,
    final String? campaignServices,
    final String? campaignSoftware,
    final int? numberOfTouches,
    final String? campaignSummary,
    final bool? isTranslationRequired,
    final String? languageUsed,
    final String? routingInstructions,
    final String? plannedStartDate,
    final String? customerViewableCampName,
    final String? webSiteLink,
    final String? eventLocation,
    final String? eventStartDate,
    final String? eventEndDate,
    final Location? location,
    final String? campaignName,
    final String? tactic,
    final String? tacticSubType,
    final String? status,
    final String? draftId,
    final bool? isSubmitted,
    final String? parentProgram,
    final String? campaignEndDate,
    final String? campaignPreview,
    final String? reason,
    final String? reviewBy,
    final String? updatedAt,
    final bool? allowParentEdit,
    final bool? isDuplicateCampaignName,
  }) {
    return Campaign(
      id: id ?? this.id,
      fiscalYear: fiscalYear ?? this.fiscalYear,
      userId: userId ?? this.userId,
      primaryCampaign: primaryCampaign ?? this.primaryCampaign,
      topic: topic ?? this.topic,
      canvasType: canvasType ?? this.canvasType,
      isAdditionalFieldAdded:
          isAdditionalFieldAdded ?? this.isAdditionalFieldAdded,
      parentProgramDescriptor:
          parentProgramDescriptor ?? this.parentProgramDescriptor,
      additionalCampaignDescriptor:
          additionalCampaignDescriptor ?? this.additionalCampaignDescriptor,
      offerType: offerType ?? this.offerType,
      programFamily: programFamily ?? this.programFamily,
      campaignProduct: campaignProduct ?? this.campaignProduct,
      product: product ?? this.product,
      offerSubType: offerSubType ?? this.offerSubType,
      campaignProductSubtype:
          campaignProductSubtype ?? this.campaignProductSubtype,
      primarySalesChannel: primarySalesChannel ?? this.primarySalesChannel,
      programImplementation:
          programImplementation ?? this.programImplementation,
      audience: audience ?? this.audience,
      marcomLead: marcomLead ?? this.marcomLead,
      mimUser: mimUser ?? this.mimUser,
      emailGroup: emailGroup ?? this.emailGroup,
      funnelType: funnelType ?? this.funnelType,
      campaignServices: campaignServices ?? this.campaignServices,
      campaignSoftware: campaignSoftware ?? this.campaignSoftware,
      numberOfTouches: numberOfTouches ?? this.numberOfTouches,
      campaignSummary: campaignSummary ?? this.campaignSummary,
      isTranslationRequired:
          isTranslationRequired ?? this.isTranslationRequired,
      languageUsed: languageUsed ?? this.languageUsed,
      routingInstructions: routingInstructions ?? this.routingInstructions,
      plannedStartDate: plannedStartDate ?? this.plannedStartDate,
      customerViewableCampName:
          customerViewableCampName ?? this.customerViewableCampName,
      webSiteLink: webSiteLink ?? this.webSiteLink,
      eventLocation: eventLocation ?? this.eventLocation,
      eventStartDate: eventStartDate ?? this.eventStartDate,
      eventEndDate: eventEndDate ?? this.eventEndDate,
      location: location ?? this.location,
      campaignName: campaignName ?? this.campaignName,
      tactic: tactic ?? this.tactic,
      tacticSubType: tacticSubType ?? this.tacticSubType,
      status: status ?? this.status,
      draftId: draftId ?? this.draftId,
      parentProgram: parentProgram ?? this.parentProgram,
      campaignEndDate: campaignEndDate ?? this.campaignEndDate,
      campaignPreview: campaignPreview ?? this.campaignPreview,
      reason: reason ?? this.reason,
      reviewBy: reviewBy ?? this.reviewBy,
      updatedAt: updatedAt ?? this.updatedAt,
      allowParentEdit: allowParentEdit ?? this.allowParentEdit,
      isDuplicateCampaignName:
          isDuplicateCampaignName ?? this.isDuplicateCampaignName,
    );
  }

  AdditionalCampaignFormDetailsModel toAdditionalCampaignFormDetailsModel() {
    return AdditionalCampaignFormDetailsModel(
      campaignId: id,
      campaignName: campaignName,
      campaignNameWithAsterisk: campaignName,
      offerType: offerType,
      offerTypeAsteriskValue: offerType,
      offerSubtype: offerSubType,
      routingInstructions: routingInstructions,
      productType: campaignProduct,
      productSubtype: campaignProductSubtype,
      product: product,
      campaignSoftware: campaignSoftware,
      campaignService: campaignServices,
      primarySalesChannel: primarySalesChannel,
      funnelType: funnelType,
      plannedStartDate: plannedStartDate?.split("T").first,
      customerViewableCampName: customerViewableCampName,
      campaignSummary: campaignSummary,
      websiteLink: webSiteLink,
      eventLocation: eventLocation,
      eventStartDate: eventStartDate?.split("T").first,
      eventEndDate: eventEndDate?.split("T").first,
      additionalCampaignDescriptor: additionalCampaignDescriptor,
      additionalCampaignDescriptorAsteriskValue: additionalCampaignDescriptor,
      emailGroup: emailGroup,
      campaignEndDate: campaignEndDate?.split("T").first,
      isAdditionalFieldAdded: isAdditionalFieldAdded ?? false,
      campaignPreview: campaignPreview,
    );
  }
}
