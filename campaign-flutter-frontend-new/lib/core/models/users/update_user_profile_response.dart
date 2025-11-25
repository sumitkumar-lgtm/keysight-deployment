import 'get_users_response.dart';

class UpdateUserProfileResponse {
  UpdateUserProfileResponse({this.message, this.success, this.user});

  factory UpdateUserProfileResponse.fromMap(final Map<String, dynamic> map) {
    return UpdateUserProfileResponse(
      message: map["message"],
      success: map["success"],
      user: User.fromMap(map["user"]),
    );
  }
  final String? message;
  final bool? success;
  final User? user;
}
