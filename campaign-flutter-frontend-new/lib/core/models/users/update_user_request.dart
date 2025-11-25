import 'package:campaign_flutter_frontend/core/models/users/get_users_response.dart';

class UpdateUserRequest {
  UpdateUserRequest({
    this.firstName,
    this.lastName,
    this.role,
    this.ssoEnabled,
    this.tactic,
    this.isExportEnabled,
    this.regionalTacticsDetails,
  });

  final String? firstName;
  final String? lastName;
  final String? role;
  final bool? ssoEnabled;
  final List<String>? tactic;
  final bool? isExportEnabled;
  final List<RegionalTacticsDetails>? regionalTacticsDetails;

  Map<String, dynamic> toMap() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "role": role,
      "ssoEnabled": ssoEnabled,
      if (tactic != null) "tactic": tactic,
      "isExportEnabled": isExportEnabled,
      if (regionalTacticsDetails != null)
        "regionalTacticsDetails":
            regionalTacticsDetails?.map((final e) => e.toMap()).toList(),
    };
  }

  UpdateUserRequest copyWith({
    final String? firstName,
    final String? lastName,
    final String? role,
    final bool? ssoEnabled,
    final List<String>? tactic,
    final bool? isExportEnabled,
    final List<RegionalTacticsDetails>? regionalTacticsDetails,
  }) {
    return UpdateUserRequest(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      ssoEnabled: ssoEnabled ?? this.ssoEnabled,
      tactic: tactic ?? this.tactic,
      isExportEnabled: isExportEnabled ?? this.isExportEnabled,
      regionalTacticsDetails:
          regionalTacticsDetails ?? this.regionalTacticsDetails,
    );
  }
}

class ResendInvitationUserRequest {
  ResendInvitationUserRequest({
    this.email,
    this.firstName,
    this.lastName,
    this.role,
    this.ssoEnabled,
    this.isPasswordEnabled,
    this.tactic,
    this.isExportEnabled,
    this.regionalTacticsDetails,
  });

  final String? email;
  final String? firstName;
  final String? lastName;
  final String? role;
  final bool? ssoEnabled;
  final bool? isPasswordEnabled;
  final List<String>? tactic;
  final bool? isExportEnabled;
  final List<RegionalTacticsDetails>? regionalTacticsDetails;

  Map<String, dynamic> toMap() {
    return {
      "email": email,
      "firstName": firstName,
      "lastName": lastName,
      "role": role,
      "isPasswordEnabled": isPasswordEnabled,
      "ssoEnabled": ssoEnabled,
      if (tactic != null) "tactic": tactic,
      "isExportEnabled": isExportEnabled,
      if (regionalTacticsDetails != null)
        "regionalTacticsDetails":
            regionalTacticsDetails?.map((final e) => e.toMap()).toList(),
    };
  }

  ResendInvitationUserRequest copyWith({
    final String? email,
    final String? firstName,
    final String? lastName,
    final String? role,
    final bool? ssoEnabled,
    final bool? isPasswordEnabled,
    final List<String>? tactic,
    final bool? isExportEnabled,
    final List<RegionalTacticsDetails>? regionalTacticsDetails,
  }) {
    return ResendInvitationUserRequest(
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      isPasswordEnabled: isPasswordEnabled ?? this.isPasswordEnabled,
      ssoEnabled: ssoEnabled ?? this.ssoEnabled,
      tactic: tactic ?? this.tactic,
      isExportEnabled: isExportEnabled ?? this.isExportEnabled,
      regionalTacticsDetails:
          regionalTacticsDetails ?? this.regionalTacticsDetails,
    );
  }
}
