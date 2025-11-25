import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/data/network/dio_client.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import '../../screens/auth/bloc/authentication_bloc.dart';
import '../data/repositories/app_repository.dart';
import '../di/service_locator.dart';
import '../navigation/routes.gr.dart';

class AuthGuard extends AutoRouteGuard {
  @override
  void onNavigation(
    final NavigationResolver resolver,
    final StackRouter router,
  ) async {
    final refreshToken = await getIt<AppRepository>().readRefreshToken();
    final user = getIt<UserProvider>().user;
    bool isServerDown = false;
    bool isLoggedIn =
        getIt<AuthenticationBloc>().state is Authenticated || user != null;
    if (!isLoggedIn && refreshToken != null) {
      final AppRepository appRepository = getIt.get<AppRepository>();
      final response = await appRepository.fetchUser();
      response.fold((final error) {
        if (error.statusCode == 502 || error.statusCode == 503) {
          isServerDown = true;
        }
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
      resolver.next(true);
    } else {
      if (isServerDown) {
        return;
      }
      if (router.current.name != SignInRoute.name) {
        await getIt.get<AppRepository>().cleartTokens();
        await getIt.get<DioClient>().updateAuthToken();
        await router.replaceAll([const MicrosoftSignInRoute()]);
      } else {
        await router.replaceAll([const SignInRoute()]);
      }
    }
  }
}
