part of 'userprofile_bloc.dart';

class UserProfileState extends Equatable {
  const UserProfileState({this.user});
  final User? user;

  @override
  List<Object?> get props => [user];
}

final class UserprofileInitial extends UserProfileState {}

final class UserProfileLoadingState extends UserProfileState {}

final class UserProfileGetState extends UserProfileState {
  const UserProfileGetState({required super.user});
}

final class UserProfileErrorState extends UserProfileState {
  const UserProfileErrorState({required this.message, required super.user});
  final String message;

  @override
  List<Object> get props => [message];
}

final class UserProfileUpdateLoadingState extends UserProfileState {
  const UserProfileUpdateLoadingState({required super.user});
}

final class UserProfileUpdateSuccessState extends UserProfileState {
  const UserProfileUpdateSuccessState({required super.user});
}

final class UserProfileUpdateErrorState extends UserProfileState {
  const UserProfileUpdateErrorState({
    required this.message,
    required super.user,
  });
  final String message;

  @override
  List<Object> get props => [message];
}
