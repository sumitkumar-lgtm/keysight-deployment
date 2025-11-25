class UpdateUserProfileRequest {
  UpdateUserProfileRequest({
    this.firstName,
    this.lastName,
    this.isPolicyAccepted,
  });

  final String? firstName;
  final String? lastName;
  final bool? isPolicyAccepted;

  Map<String, dynamic> toMap() {
    return {
      "isPolicyAccepted": isPolicyAccepted,
    };
  }
}
