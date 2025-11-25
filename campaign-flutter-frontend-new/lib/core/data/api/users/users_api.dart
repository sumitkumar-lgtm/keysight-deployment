import 'dart:typed_data';
import 'dart:js_interop';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:web/web.dart' as web;

import '../../../core.dart';

class UsersApi {
  UsersApi();

  final _dio = getIt.get<DioClient>();

  // LOAD USERS
  Future<Either<ErrorResponse, UserResponse>> loadUsers(
    final UsersFilterRequest? filterRequest,
  ) async {
    try {
      final response = await _dio.get(
        Endpoints.users,
        queryParameters: filterRequest?.toMap(),
      );
      final users = UserResponse.fromMap(response.data ?? {});
      return Right(users);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // DELETE USER
  Future<Either<ErrorResponse, DeleteUserResponse>> deleteUser(
    final String id,
  ) async {
    try {
      final response = await _dio.delete(
        Endpoints.deleteUser(id),
      );
      final deleteMessage = DeleteUserResponse.fromMap(response.data ?? {});

      return Right(deleteMessage);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // UPDATE USER
  Future<Either<ErrorResponse, UpdateUserResponse>> updateUser(
    final String id,
    final UpdateUserRequest updateUserRequest,
  ) async {
    try {
      final response = await _dio.put(
        Endpoints.updateUser(id),
        data: updateUserRequest.toMap(),
      );

      final message = UpdateUserResponse.fromMap(response.data ?? {});

      return Right(message);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, bool>> resendInvitationUser(
    final ResendInvitationUserRequest updateUserRequest,
  ) async {
    try {
      final response = await _dio.post(
        Endpoints.resendInvitationUser,
        data: updateUserRequest.toMap(),
      );

      if (response.statusCode == 200) {
        return const Right(true);
      } else {
        return Left(ErrorResponse(success: false));
      }

      // final message = UpdateUserResponse.fromMap(response.data ?? {});
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // INVITE USER
  Future<Either<ErrorResponse, InviteUserResponse>> inviteUser(
    final InviteUserRequest inviteUserRequest,
  ) async {
    try {
      final response = await _dio.post(
        Endpoints.inviteUser,
        data: inviteUserRequest.toMap(),
      );

      final message = InviteUserResponse.fromMap(response.data ?? {});

      return Right(message);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // UPDATE USER PROFILE
  Future<Either<ErrorResponse, UpdateUserProfileResponse>> updateUserProfile(
    final UpdateUserProfileRequest updateUserProfileRequest,
  ) async {
    try {
      final response = await _dio.put(
        Endpoints.updateUserProfile,
        data: updateUserProfileRequest.toMap(),
      );
      final res = UpdateUserProfileResponse.fromMap(response.data ?? {});
      return right(res);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, FetchUserByIdResponse>> fetchUserById(
    final FetchUserByIdRequest request,
  ) async {
    try {
      final response = await _dio.get(Endpoints.fetchUserByID(request.userId));
      final res = FetchUserByIdResponse.fromJson(response.data ?? {});
      return Right(res);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<void> exportUsers() async {
    final response = await _dio.getList(
      Endpoints.exportUsers,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          "accept":
              "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        },
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      // Extract filename
      String fileName = 'users.xlsx';
      final contentDisposition = response.headers.value('content-disposition');
      if (contentDisposition != null) {
        final match =
            RegExp(r'filename="([^"]+)"').firstMatch(contentDisposition);
        if (match != null) fileName = match.group(1)!;
      }

      // Convert bytes
      final dataList = response.data;
      if (dataList is List<int>) {
        final bytes = Uint8List.fromList(dataList);

        // Convert Dart list to JS array safely
        final jsBytes = bytes.toJS;

        // Create a JS array using `toJS` instead of casting
        final parts = <web.BlobPart>[jsBytes].toJS;

        final blob = web.Blob(
          parts,
          web.BlobPropertyBag(
            type:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        );

        // Create Object URL
        final objectUrl = web.URL.createObjectURL(blob);
        final anchor = web.HTMLAnchorElement()
          ..href = objectUrl
          ..download = fileName
          ..style.display = 'none';

        web.document.body?.append(anchor);
        anchor.click();
        anchor.remove();

        web.URL.revokeObjectURL(objectUrl);
      }
    } else {
      throw Exception('Failed to download xlsx: ${response.statusCode}');
    }
  }
}
