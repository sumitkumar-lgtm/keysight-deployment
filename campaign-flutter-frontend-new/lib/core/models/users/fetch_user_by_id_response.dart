import 'get_users_response.dart';

class FetchUserByIdResponse {

  FetchUserByIdResponse({this.success, this.message, this.data});

  factory FetchUserByIdResponse.fromJson(final Map<String, dynamic> json) {
    return FetchUserByIdResponse(
      success: json["success"],
      message: json["message"],
      data: UserData.fromJson(json["data"]),
    );
  }
  final bool? success;
  final String? message;
  final UserData? data;
}

class UserData {

  UserData({
    this.user,
    required this.associatedCampaignCount,
    required this.isUserDeletable,
  });

  factory UserData.fromJson(final Map<String, dynamic> json) {
    return UserData(
      user: json['user'] != null ? User.fromMap(json['user']) : null,
      associatedCampaignCount: json['associatedCampaignCount'],
      isUserDeletable: json['isUserDeletable'],
    );
  }
  final User? user;
  final int associatedCampaignCount;
  final bool isUserDeletable;
}

class Data {
  Data({required this.user});

  factory Data.fromJson(final Map<String, dynamic> json) {
    return Data(user: User.fromMap(json["user"]));
  }
  final User user;
}
