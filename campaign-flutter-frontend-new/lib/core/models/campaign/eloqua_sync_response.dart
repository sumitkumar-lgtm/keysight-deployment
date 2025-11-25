class EloquaSyncResponse {
  EloquaSyncResponse({this.success, this.message});

  factory EloquaSyncResponse.fromJson(final Map<String, dynamic> json) {
    return EloquaSyncResponse(
      success: json["success"],
      message: json["message"],
    );
  }

  final bool? success;
  final String? message;
}
