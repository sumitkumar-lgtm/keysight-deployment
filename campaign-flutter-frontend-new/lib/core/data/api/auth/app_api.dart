import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:campaign_flutter_frontend/core/data/network/dio_client.dart';
import 'package:campaign_flutter_frontend/core/data/network/endpoints.dart';
import 'package:campaign_flutter_frontend/core/data/network/error_handler.dart';
import 'package:campaign_flutter_frontend/core/data/network/error_response.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/models.dart';

class AppApi {
  final _dioClient = getIt.get<DioClient>();

  Future<Either<ErrorResponse, FetchUserResponse>> fetchUser() async {
    try {
      final response = await _dioClient.get(Endpoints.fetchUser);
      final responseData = FetchUserResponse.fromMap(response.data ?? {});

      return Right(responseData);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, bool>> updateUser(final User user) async {
    try {
      final response = await _dioClient.put(
        Endpoints.updateUserNoId,
        data: {
          "firstName": "${user.firstName}",
          "lastName": "${user.lastName}",
          // "isPolicyAccepted": true
        },
      );

      if (response.statusCode == 200) {
        return const Right(true);
      } else {
        return Left(handleError(response.data!["message"]));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<RefreshTokenResponse> refreshAccessToken() async {
    try {
      final dioClient = getIt.get<DioClient>();
      final response = await dioClient.put(
        Endpoints.refreshToken,
        options: Options(extra: {"skipAuth": true}),
      );
      final parsedData = RefreshTokenResponse.fromMap(response.data!);
      if (!parsedData.tokens!.accessToken.isNotEmpty) {
        throw Exception();
      }
      return parsedData;
    } on DioException {
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<Either<ErrorResponse, LoginResponse>> acceptInvite({
    required final String token,
  }) async {
    try {
      final Map<String, dynamic> queryParam = {
        'token': token,
      };

      final response = await _dioClient.put(
        Endpoints.acceptInvite,
        queryParameters: queryParam,
      );
      return Right(LoginResponse.fromMap(response.data!));
    } on DioException catch (e) {
      return left(handleError(e));
    }
  }

  Future<LoginResponse> createPassword({
    required final CreatePasswordRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        Endpoints.createPassword,
        data: request.toMap(),
      );
      return LoginResponse.fromMap(response.data!);
    } catch (e) {
      log('Error happend in $this.createPasseord(): $e');
      rethrow;
    }
  }

  Future<Either<ErrorResponse, LoginResponse>> login({
    required final LoginRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        Endpoints.login,
        data: request.toJson(),
      );
      return Right(LoginResponse.fromMap(response.data!));
    } on DioException catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, LoginResponse>> microsoftLogin({
    required final String authToken,
  }) async {
    try {
      final data = <String, dynamic>{
        'microsoftIdToken': authToken,
      };

      final response = await _dioClient.post(
        Endpoints.microsoftLogin,
        data: data,
      );
      return Right(LoginResponse.fromMap(response.data!));
    } on DioException catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, ForgotPasswordResponse>> forgetPassword({
    required final ForgotPasswordRequest request,
  }) async {
    try {
      final response = await _dioClient.post(
        Endpoints.forgotPassword,
        data: request.toJson(),
      );
      return Right(ForgotPasswordResponse.fromJson(response.data!));
    } on DioException catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, ResetPasswordResponse>> resetPassword(
    final ResetPasswordRequest resetPasswordRequest,
  ) async {
    try {
      final response = await _dioClient.post(
        Endpoints.resetPassword,
        data: resetPasswordRequest.toMap(),
      );
      final message = ResetPasswordResponse.fromJson(response.data ?? {});
      return Right(message);
    } on DioException catch (e) {
      return left(handleError(e));
    }
  }

  Future<LogoutResponse> logOut() async {
    try {
      final response = await _dioClient.post(
        Endpoints.logout,
      );
      return LogoutResponse.fromMap(response.data!);
    } catch (e) {
      log('Error happend in $this.logout(): $e');
      rethrow;
    }
  }
}
