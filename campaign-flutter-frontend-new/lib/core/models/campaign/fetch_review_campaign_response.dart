import 'campaign_response.dart';

class FetchReviewCampaignResponse {
  FetchReviewCampaignResponse({
    required this.success,
    this.message,
    required this.reviewResult,
  });

  factory FetchReviewCampaignResponse.fromJson(
    final Map<String, dynamic> json,
  ) {
    return FetchReviewCampaignResponse(
      success: json['success'],
      message: json['message'],
      reviewResult: ReviewResult.fromJson(json['result']),
    );
  }

  final bool success;
  final String? message;
  final ReviewResult reviewResult;
}

class ReviewResult {
  ReviewResult({this.draftTactics});

  factory ReviewResult.fromJson(final Map<String, dynamic> json) {
    return ReviewResult(
      draftTactics: json.map(
        (final outerKey, final outerValue) => MapEntry(
          outerKey,
          (outerValue as Map<String, dynamic>).map(
            (final innerKey, final innerValue) => MapEntry(
              innerKey,
              (innerValue as List)
                  .map((final e) => Campaign.fromJson(e))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }

  final Map<String, Map<String, List<Campaign>>>? draftTactics;

  ReviewResult copyWith({
    final Map<String, Map<String, List<Campaign>>>? draftTactics,
  }) {
    return ReviewResult(
      draftTactics: draftTactics ?? this.draftTactics,
    );
  }
}
