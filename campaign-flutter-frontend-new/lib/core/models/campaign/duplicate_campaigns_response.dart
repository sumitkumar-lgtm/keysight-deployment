import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';

class DuplicateCampaignsResponse {
  DuplicateCampaignsResponse({
    this.success = false,
    this.message,
    this.result,
  });

  factory DuplicateCampaignsResponse.fromJson(final Map<String, dynamic> json) {
    return DuplicateCampaignsResponse(
      success: json['success'] ?? false,
      message: json['message'],
      result: (json['result'] as List<dynamic>?)
              ?.map((final e) => Campaigns.fromJson(e as Map<String, dynamic>, ""))
              .toList() ??
          [],
    );
  }

  final bool success;
  final String? message;
  final List<Campaigns>? result;
}
