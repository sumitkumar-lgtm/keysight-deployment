part of 'authentication_bloc.dart';

@immutable
sealed class AuthenticationState {
  const AuthenticationState();
}

final class AuthenticationInitial extends AuthenticationState {}

final class AuthLoading extends AuthenticationState {}

final class Authenticated extends AuthenticationState {}

final class AcceptedInvite extends AuthenticationState {
  const AcceptedInvite({required this.response});
  final LoginResponse response;
}

final class AcceptInvitateFailure extends AuthenticationState {}

final class InvitationAlreadySent extends AuthenticationState {
  const InvitationAlreadySent(this.errorMessage);
  final String? errorMessage;
}

final class PasswordCreated extends AuthenticationState {}

final class PasswordCreateFailure extends AuthenticationState {}

final class UnAuthenticated extends AuthenticationState {}

final class ServerUnawailable extends AuthenticationState {}

final class ForgotPasswordSuccess extends AuthenticationState {
  const ForgotPasswordSuccess({this.forgotPasswordResponse});
  final ForgotPasswordResponse? forgotPasswordResponse;
}

final class ForgotPasswordFailure extends AuthenticationState {}

final class UserDoesNotExist extends AuthenticationState {}

final class ResetPasswordToken extends AuthenticationState {}

final class ResetPasswordSuccess extends AuthenticationState {
  const ResetPasswordSuccess(this.resetPasswordResponse);
  final ResetPasswordResponse resetPasswordResponse;
}

final class ResetPasswordFailure extends AuthenticationState {}

final class LogoutSuccess extends AuthenticationState {
  const LogoutSuccess({this.logoutResponse});
  final LogoutResponse? logoutResponse;
}

final class PolicyNotAccepted extends AuthenticationState {}

final class SsoDisabled extends AuthenticationState {}
