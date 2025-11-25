class UpdateAdminCampaignFieldsResponse {
  UpdateAdminCampaignFieldsResponse({this.success, this.message});

  factory UpdateAdminCampaignFieldsResponse.fromMap(
    final Map<String, dynamic> map,
  ) {
    return UpdateAdminCampaignFieldsResponse(
      success: map["success"],
      message: map["message"],
    );
  }

  final bool? success;
  final String? message;
}
