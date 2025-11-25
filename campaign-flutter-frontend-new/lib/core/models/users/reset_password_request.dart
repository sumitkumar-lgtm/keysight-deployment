class ResetPasswordRequest {
  ResetPasswordRequest({this.password, this.confirmPassword});
  final String? password;
  final String? confirmPassword;

  Map<String, dynamic> toMap() {
    return {
      "password": password,
      "confirmPassword": confirmPassword,
    };
  }
}
