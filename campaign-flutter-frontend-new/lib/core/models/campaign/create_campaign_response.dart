class CreateCampaignResponse {
  CreateCampaignResponse({
    required this.success,
    this.message,
    this.result,
  });

  factory CreateCampaignResponse.fromJson(final Map<String, dynamic> json) {
    return CreateCampaignResponse(
      success: json['success'] as bool,
      message: json['message'] as String?,
      result: json['result'] != null
          ? CamapignResult.fromJson(json['result'] as Map<String, dynamic>)
          : null,
    );
  }

  final bool success;
  final String? message;
  final CamapignResult? result;
}

class CamapignResult {
  CamapignResult({
    this.draftId,
  });

  factory CamapignResult.fromJson(final Map<String, dynamic> json) {
    return CamapignResult(
      draftId: json['draftId'] as String?,
    );
  }

  final String? draftId;
}
