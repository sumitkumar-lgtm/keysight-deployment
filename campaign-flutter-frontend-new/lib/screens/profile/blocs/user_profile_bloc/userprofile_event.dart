part of 'userprofile_bloc.dart';

sealed class UserprofileEvent extends Equatable {
  const UserprofileEvent();

  @override
  List<Object> get props => [];
}

final class UserProfileGetEvent extends UserprofileEvent {
  const UserProfileGetEvent({this.isLoading = true});
  final bool isLoading;

  @override
  List<Object> get props => [isLoading];
}

final class UserProfileUpdateEvent extends UserprofileEvent {
  const UserProfileUpdateEvent({required this.user});
  final User user;

  @override
  List<Object> get props => [user];
}
