import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:dartz/dartz.dart';

class UsersApiRepository {
  // This class will handle the API calls related to users
  UsersApiRepository({required this.usersApi});
  final UsersApi usersApi;

  Future<Either<ErrorResponse, UserResponse>> loadUsers(
    final UsersFilterRequest? filterRequest,
  ) =>
      usersApi.loadUsers(filterRequest);

  Future<Either<ErrorResponse, DeleteUserResponse>> deleteUser(
    final String id,
  ) =>
      usersApi.deleteUser(id);

  Future<Either<ErrorResponse, UpdateUserResponse>> updateUser(
    final String id,
    final UpdateUserRequest updateUserRequest,
  ) =>
      usersApi.updateUser(id, updateUserRequest);

  Future<Either<ErrorResponse, bool>> resendInvitationUser(
    final ResendInvitationUserRequest updateUserRequest,
  ) =>
      usersApi.resendInvitationUser(updateUserRequest);

  Future<Either<ErrorResponse, InviteUserResponse>> inviteUser(
    final InviteUserRequest inviteUserRequest,
  ) =>
      usersApi.inviteUser(inviteUserRequest);

  Future<Either<ErrorResponse, UpdateUserProfileResponse>> updateUserProfile(
    final UpdateUserProfileRequest updateUserProfileRequest,
  ) =>
      usersApi.updateUserProfile(updateUserProfileRequest);

  Future<Either<ErrorResponse, FetchUserByIdResponse>> fetchUserById(
    final FetchUserByIdRequest request,
  ) =>
      usersApi.fetchUserById(request);

  Future<void> exportUsers() => usersApi.exportUsers();
}
