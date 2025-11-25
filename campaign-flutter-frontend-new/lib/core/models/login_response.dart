class LoginResponse {
  LoginResponse({
    this.success,
    this.result,
  });

  factory LoginResponse.fromMap(final Map<String, dynamic> map) {
    return LoginResponse(
      success: map['success'],
      result: Result.fromMap(map['result']),
    );
  }
  final bool? success;
  final Result? result;

  LoginResponse copyWith({final Result? result}) {
    return LoginResponse(
      success: success,
      result: result ?? this.result,
    );
  }
}

class Result {
  Result({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.role,
    this.message,
    this.tokens,
    this.isPolicyAccepted,
    this.isExportEnabled,
    this.isAccepted,
    this.ssoEnabled,
    this.isPasswordEnabled,
  });

  factory Result.fromMap(final Map<String, dynamic> map) {
    return Result(
      id: map['_id'] as String?,
      firstName: map['firstName'] as String?,
      lastName: map['lastName'] as String?,
      email: map['email'] as String?,
      role: map['role'] as String?,
      message: map['message'] as String?,
      tokens: map['token'] != null ? AuthTokens.fromMap(map['token']) : null,
      isPolicyAccepted: map['isPolicyAccepted'],
      isExportEnabled: map['isExportEnabled'],
      isAccepted: map['isAccepted'],
      ssoEnabled: map['ssoEnabled'] ?? false,
      isPasswordEnabled: map['isPasswordEnabled'] ?? false,
    );
  }
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? role;
  final String? message;
  final AuthTokens? tokens;
  final bool? isPolicyAccepted;
  final bool? isExportEnabled;
  final bool? isAccepted;
  final bool? ssoEnabled;
  final bool? isPasswordEnabled;

  Result copyWith({
    final String? id,
    final String? firstName,
    final String? lastName,
    final String? email,
    final String? role,
    final String? message,
    final AuthTokens? tokens,
    final bool? isPolicyAccepted,
    final bool? isExportEnabled,
    final bool? isAccepted,
    final bool? ssoEnabled,
    final bool? isPasswordEnabled,
  }) {
    return Result(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      message: message ?? this.message,
      tokens: tokens ?? this.tokens,
      isPolicyAccepted: isPolicyAccepted ?? this.isPolicyAccepted,
      isExportEnabled: isExportEnabled ?? this.isExportEnabled,
      isAccepted: isAccepted ?? this.isAccepted,
      ssoEnabled: ssoEnabled ?? this.ssoEnabled,
      isPasswordEnabled: isPasswordEnabled ?? this.isPasswordEnabled,
    );
  }
}

class AuthTokens {
  AuthTokens({
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthTokens.fromMap(final Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    );
  }

  final String accessToken;
  final String refreshToken;

  Map<String, dynamic> toMap() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
