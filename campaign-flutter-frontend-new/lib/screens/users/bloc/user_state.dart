part of 'user_bloc.dart';

@immutable
sealed class UserState {}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserUpdated extends UserState {
  UserUpdated(this.updateUserResponse);
  final UpdateUserResponse updateUserResponse;
}

class ResendInvitationState extends UserState {
  ResendInvitationState();
}

class UserLoaded extends UserState {
  UserLoaded(this.userResponse);
  final UserResponse userResponse;
}

class UserAlreadyExists extends UserState {
  UserAlreadyExists(this.message);
  final String message;
}

class UserNotFound extends UserState {}

class UserInvited extends UserState {
  UserInvited(this.message);
  final String? message;
}

class UserDeleted extends UserState {
  UserDeleted(this.deleteUserResponse);
  final DeleteUserResponse deleteUserResponse;
}

class UserDeleteFailed extends UserState {}

class UserFetchedById extends UserState {
  UserFetchedById(this.fetchUserByIdResponse);
  final FetchUserByIdResponse fetchUserByIdResponse;
}

class UserError extends UserState {
  UserError(this.errorMessage);
  final String errorMessage;
}
