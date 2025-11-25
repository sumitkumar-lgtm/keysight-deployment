class SuccessResponse {
  SuccessResponse({
    required this.success,
    this.message,
  });

  factory SuccessResponse.fromJson(final Map<String, dynamic> json) {
    return SuccessResponse(
      success: json['success'] as bool,
      message: json['message'] as String?,
    );
  }
  final bool success;
  final String? message;
}
