class DeleteCampaignTemplateResponse {
  DeleteCampaignTemplateResponse({this.success, this.message});

  factory DeleteCampaignTemplateResponse.fromMap(
    final Map<String, dynamic> map,
  ) {
    return DeleteCampaignTemplateResponse(
      success: map["success"],
      message: map["message"],
    );
  }

  final bool? success;
  final String? message;
}
