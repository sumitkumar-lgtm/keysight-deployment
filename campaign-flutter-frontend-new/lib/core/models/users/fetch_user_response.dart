import 'get_users_response.dart';

class FetchUserResponse {
  FetchUserResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory FetchUserResponse.fromMap(final Map<String, dynamic> map) {
    return FetchUserResponse(
      success: map["success"],
      message: map["message"],
      data: User.fromMap(map["data"] as Map<String, dynamic>),
    );
  }
  final bool? success;
  final String? message;
  final User? data;
}
