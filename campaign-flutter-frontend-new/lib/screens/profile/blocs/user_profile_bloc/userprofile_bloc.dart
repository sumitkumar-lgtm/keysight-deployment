import 'package:campaign_flutter_frontend/core/data/repositories/app_repository.dart';
import 'package:campaign_flutter_frontend/core/models/users/get_users_response.dart';
import 'package:campaign_flutter_frontend/core/providers/user_provider.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'userprofile_event.dart';
part 'userprofile_state.dart';

class UserprofileBloc extends Bloc<UserprofileEvent, UserProfileState> {
  UserprofileBloc({required this.appRepository, required this.userProvider})
      : super(UserprofileInitial()) {
    on<UserProfileGetEvent>((final event, final emit) async {
      if (event.isLoading == true) {
        emit(UserProfileLoadingState());
      }
      final response = await appRepository.fetchUser();

      response.fold((final error) {
        emit(
          UserProfileErrorState(
            message: "${error.message}",
            user: state.user,
          ),
        );
      }, (final res) {
        if (res.success != null && res.success!) {
          userProvider.setUser(res.data!);

          emit(UserProfileGetState(user: userProvider.user));
        }
      });
    });

    on<UserProfileUpdateEvent>((final event, final emit) async {
      emit(UserProfileUpdateLoadingState(user: state.user));
      final response = await appRepository.updateUser(event.user);

      response.fold((final error) {
        emit(
          UserProfileUpdateErrorState(
            message: "${error.message}",
            user: state.user,
          ),
        );

        showToast(
          msg: "${error.message}",
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
      }, (final res) {
        emit(UserProfileUpdateSuccessState(user: state.user));
        showToast(
          msg: AppStrrings.userDetailsUpdated,
        );
      });
    });
  }

  final AppRepository appRepository;
  final UserProvider userProvider;
}
