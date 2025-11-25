import 'package:campaign_flutter_frontend/core/models/login_response.dart';

class RefreshTokenResponse {
  RefreshTokenResponse({this.success, this.tokens, this.message});

  factory RefreshTokenResponse.fromMap(final Map<String, dynamic> map) {
    return RefreshTokenResponse(
      success: map['success'] as bool?,
      tokens: map['token'] != null ? AuthTokens.fromMap(map['token']) : null,
      message: map['message'] != null ? map['message'] as String? : null,
    );
  }
  final bool? success;
  final AuthTokens? tokens;
  final String? message;
}
