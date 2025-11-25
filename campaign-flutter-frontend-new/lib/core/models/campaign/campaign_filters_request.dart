class CampaignFiltersRequest {
  CampaignFiltersRequest({
    this.startDate,
    this.endDate,
    this.region,
    this.parentProgram,
    this.tactic,
    this.tacticSubType,
    this.country,
    this.status,
    this.campaignId,
    this.page,
    this.searchQuery,
    this.primaryCampaign,
    this.topic,
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final String? parentProgram;
  final String? tactic;
  final String? tacticSubType;
  final String? region;
  final String? country;
  final String? status;
  final String? campaignId;
  final int? page;
  final String? searchQuery;
  final String? primaryCampaign;
  final String? topic;

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> params = {};

    if (status != null && status != "all") {
      params['status'] = status;
    }

    if (startDate != null) {
      params['startDate'] = startDate!.toUtc().toIso8601String();
    }

    if (endDate != null) {
      params['endDate'] = endDate!.toUtc().toIso8601String();
    }

    if (parentProgram != null) {
      params['parentProgram'] = parentProgram;
    }

    if (tactic != null) {
      params['tactic'] = tactic;
    }

    if (tacticSubType != null) {
      params['tacticSubTypeFilter'] = tacticSubType;
    }

    if (campaignId != null) {
      params['campaignId'] = campaignId;
    }

    if (region != null) {
      params['regionFilter'] = region;
    }

    if (country != null) {
      params['countryFilter'] = country;
    }

    if (page != null) {
      params['page'] = page.toString();
    }

    if (searchQuery != null) {
      params['searchQuery'] = searchQuery;
    }

    if (primaryCampaign != null) {
      params['primaryCampaign'] = primaryCampaign;
    }

    if (topic != null) {
      params['topic'] = topic;
    }

    return params;
  }

  CampaignFiltersRequest copyWith({
    final DateTime? startDate,
    final DateTime? endDate,
    final String? region,
    final String? country,
    final String? status,
    final String? parentProgram,
    final String? tactic,
    final String? tacticSubType,
    final String? campaignId,
    final int? page,
    final String? searchQuery,
    final String? primaryCampaign,
    final String? topic,
  }) {
    return CampaignFiltersRequest(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      region: region ?? this.region,
      country: country ?? this.country,
      status: status ?? this.status,
      parentProgram: parentProgram ?? this.parentProgram,
      tactic: tactic ?? this.tactic,
      tacticSubType: tacticSubType ?? this.tacticSubType,
      campaignId: campaignId ?? this.campaignId,
      page: page ?? this.page,
      searchQuery: searchQuery ?? this.searchQuery,
      primaryCampaign: primaryCampaign ?? this.primaryCampaign,
      topic: topic ?? this.topic,
    );
  }
}
