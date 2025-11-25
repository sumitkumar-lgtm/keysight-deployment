class ProfileResponse {
  ProfileResponse({
    this.id,
    this.name,
    this.email,
    this.refreshToken,
    this.tokenExpiry,
  });

  factory ProfileResponse.fromJson(final Map<String, dynamic> map) {
    return ProfileResponse(
      id: map["id"],
      name: map["name"],
      email: map["email"],
      refreshToken: map["refreshToken"],
      tokenExpiry: map["tokenExpiry"],
    );
  }
  final int? id;
  final String? name;
  final String? email;
  final String? refreshToken;
  final String? tokenExpiry;

  ProfileResponse copyWith({
    final int? id,
    final String? name,
    final String? email,
    final String? refreshToken,
    final String? tokenExpiry,
  }) {
    return ProfileResponse(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenExpiry: tokenExpiry ?? this.tokenExpiry,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "refreshToken": refreshToken,
      "tokenExpiry": tokenExpiry,
    };
  }
}
