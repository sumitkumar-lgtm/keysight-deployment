import 'package:dartz/dartz.dart';
import 'package:campaign_flutter_frontend/core/data/api/auth/app_api.dart';
import 'package:campaign_flutter_frontend/core/data/network/error_response.dart';
import 'package:campaign_flutter_frontend/core/models/models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppRepository {
  AppRepository(this._repository);
  static const accessTokenKey = 'acc_tc';
  static const userStatusKey = 'status';
  static const msAccessTokenKey = 'ms_acc_tc';
  static const idTokenKey = 'id_tc';
  static const refreshTokenKey = 'rfs_tc';
  static const userIdKey = 'user_id_key';
  static const preferredLanguage = 'preferred_language';
  static const reTryCount = 'ms_retry_count';

  String? _userId;

  String? get userId => _userId;

  final storage = const FlutterSecureStorage();
  final AppApi _repository;

  Future<Either<ErrorResponse, FetchUserResponse>> fetchUser() =>
      _repository.fetchUser();

  Future<Either<ErrorResponse, bool>> updateUser(final User user) =>
      _repository.updateUser(user);

  Future<RefreshTokenResponse> refreshToken() async {
    return _repository.refreshAccessToken();
  }

  Future<Either<ErrorResponse, LoginResponse>> acceptInvite(
    final String token,
  ) async {
    return _repository.acceptInvite(token: token);
  }

  Future<LoginResponse> createPassword(
    final CreatePasswordRequest request,
  ) async {
    return _repository.createPassword(request: request);
  }

  Future<Either<ErrorResponse, LoginResponse>> login(
    final LoginRequest request,
  ) async {
    return _repository.login(request: request);
  }

  Future<Either<ErrorResponse, LoginResponse>> microsoftLogin(
    final String authToken,
  ) {
    return _repository.microsoftLogin(authToken: authToken);
  }

  Future<Either<ErrorResponse, ForgotPasswordResponse>> forgetPassword(
    final ForgotPasswordRequest request,
  ) async {
    return _repository.forgetPassword(request: request);
  }

  Future<Either<ErrorResponse, ResetPasswordResponse>> resetPassword(
    final ResetPasswordRequest resetPasswordRequest,
  ) async {
    return _repository.resetPassword(resetPasswordRequest);
  }

  Future<LogoutResponse> logOut() {
    return _repository.logOut();
  }

  Future<void> clearData() async {
    await storage.deleteAll();
  }

  Future<String?> readAccessToken() {
    return storage.read(key: accessTokenKey);
  }

  Future<String?> readMsAccessToken() {
    return storage.read(key: msAccessTokenKey);
  }

  Future<String?> readIdToken() {
    return storage.read(key: idTokenKey);
  }

  Future<String?> readUserId() async {
    _userId = await storage.read(key: userIdKey);
    return userId;
  }

  Future<String?> readRefreshToken() {
    return storage.read(key: refreshTokenKey);
  }

  Future<void> saveAccessToken(final String value) {
    return storage.write(key: accessTokenKey, value: value);
  }

  Future<void> saveIdToken(final String value) {
    return storage.write(key: idTokenKey, value: value);
  }

  Future<void> saveMsAccessToken(final String value) {
    return storage.write(key: msAccessTokenKey, value: value);
  }

  Future<void> saveRefreshToken(final String value) {
    return storage.write(key: refreshTokenKey, value: value);
  }

  Future<void> saveUserId(final String value) {
    return storage.write(key: userIdKey, value: value);
  }

  Future<String?> get(final String key) async {
    return storage.read(key: key);
  }

  Future<void> store(final String key, final String value) async {
    return storage.write(key: key, value: value);
  }

  Future<bool> containsKey(final String key) async {
    return storage.containsKey(key: key);
  }

  Future<void> saveStatus(final String value) {
    return storage.write(key: userStatusKey, value: value);
  }

  Future<String?> readStatus() {
    return storage.read(key: userStatusKey);
  }

  Future<void> setRetryCount(final String value) {
    return storage.write(key: reTryCount, value: value);
  }

  Future<String?> readRetryCount() {
    return storage.read(key: reTryCount);
  }

  Future<void> cleartTokens() async {
    await storage.delete(key: accessTokenKey);
    await storage.delete(key: refreshTokenKey);
  }
}
