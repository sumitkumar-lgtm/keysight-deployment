class LogoutResponse {
  LogoutResponse({this.message, this.success});

  factory LogoutResponse.fromMap(final Map<String, dynamic> map) {
    return LogoutResponse(
      message: map['message'] as String?,
      success: map['success'] as bool?,
    );
  }
  final String? message;
  final bool? success;

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['success'] = success;
    return data;
  }
}
