class AddCampaignTemplateResponse {
  AddCampaignTemplateResponse({this.success, this.message});

  factory AddCampaignTemplateResponse.fromMap(final Map<String, dynamic> map) {
    return AddCampaignTemplateResponse(
      success: map["success"],
      message: map["message"],
    );
  }
  final bool? success;
  final String? message;
}
