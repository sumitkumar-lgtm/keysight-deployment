class CampaignUpdateRequest {
  CampaignUpdateRequest({
    this.status,
    this.campaignId,
    this.reason,
    this.emailSpecialist,
    this.webinarSpecialist,
    this.campaignEndDate,
  });

  final String? status;
  final String? campaignId;
  final String? reason;
  final String? emailSpecialist;
  final String? webinarSpecialist;
  final String? campaignEndDate;

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> params = {};

    if (status != null && status != "all") {
      params['status'] = status;
    }

    if (campaignId != null) {
      params['_id'] = campaignId;
    }

    if (reason != null) {
      params['reason'] = reason;
    }

    if (emailSpecialist != null) {
      params['emailSpecialist'] = emailSpecialist;
    }
    if (webinarSpecialist != null) {
      params['webinarSpecialist'] = webinarSpecialist;
    }
    if (campaignEndDate != null) {
      params['campaignEndDate'] = campaignEndDate;
    }

    return params;
  }

  CampaignUpdateRequest copyWith({
    final String? status,
    final String? campaignId,
    final String? reason,
    final String? emailSpecialist,
    final String? webinarSpecialist,
    final String? campaignEndDate,
  }) {
    return CampaignUpdateRequest(
      status: status ?? this.status,
      campaignId: campaignId ?? this.campaignId,
      reason: reason ?? this.reason,
      emailSpecialist: emailSpecialist ?? this.emailSpecialist,
      webinarSpecialist: webinarSpecialist ?? this.webinarSpecialist,
      campaignEndDate: campaignEndDate ?? this.campaignEndDate,
    );
  }
}
