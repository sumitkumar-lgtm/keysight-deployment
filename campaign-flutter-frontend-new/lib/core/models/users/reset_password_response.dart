class ResetPasswordResponse {
  ResetPasswordResponse({this.message});

  factory ResetPasswordResponse.fromJson(final Map<String, dynamic> json) {
    return ResetPasswordResponse(
      message: json["message"],
    );
  }
  final String? message;
}