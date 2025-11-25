import 'package:campaign_flutter_frontend/core/models/campaign/campaign_request.dart';

class CampaignListResponse {
  CampaignListResponse({
    required this.success,
    this.message,
    required this.campaigns,
    required this.totalDocs,
    required this.limit,
    required this.totalPages,
    required this.page,
    required this.assignedReviewers,
    this.adminConfig,
  });

  factory CampaignListResponse.fromJson(final dynamic json) {
    final List<Campaigns> flattenedCampaigns = [];
    AdminConfig? adminConfig;

    final result = json['result'];

    if (result is Map<String, dynamic> && result.containsKey('adminConfig')) {
      final adminsConfig = result['adminConfig'];
      adminConfig = AdminConfig.fromJson(adminsConfig);
    }

    if (result is Map<String, dynamic> &&
        result.containsKey('campaignResult')) {
      final campaignResult = result['campaignResult'];

      if (campaignResult is List) {
        for (final campaign in campaignResult) {
          if (campaign is Map<String, dynamic>) {
            final parentProgram = campaign['parentProgram'] ?? '';
            flattenedCampaigns.add(Campaigns.fromJson(campaign, parentProgram));
          }
        }
      } else if (campaignResult is Map<String, dynamic>) {
        campaignResult.forEach((final parentProgram, final campaignList) {
          if (campaignList is List) {
            final items = campaignList
                .whereType<Map<String, dynamic>>()
                .map((final e) => Campaigns.fromJson(e, parentProgram))
                .toList();
            flattenedCampaigns.addAll(items);
          }
        });
      }

      return CampaignListResponse(
        adminConfig: adminConfig,
        success: json['success'] ?? false,
        message: json['message'],
        campaigns: flattenedCampaigns,
        totalDocs: result['totalDocs'] as int? ?? flattenedCampaigns.length,
        limit: result['limit'] as int? ?? flattenedCampaigns.length,
        totalPages: result['totalPages'] as int? ?? 1,
        page: result['page'] as int? ?? 1,
        assignedReviewers: [],
      );
    } else if (result is Map<String, dynamic> && result.containsKey('_id')) {
      final parentProgram = result['parentProgram'] ?? '';
      flattenedCampaigns.add(Campaigns.fromJson(result, parentProgram));

      return CampaignListResponse(
        adminConfig: adminConfig,
        success: json['success'] ?? false,
        message: json['message'],
        campaigns: flattenedCampaigns,
        assignedReviewers: (result['assignedReviewers'] != null)
            ? List<String>.from(result['assignedReviewers'] as List<dynamic>)
            : null,
        totalDocs: 1,
        limit: 1,
        totalPages: 1,
        page: 1,
      );
    }

    return CampaignListResponse(
      adminConfig: adminConfig,
      assignedReviewers: [],
      success: json['success'] ?? false,
      message: json['message'] ?? 'Invalid response',
      campaigns: [],
      totalDocs: 0,
      limit: 0,
      totalPages: 0,
      page: 0,
    );
  }

  final AdminConfig? adminConfig;
  final bool success;
  final String? message;
  final List<Campaigns> campaigns;
  final int totalDocs;
  final List<String>? assignedReviewers;
  final int limit;
  final int totalPages;
  final int page;

  Map<String, dynamic> toJson() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final campaign in campaigns) {
      grouped.putIfAbsent(campaign.parentProgram, () => []);
      grouped[campaign.parentProgram]!
          .add(campaign.toJson(includeParentProgram: false));
    }

    return {
      'adminConfig': adminConfig,
      'success': success,
      'message': message,
      'result': grouped,
      'totalDocs': totalDocs,
      'limit': limit,
      'totalPages': totalPages,
      'page': page,
    };
  }
}

class AdminConfig {
  AdminConfig({
    this.sId,
    this.iV,
    this.createdAt,
    this.lastSyncAt,
    this.lastTriggeredAt,
    this.syncStatus,
    this.updatedAt,
  });

  AdminConfig.fromJson(final Map<String, dynamic> json) {
    sId = json['_id'];
    iV = json['__v'];
    createdAt = json['createdAt'];
    lastSyncAt = json['lastSyncAt'];
    lastTriggeredAt = json['lastTriggeredAt'];
    syncStatus = json['syncStatus'];
    updatedAt = json['updatedAt'];
  }

