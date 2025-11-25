import 'dart:async';
import 'package:campaign_flutter_frontend/core/data/network/dio_client.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/repositories.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/models.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc() : super(AuthenticationInitial()) {
    on<CheckAuthentication>(_checkAuthentication);
    on<AcceptInvite>(_acceptInvite);
    on<CreatePassword>(_createPassword);
    on<LogIn>(_login);
    on<MsLogin>(_msLogin);
    on<LogOut>(_logOut);
    on<ForgotPassword>(_forgotPassword);
    on<AcceptPolicy>(_acceptPolicy);
    on<PolicyAcceptanceCancel>(_cancelPolicyAcceptance);
    on<ResetPasswordSaveToken>(_resetPasswordSaveToken);
    on<ResetPassword>(_resetPassword);
  }

  bool isLoggedIn = false;
  FutureOr<void> _resetPasswordSaveToken(
    final ResetPasswordSaveToken event,
    final Emitter<AuthenticationState> emit,
  ) async {
    await _appRepository.saveAccessToken(event.token!);
    await getIt.get<DioClient>().updateAuthToken();
  }

  Future<void> _resetPassword(
    final ResetPassword event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(AuthLoading());
      final response =
          await _appRepository.resetPassword(event.resetPasswordRequest);
      await response.fold((final error) {
        emit(ResetPasswordFailure());
      }, (final res) async {
        await getIt.get<AppRepository>().clearData();
        await getIt.get<DioClient>().updateAuthToken();
        showToast(msg: res.message!);
        emit(ResetPasswordSuccess(res));
      });
    } on Exception catch (_) {
      emit(ResetPasswordFailure());
    }
  }

  FutureOr<void> _cancelPolicyAcceptance(final event, final emit) async {
    await _appRepository.clearData();
    await getIt.get<DioClient>().updateAuthToken();
    emit(UnAuthenticated());
  }

  FutureOr<void> _acceptPolicy(
    final AcceptPolicy event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      final response = await _usersApiRepository
          .updateUserProfile(event.updateUserProfileRequest);
      response.fold((final error) {
        emit(UnAuthenticated());
      }, (final res) {
        if (res.user!.isPolicyAccepted!) {
          emit(Authenticated());
        }
      });
    } on Exception catch (_) {
      emit(UnAuthenticated());
    }
  }

  final AppRepository _appRepository = getIt.get<AppRepository>();
  final UsersApiRepository _usersApiRepository =
      getIt.get<UsersApiRepository>();

  /// This method is used to check if the user is authenticated or not.
  Future<void> _checkAuthentication(
    final CheckAuthentication event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(AuthLoading());
      final response = await _appRepository.fetchUser();
      response.fold((final error) {
        if (error.statusCode == 502 || error.statusCode == 503) {
          emit(ServerUnawailable());
        } else {
          emit(UnAuthenticated());
        }
      }, (final res) {
        final successMessage = res.success;
        if (successMessage ?? false) {
          final user = res.data;
          getIt<UserProvider>().setUser(user!);
          emit(Authenticated());
        } else {
          emit(UnAuthenticated());
        }
      });
    } on Exception catch (_) {
      emit(ServerUnawailable());
    }
  }

  /// This method is used accept invite of user.
  Future<void> _acceptInvite(
    final AcceptInvite event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(AuthLoading());
      final response = await _appRepository.acceptInvite(event.token);
      await response.fold((final error) {
        if (error.customErrorCode == 409) {
          emit(InvitationAlreadySent(error.message.toString()));
          return;
        } else {
          showToast(
            msg: error.message ?? AppStrrings.invalidToken,
            webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
          );
          emit(AcceptInvitateFailure());
        }
      }, (final loginResponse) async {
        await _appRepository
            .saveAccessToken(loginResponse.result!.tokens!.accessToken);
        await getIt.get<DioClient>().updateAuthToken();
        emit(AcceptedInvite(response: loginResponse));
      });
    } on Exception catch (_) {
      emit(AcceptInvitateFailure());
    }
  }

  /// This method is used to create password for new user.
  Future<void> _createPassword(
    final CreatePassword event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(AuthLoading());
      final LoginResponse loginResponse =
          await _appRepository.createPassword(event.request);
      await _appRepository
          .saveAccessToken(loginResponse.result!.tokens!.accessToken);
      await getIt.get<DioClient>().updateAuthToken();
      showToast(
        msg: loginResponse.result?.message,
      );
      emit(PasswordCreated());
    } on Exception catch (_) {
      emit(PasswordCreateFailure());
    }
  }

  /// This method is used to login the user using Microsoft authentication.
  Future<void> _login(
    final LogIn event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(AuthLoading());
      final response = await _appRepository.login(event.request);
      await response.fold((final error) {
        showToast(
          msg: error.message ?? AppStrrings.invalidEmailOrPassword,
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(UnAuthenticated());
      }, (final loginResponse) async {
        await _appRepository
            .saveAccessToken(loginResponse.result!.tokens!.accessToken);
        await _appRepository
            .saveRefreshToken(loginResponse.result!.tokens!.refreshToken);
        await getIt.get<DioClient>().updateAuthToken();

        final User user = User(
          id: loginResponse.result!.id,
          firstName: loginResponse.result!.firstName,
          lastName: loginResponse.result!.lastName,
          email: loginResponse.result!.email,
          role: loginResponse.result!.role,
          isExportEnabled: loginResponse.result!.isExportEnabled,
        );

        showToast(
          msg: loginResponse.result!.message ?? AppStrrings.loginSuccessful,
        );

        getIt.get<UserProvider>().setUser(user);

        emit(Authenticated());
      });
    } on Exception catch (_) {
      showToast(
        msg: AppStrrings.invalidEmailOrPassword,
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
      );
      emit(UnAuthenticated());
    }
  }

  /// This method is used to login the user using Microsoft authentication.
  Future<void> _msLogin(
    final MsLogin event,
    final Emitter<AuthenticationState> emit,
  ) async {
    if (event.token == null) {
      await Fluttertoast.showToast(
        msg: AppStrrings.somethingWentWrongPleaseTryAgain,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        textColor: Colors.white,
        fontSize: 16.0,
      );
      emit(UnAuthenticated());
      return;
    }
    try {
      emit(AuthLoading());
      final response = await _appRepository.microsoftLogin(event.token!);
      await response.fold((final error) async {
        if (error.customErrorCode == 400 &&
            error.message == AppStrrings.ssoNotEnabled) {
          emit(SsoDisabled());
          return;
        }
        showToast(
          msg: error.message ?? AppStrrings.loginFailedSsoNotEnabled,
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(UnAuthenticated());
      }, (final loginResponse) async {
        await _appRepository
            .saveAccessToken(loginResponse.result!.tokens!.accessToken);
        await _appRepository
            .saveRefreshToken(loginResponse.result!.tokens!.refreshToken);
        await getIt.get<DioClient>().updateAuthToken();
        if (!loginResponse.result!.isPolicyAccepted!) {
          emit(PolicyNotAccepted());
          return;
        }
        if (loginResponse.result!.tokens?.accessToken != null) {
          final User user = User(
            id: loginResponse.result!.id,
            firstName: loginResponse.result!.firstName,
            lastName: loginResponse.result!.lastName,
            email: loginResponse.result!.email,
            role: loginResponse.result!.role,
          );
          if (!isLoggedIn) {
            isLoggedIn = true;
            showToast(
              msg: loginResponse.result!.message ?? AppStrrings.loginSuccessful,
            );
          }
          getIt.get<UserProvider>().setUser(user);
          emit(Authenticated());
        } else {
          emit(UnAuthenticated());
        }
      });
    } on Exception catch (_) {
      showToast(
        msg: AppStrrings.loginFailedSsoNotEnabled,
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
      );
      emit(UnAuthenticated());
    }
  }

  /// This method is used to reset the password of the user.
  Future<void> _forgotPassword(
    final ForgotPassword event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      final response = await _appRepository.forgetPassword(event.request);
      response.fold((final error) {
        if (error.customErrorCode == 404) {
          showToast(
            msg: error.message.toString(),
            webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
          );
          emit(UserDoesNotExist());
          // return;
        } else {
          showToast(
            msg: error.message.toString(),
            webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
          );
          emit(ForgotPasswordFailure());
        }
      }, (final res) {
        emit(ForgotPasswordSuccess(forgotPasswordResponse: res));
      });
    } on Exception catch (_) {
      emit(ForgotPasswordFailure());
    }
  }

  /// This method is used to logout the user.
  Future<void> _logOut(
    final LogOut event,
    final Emitter<AuthenticationState> emit,
  ) async {
    try {
      final LogoutResponse response = await _appRepository.logOut();
      await _appRepository.clearData();
      await getIt.get<DioClient>().updateAuthToken();
      isLoggedIn = false;
      showToast(
        msg: response.message ?? AppStrrings.logoutSuccessfully,
      );
      emit(LogoutSuccess(logoutResponse: response));
    } on Exception catch (_) {
      emit(UnAuthenticated());
    }
  }
}
