class UpdateCampaignTemplateResponse {
  UpdateCampaignTemplateResponse({this.success, this.message});

  factory UpdateCampaignTemplateResponse.fromMap(
    final Map<String, dynamic> map,
  ) {
    return UpdateCampaignTemplateResponse(
      success: map["success"],
      message: map["message"],
    );
  }
  final bool? success;
  final String? message;
}
