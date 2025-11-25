class CampaignTemplateResponse {
  CampaignTemplateResponse({this.message, this.success, this.customTemplate});

  CampaignTemplateResponse.fromJson(final Map<String, dynamic> json) {
    message = json['message'];
    success = json['success'];
    if (json['result'] != null) {
      customTemplate = <CustomTemplate>[];
      json['result'].forEach((final v) {
        customTemplate!.add(CustomTemplate.fromJson(v));
      });
    }
  }

  String? message;
  bool? success;
  List<CustomTemplate>? customTemplate;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['success'] = success;
    if (customTemplate != null) {
      data['result'] = customTemplate!.map((final v) => v.toJson()).toList();
    }
    return data;
  }
}

class CustomTemplate {
  CustomTemplate({
    this.sId,
    this.campaignId,
    this.campaignTemplate,
    this.description,
    this.iV,
    this.createdAt,
    this.updatedAt,
    this.region,
    this.touches,
    this.isEnabled,
  });

  CustomTemplate.fromJson(final Map<String, dynamic> json) {
    sId = json['_id'];
    campaignId = json['campaignId'];
    campaignTemplate = json['campaignTemplate'];
    description = json['description'];
    iV = json['__v'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    region = json['region'];
    touches = json['numberOfTouches'];
    isEnabled = json['isEnabled'];
  }

  String? sId;
  String? campaignId;
  String? campaignTemplate;
  String? description;
  int? iV;
  String? createdAt;
  String? updatedAt;
  String? region;
  dynamic touches;
  bool? isEnabled;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['campaignId'] = campaignId;
    data['campaignTemplate'] = campaignTemplate;
    data['description'] = description;
    data['__v'] = iV;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['region'] = region;
    data['numberOfTouches'] = touches;
    data['isEnabled'] = isEnabled;
    return data;
  }
}
