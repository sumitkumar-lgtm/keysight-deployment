class ForgotPasswordResponse {
  ForgotPasswordResponse({this.message, this.success});

  ForgotPasswordResponse.fromJson(final Map<String, dynamic> json) {
    message = json['message'];
    success = json['success'];
  }
  String? message;
  bool? success;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['success'] = success;
    return data;
  }
}
