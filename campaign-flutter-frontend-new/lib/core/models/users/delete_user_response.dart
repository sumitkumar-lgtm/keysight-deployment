class DeleteUserResponse {
  DeleteUserResponse({this.success, this.message});

  factory DeleteUserResponse.fromMap(final Map<String, dynamic> map) {
    return DeleteUserResponse(
      success: map["success"],
      message: map['message'],
    );
  }
  final bool? success;
  final String? message;
}
