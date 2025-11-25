import 'dart:convert';

ErrorResponse errorResponseFromJson(final String str) =>
    ErrorResponse.fromJson(json.decode(str));

String errorResponseToJson(final ErrorResponse data) =>
    json.encode(data.toJson());

class ErrorResponse {
  ErrorResponse({
    this.customErrorCode,
    this.statusCode,
    this.stack,
    this.message,
    this.success,
    this.requestID,
  });

  factory ErrorResponse.fromJson(final Map<String, dynamic> json) =>
      ErrorResponse(
        customErrorCode: json['customErrorCode'],
        statusCode: json['statusCode'],
        message: json['message'].toString().contains('jwt expired')
            ? null
            : json['message'],
        stack: json['stack'],
        requestID: json['requestID'],
        success: json['success'],
      );

  Map<String, dynamic> toJson() => {
        'customErrorCode': customErrorCode,
        'statusCode': statusCode,
        'message': message,
        'stack': stack,
        'requestID': requestID,
        'success': success,
      };

  int? customErrorCode;
  int? statusCode;
  String? stack;
  String? message;
  bool? success;
  String? requestID;
}