  String? sId;
  int? iV;
  String? createdAt;
  String? lastSyncAt;
  String? lastTriggeredAt;
  String? syncStatus;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['__v'] = iV;
    data['createdAt'] = createdAt;
    data['lastSyncAt'] = lastSyncAt;
    data['lastTriggeredAt'] = lastTriggeredAt;
    data['syncStatus'] = syncStatus;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class Campaigns {
  Campaigns({
    required this.parentProgram,
    this.campaignPreview,
    this.primaryCampaign,
    this.status,
    this.topic,
    this.startDate,
    this.endDate,
    required this.tactic,
    this.tacticSubType,
    this.numberOfTouches,
    this.emailGroup,
    this.campaignName,
    this.region,
    this.campaignId,
    this.fiscalYear,
    this.userId,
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
    this.funnelType,
    this.campaignServices,
    this.campaignSoftware,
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
    this.draftId,
    this.reason,
    this.reviewBy,
    this.updatedAt,
    this.campaignEndDate,
    this.campaignEloquaId,
    this.allowParentEdit,
    this.canvasType,
    this.isDuplicateCampaignName,
  });

  factory Campaigns.fromJson(
    final Map<String, dynamic> json,
    final String parentProgram,
  ) {
    return Campaigns(
      parentProgram: parentProgram,
      campaignPreview: json['campaignPreview'] as String?,
      primaryCampaign: json['primaryCampaign'] as String?,
      status: json['status'] as String?,
      topic: json['topic'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      tactic: json['tactic'] as String?,
      tacticSubType: json['tacticSubType'] as String?,
      numberOfTouches: json['numberOfTouches']?.toString(),
      emailGroup: json['emailGroup'] as String?,
      campaignName: json['campaignName'] as String?,
      region: json['region'] as String? ?? '',
      campaignId: json['_id'] as String?,
      fiscalYear: json['fiscalYear'],
      userId: json['userId'],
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
      funnelType: json['funnelType'],
      campaignServices: json['campaignServices'],
      campaignSoftware: json['campaignSoftware'],
      campaignSummary: json['campaignSummary'],
      isTranslationRequired: json['isTranslationRequired'],
      languageUsed: json['languageUsed'],
      routingInstructions: json['routingInstructions'],
      plannedStartDate: json['plannedStartDate'],
      customerViewableCampName: json['customerViewableCampName'],
      webSiteLink: json['webSiteLink'],
      eventLocation: json['eventLocation'],
      eventStartDate: json['eventStartDate'],
      eventEndDate: json['eventEndDate'],
      location:
          json['location'] != null ? Location.fromJson(json['location']) : null,
      draftId: json['draftId'],
      reason: json['reason'],
      reviewBy: json['reviewBy'],
      updatedAt: json['updatedAt'],
      campaignEloquaId: json['campaignEloquaId'],
      allowParentEdit: json['allowParentEdit'],
      canvasType: json['canvasType'],
      campaignEndDate: json['campaignEndDate'],
      isDuplicateCampaignName: json['isDuplicateCampaignName'] ?? false,
    );
  }

  final String? primaryCampaign;
  final String? status;
  final String? topic;
  final String? startDate;
  final String? endDate;
  final String? tactic;
  final String? tacticSubType;
  final String? numberOfTouches;
  final String? emailGroup;
  final String? campaignName;
  final String? region;
  final String? campaignId;
  final String? fiscalYear;
  final String? userId;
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
  final String? funnelType;
  final String? campaignServices;
  final String? campaignSoftware;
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
  final String? draftId;
  final String parentProgram;
  final String? reason;
  final String? reviewBy;
  final String? updatedAt;
  final String? campaignEndDate;
  final String? campaignEloquaId;
  final bool? allowParentEdit;
  final String? canvasType;
  final String? campaignPreview;
  final bool? isDuplicateCampaignName;

  Map<String, dynamic> toJson({final bool includeParentProgram = true}) {
    final Map<String, dynamic> data = {};

    void putIfNotNull(final String key, final dynamic value) {
      if (value != null) data[key] = value;
    }

    putIfNotNull('campaignPreview', campaignPreview);
    putIfNotNull('primaryCampaign', primaryCampaign);
    putIfNotNull('status', status);
    putIfNotNull('topic', topic);
    putIfNotNull('startDate', startDate);
    putIfNotNull('endDate', endDate);
    putIfNotNull('tactic', tactic);
    putIfNotNull('tacticSubType', tacticSubType);
    putIfNotNull('numberOfTouches', numberOfTouches);
    putIfNotNull('emailGroup', emailGroup);
    putIfNotNull('campaignName', campaignName);
    putIfNotNull('region', region);
    putIfNotNull('_id', campaignId);
    putIfNotNull('fiscalYear', fiscalYear);
    putIfNotNull('userId', userId);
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
    putIfNotNull('funnelType', funnelType);
    putIfNotNull('campaignServices', campaignServices);
    putIfNotNull('campaignSoftware', campaignSoftware);
    putIfNotNull('campaignSummary', campaignSummary);
    putIfNotNull('isTranslationRequired', isTranslationRequired);
    putIfNotNull('languageUsed', languageUsed);
    putIfNotNull('routingInstructions', routingInstructions);
    putIfNotNull('plannedStartDate', plannedStartDate);
    putIfNotNull('customerViewableCampName', customerViewableCampName);
    putIfNotNull('webSiteLink', webSiteLink);
    putIfNotNull('eventLocation', eventLocation);
    putIfNotNull('eventStartDate', eventStartDate);
    putIfNotNull('eventEndDate', eventEndDate);
    putIfNotNull('draftId', draftId);
    putIfNotNull('reason', reason);
    putIfNotNull('reviewBy', reviewBy);
    putIfNotNull('updatedAt', updatedAt);
    putIfNotNull('campaignEloquaId', campaignEloquaId);
    putIfNotNull('campaignEndDate', campaignEndDate);
    putIfNotNull('canvasType', canvasType);

    if (location != null) {
      data['location'] = location!.toJson();
    }

    if (includeParentProgram) {
      data['parentProgram'] = parentProgram;
    }

    return data;
  }
}
