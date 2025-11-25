class AddCampaignTemplateRequest {
  AddCampaignTemplateRequest({
    this.campaignId,
    this.campaignTemplate,
    this.description,
    this.region,
    this.isEnabled = true,
  });

  AddCampaignTemplateRequest.fromJson(final Map<String, dynamic> json) {
    campaignId = json['campaignId'];
    campaignTemplate = json['campaignTemplate'];
    description = json['description'];
    region = json['region'];
    isEnabled = json['isEnabled'];
  }

  String? campaignId;
  String? campaignTemplate;
  String? description;
  String? region;
  bool? isEnabled;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['campaignId'] = campaignId;
    data['campaignTemplate'] = campaignTemplate;
    data['description'] = description;
    data['region'] = region;
    data['isEnabled'] = isEnabled;
    return data;
  }
}
