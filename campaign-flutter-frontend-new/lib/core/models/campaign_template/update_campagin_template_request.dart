class UpdateCampaginTemplateRequest {
  UpdateCampaginTemplateRequest({
    this.campaignId,
    this.campaignTemplate,
    this.description,
    this.region,
    this.isEnabled = true,
    this.campaignTemplateId,
  });

  UpdateCampaginTemplateRequest.fromJson(final Map<String, dynamic> json) {
    campaignId = json['campaignId'];
    campaignTemplate = json['campaignTemplate'];
    description = json['description'];
    region = json['region'];
    isEnabled = json['isEnabled'];
    campaignTemplateId = json['campaignTemplateId'];
  }

  String? campaignId;
  String? campaignTemplate;
  String? description;
  String? region;
  bool? isEnabled;
  String? campaignTemplateId;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['campaignId'] = campaignId;
    data['campaignTemplate'] = campaignTemplate;
    data['description'] = description;
    data['region'] = region;
    data['isEnabled'] = isEnabled;
    data['campaignTemplateId'] = campaignTemplateId;
    return data;
  }
}
