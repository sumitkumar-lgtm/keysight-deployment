import '../../screens/auth/bloc/authentication_bloc.dart';
import '../core.dart';
import '../providers/user_provider.dart';

class LoginGuard extends AutoRouteGuard {
  @override
  Future<void> onNavigation(
    final NavigationResolver resolver,
    final StackRouter router,
  ) async {
    final refreshToken = await getIt<AppRepository>().readRefreshToken();
    bool isLoggedIn = getIt<AuthenticationBloc>().state is Authenticated &&
        refreshToken != null;
    if (!isLoggedIn && refreshToken != null) {
      final AppRepository appRepository = getIt.get<AppRepository>();
      final response = await appRepository.fetchUser();
      response.fold((final error) {
        isLoggedIn = false;
      }, (final res) {
        if (res.success != null && res.success!) {
          isLoggedIn = true;
          getIt<UserProvider>().setUser(res.data!);
        } else {
          isLoggedIn = false;
        }
      });
    }
    if (isLoggedIn) {
      await router.replaceAll([const DashboardRoute()]);
    } else {
      await getIt.get<AppRepository>().cleartTokens();
      await getIt.get<DioClient>().updateAuthToken();
      resolver.next(true);
    }
  }
}
