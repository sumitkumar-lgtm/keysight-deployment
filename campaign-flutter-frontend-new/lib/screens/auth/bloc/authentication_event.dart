part of 'authentication_bloc.dart';

@immutable
sealed class AuthenticationEvent {
  const AuthenticationEvent();
}

class CheckAuthentication extends AuthenticationEvent {}

class AcceptInvite extends AuthenticationEvent {
  const AcceptInvite({required this.token});
  final String token;
}

class LogIn extends AuthenticationEvent {
  const LogIn({required this.request});
  final LoginRequest request;
}

class MsLogin extends AuthenticationEvent {
  const MsLogin({required this.token});
  final String? token;
}

class ForgotPassword extends AuthenticationEvent {
  const ForgotPassword({required this.request});
  final ForgotPasswordRequest request;
}

class ResetPasswordSaveToken extends AuthenticationEvent {
  const ResetPasswordSaveToken({required this.token});
  final String? token;
}

class ResetPassword extends AuthenticationEvent {
  const ResetPassword(this.resetPasswordRequest);
  final ResetPasswordRequest resetPasswordRequest;
}

class CreatePassword extends AuthenticationEvent {
  const CreatePassword({required this.request});
  final CreatePasswordRequest request;
}

class LogOut extends AuthenticationEvent {
  const LogOut();
}

class AcceptPolicy extends AuthenticationEvent {
  const AcceptPolicy(this.updateUserProfileRequest);
  final UpdateUserProfileRequest updateUserProfileRequest;
}

class PolicyAcceptanceCancel extends AuthenticationEvent {}
