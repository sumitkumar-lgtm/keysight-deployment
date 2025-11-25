import 'package:campaign_flutter_frontend/core/models/users/get_users_response.dart';

class InviteUserRequest {
  InviteUserRequest({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.ssoEnabled,
    // this.tempPassword,
    required this.isExportEnabled,
    // this.tactic,
    this.isPasswordEnabled = false,
    this.regionalTacticsDetails,
  });

  final String? email;
  final String? firstName;
  final String? lastName;
  final String? role;
  final bool? ssoEnabled;
  // final String? tempPassword;
  final bool? isExportEnabled;
  // final List<String>? tactic;
  final bool isPasswordEnabled;
  final List<RegionalTacticsDetails>? regionalTacticsDetails;

  Map<String, dynamic> toMap() {
    return {
      "email": email,
      "firstName": firstName,
      "lastName": lastName,
      "role": role,
      "ssoEnabled": ssoEnabled,
      // if(tempPassword != null) "tempPassword" : tempPassword,
      "isExportEnabled": isExportEnabled,
      // if (tactic != null) "tactic": tactic,
      "isPasswordEnabled": isPasswordEnabled,
      if (regionalTacticsDetails != null)
        "regionalTacticsDetails":
            regionalTacticsDetails?.map((final e) => e.toMap()).toList(),
    };
  }

  InviteUserRequest copyWith({
    final String? email,
    final String? firstName,
    final String? lastName,
    final String? role,
    final bool? ssoEnabled,
    final String? tempPassword,
    final bool? isExportEnabled,
    final List<String>? tactic,
    final bool? isPasswordEnabled,
    final List<RegionalTacticsDetails>? regionalTacticsDetails,
  }) {
    return InviteUserRequest(
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      ssoEnabled: ssoEnabled ?? this.ssoEnabled,
      // tempPassword: tempPassword ?? this.tempPassword,
      isExportEnabled: isExportEnabled ?? this.isExportEnabled,
      // tactic: tactic ?? this.tactic,
      isPasswordEnabled: isPasswordEnabled ?? this.isPasswordEnabled,
      regionalTacticsDetails:
          regionalTacticsDetails ?? this.regionalTacticsDetails,
    );
  }
}
