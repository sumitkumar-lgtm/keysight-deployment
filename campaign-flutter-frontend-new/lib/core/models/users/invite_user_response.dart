class InviteUserResponse {
  InviteUserResponse({
    required this.message,
    required this.success,
  });

  factory InviteUserResponse.fromMap(final Map<String, dynamic> map) {
    return InviteUserResponse(
      message: map['result']['message'] as String,
      success: map['success'] as bool,
    );
  }
  final String message;
  final bool success;
}