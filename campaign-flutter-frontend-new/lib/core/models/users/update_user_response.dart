class UpdateUserResponse {
  UpdateUserResponse({this.success, this.message});

  factory UpdateUserResponse.fromMap(final Map<String, dynamic> map) {
    return UpdateUserResponse(success: map["success"], message: map["message"]);
  }
  final bool? success;
  final String? message;
}
