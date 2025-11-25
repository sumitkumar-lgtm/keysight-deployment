class CreateEventResponse {
  CreateEventResponse({
    this.statusCode,
    this.message,
  });

  factory CreateEventResponse.fromMap(final Map<String, dynamic> json) {
    return CreateEventResponse(
      statusCode: json['status_code'] as String?,
      message: json['message'] as String?,
    );
  }

  String? statusCode;
  String? message;
}
