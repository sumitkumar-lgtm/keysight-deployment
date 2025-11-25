import 'dart:async';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/models.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/data/network/dio_client.dart';
import '../../../core/data/repositories/repositories.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UserInitial()) {
    on<LoadUsers>(_loadUsers);
    on<InviteUser>(_inviteUser);
    on<UpdateUser>(_updateUser);
    on<ResendInvitationUserEvent>(_resendInvitationUser);
    on<DeleteUser>(_deleteUser);
    on<FetchUserById>(_fetchUserById);
    on<SearchUser>(_searchUser);
    on<ExportUser>(_exportUser);
  }

  final UsersApiRepository _repository = getIt.get<UsersApiRepository>();
  final AppRepository _appRepository = getIt.get<AppRepository>();

  InputDecoration styleTextField(final hintText, [final bool isLabel = false]) {
    return InputDecoration(
      labelText: isLabel ? hintText : null,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      hintText: !isLabel ? hintText : null,
      hoverColor: const Color.fromRGBO(255, 255, 255, 1),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(
          color: Color.fromRGBO(223, 223, 223, 1),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
        borderRadius: BorderRadius.circular(8),
      ),
      fillColor: const Color.fromRGBO(255, 255, 255, 1),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  String? firstNameValidator(final String? value) {
    if (value == null || value.isEmpty) {
      return AppStrrings.firstNameCanTBeEmpty;
    }
    return null;
  }

  String? lastNameValidator(final String? value) {
    if (value == null || value.isEmpty) {
      return AppStrrings.lastNameCanTBeEmpty;
    }
    return null;
  }

  Future<void> _exportUser(final event, final emit) async {
    try {
      await _repository.exportUsers();
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _searchUser(final SearchUser event, final Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final query = event.filterRequest!.search!.trim().toLowerCase();
      if (query.isEmpty) {
        final response = await _repository.loadUsers(event.filterRequest);
        await response.fold((final error) async {
          if (error.customErrorCode == 4042) {
            await _appRepository.clearData();
            await getIt.get<DioClient>().updateAuthToken();
            emit(UserNotFound());
            return;
          }
          emit(UserError(error.message.toString()));
        }, (final res) {
          emit(UserLoaded(res));
        });
      } else {
        final response =
            await _repository.loadUsers(UsersFilterRequest(search: query));
        await response.fold((final error) async {
          if (error.customErrorCode == 4042) {
            await _appRepository.clearData();
            await getIt.get<DioClient>().updateAuthToken();
            emit(UserNotFound());
            return;
          }
          emit(UserError(error.message.toString()));
        }, (final res) {
          emit(UserLoaded(res));
        });
      }
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _fetchUserById(
    final FetchUserById event,
    final Emitter<UserState> emit,
  ) async {
    try {
      emit(UserLoading());
      final response =
          await _repository.fetchUserById(event.fetchUserByIdRequest);
      response.fold((final error) {
        emit(UserError(error.message.toString()));
      }, (final res) {
        emit(UserFetchedById(res));
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _updateUser(final UpdateUser event, final Emitter<UserState> emit) async {
    try {
      final response =
          await _repository.updateUser(event.id, event.updateUserRequest);
      response.fold((final error) {
        emit(UserError(error.message ?? ""));
        showToast(
          msg: error.message.toString(),
          webBgColor: 'linear-gradient(to right, #ff0000, #ff0000)',
        );
      }, (final res) {
        showToast(msg: res.message!);
        emit(UserUpdated(res));
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _resendInvitationUser(
    final ResendInvitationUserEvent event,
    final Emitter<UserState> emit,
  ) async {
    try {
      final response = await _repository
          .resendInvitationUser(event.resendInvitationUserRequest);
      response.fold((final error) {
        emit(UserNotFound());
        showToast(
          msg: error.message.toString(),
          webBgColor: 'linear-gradient(to right, #ff0000, #ff0000)',
        );
      }, (final res) {
        showToast(msg: AppStrrings.inviteResentSuccessfully);
        emit(ResendInvitationState());
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  FutureOr<void> _deleteUser(final DeleteUser event, final Emitter<UserState> emit) async {
    try {
      final response =
          await _repository.deleteUser(event.deleteUserRequest.id!);
      response.fold((final error) {
        if (error.customErrorCode == 400) {
          emit(UserDeleteFailed());
          showToast(
            msg: error.message.toString(),
            webBgColor: 'linear-gradient(to right, #ff0000, #ff0000)',
          );
          return;
        } else {
          emit(UserNotFound());
          showToast(
            msg: error.message.toString(),
            webBgColor: 'linear-gradient(to right, #ff0000, #ff0000)',
          );
        }
      }, (final res) {
        emit(UserDeleted(res));
        showToast(msg: res.message!);
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  FutureOr<void> _loadUsers(final LoadUsers event, final Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      emit(UserLoading());
      final response = await _repository
          .loadUsers(event.filterRequest ?? UsersFilterRequest());
      await response.fold((final error) async {
        if (error.customErrorCode == 4042) {
          await _appRepository.clearData();
          await getIt.get<DioClient>().updateAuthToken();
          emit(UserNotFound());
          return;
        }
        emit(UserError(error.message.toString()));
      }, (final res) {
        emit(UserLoaded(res));
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }

  FutureOr<void> _inviteUser(final InviteUser event, final Emitter<UserState> emit) async {
    try {
      final response = await _repository.inviteUser(event.inviteUserRequest);
      response.fold((final error) {
        emit(UserAlreadyExists(error.message ?? ""));
        showToast(
          msg: error.message.toString(),
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
      }, (final res) {
        emit(UserInvited(res.message));
      });
    } on Exception catch (e) {
      emit(UserError(e.toString()));
    }
  }
}
