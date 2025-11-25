class UserResponse {
  UserResponse({
    this.message,
    this.success,
    this.data,
    this.totalItems,
    this.currentPage,
    this.totalPages,
  });

  factory UserResponse.fromMap(final Map<String, dynamic> json) {
    return UserResponse(
      message: json["message"],
      success: json["success"],
      data: json["data"] != null
          ? (json["data"] as List)
              .map((final user) => User.fromMap(user))
              .toList()
          : [],
      totalItems: json["totalItems"],
      currentPage: json["currentPage"],
      totalPages: json["totalPages"],
    );
  }
  final String? message;
  final bool? success;
  final List<User>? data;
  final int? totalItems;
  final int? currentPage;
  final int? totalPages;
}

class User {
  User({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.role,
    this.isAccepted,
    this.ssoEnabled,
    this.createdAt,
    this.updatedAt,
    this.isPolicyAccepted,
    this.isExportEnabled,
    this.lastloginTime,
    this.isDeleted,
    this.muteNotification,
    this.regionalTacticsDetails,
  });

  factory User.fromMap(final Map<String, dynamic> map) {
    return User(
      id: map["_id"],
      firstName: map["firstName"],
      lastName: map["lastName"],
      email: map["email"],
      role: map["role"],
      isAccepted: map["isAccepted"],
      ssoEnabled: map["ssoEnabled"],
      createdAt: map["createdAt"],
      updatedAt: map["updatedAt"],
      isPolicyAccepted: map["isPolicyAccepted"],
      isExportEnabled: map["isExportEnabled"],
      lastloginTime: map["lastloginTime"],
      isDeleted: map["isDeleted"],
      muteNotification: map["muteNotification"],
      regionalTacticsDetails: map["regionalTacticsDetails"] != null &&
              map["regionalTacticsDetails"].isNotEmpty
          ? (map["regionalTacticsDetails"] as List)
              .map((final e) => RegionalTacticsDetails.fromJson(e))
              .toList()
          : [],
    );
  }
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? role;
  final bool? isAccepted;
  final bool? ssoEnabled;
  final String? createdAt;
  final String? updatedAt;
  final bool? isPolicyAccepted;
  final bool? isExportEnabled;
  final String? lastloginTime;
  final bool? isDeleted;
  final bool? muteNotification;
  final List<RegionalTacticsDetails>? regionalTacticsDetails;

  Map<String, dynamic> toMap() {
    return {
      "_id": id,
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "role": role,
      "isAccepted": isAccepted,
      "ssoEnabled": ssoEnabled,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
      "isPolicyAccepted": isPolicyAccepted,
      "isExportEnabled": isExportEnabled,
      "lastloginTime": lastloginTime,
      "isDeleted": isDeleted,
      "muteNotification": muteNotification,
      "regionalTacticsDetails": regionalTacticsDetails
          ?.map((final e) => e.toMap())
          .toList(), // Convert list of objects to list of maps
    };
  }

  User copyWith({
    final String? id,
    final String? firstName,
    final String? lastName,
    final String? email,
    final String? role,
    final bool? isAccepted,
    final String? createdAt,
    final String? updatedAt,
    final bool? isPolicyAccepted,
    final bool? isExportEnabled,
    final String? lastloginTime,
    final bool? isDeleted,
    final bool? muteNotification,
    final List<RegionalTacticsDetails>? regionalTacticsDetails,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      isAccepted: isAccepted ?? this.isAccepted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPolicyAccepted: isPolicyAccepted ?? this.isPolicyAccepted,
      isExportEnabled: isExportEnabled ?? this.isExportEnabled,
      lastloginTime: lastloginTime ?? this.lastloginTime,
      isDeleted: isDeleted ?? this.isDeleted,
      muteNotification: muteNotification ?? this.muteNotification,
      regionalTacticsDetails:
          regionalTacticsDetails ?? this.regionalTacticsDetails,
    );
  }
}

class RegionalTacticsDetails {
  RegionalTacticsDetails({this.tactic, this.region});

  factory RegionalTacticsDetails.fromJson(final Map<String, dynamic> json) {
    return RegionalTacticsDetails(
      tactic:
          (json["tactic"] as List?)?.map((final e) => e.toString()).toList(),
      region: json["region"]?.toString(),
    );
  }

  List<String>? tactic;
  String? region;

  Map<String, dynamic> toMap() {
    return {
      "tactic": tactic,
      "region": region,
    };
  }
}
