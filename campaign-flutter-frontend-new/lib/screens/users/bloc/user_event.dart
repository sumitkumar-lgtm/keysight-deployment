part of 'user_bloc.dart';

@immutable
sealed class UserEvent {
  const UserEvent();
}

class LoadUsers extends UserEvent {
  const LoadUsers({this.filterRequest});
  final UsersFilterRequest? filterRequest;
}

class FetchUserById extends UserEvent {
  const FetchUserById({required this.fetchUserByIdRequest});
  final FetchUserByIdRequest fetchUserByIdRequest;
}

class UpdateUser extends UserEvent {
  const UpdateUser({required this.id, required this.updateUserRequest});
  final String id;
  final UpdateUserRequest updateUserRequest;
}

class ResendInvitationUserEvent extends UserEvent {
  const ResendInvitationUserEvent({required this.resendInvitationUserRequest});
  final ResendInvitationUserRequest resendInvitationUserRequest;
}

class InviteUser extends UserEvent {
  const InviteUser({required this.inviteUserRequest});
  final InviteUserRequest inviteUserRequest;
}

class DeleteUser extends UserEvent {
  const DeleteUser({required this.deleteUserRequest});
  final DeleteUserRequest deleteUserRequest;
}

class SearchUser extends UserEvent {
  const SearchUser(this.filterRequest);
  final UsersFilterRequest? filterRequest;
}

class ExportUser extends UserEvent {}
