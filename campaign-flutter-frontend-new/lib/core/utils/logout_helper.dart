import '../core.dart';
import '../providers/user_provider.dart';

class LogoutHelper {
  static void logoutOnTokenExpire(final String errorMessage) async {
    showToast(
      msg: errorMessage,
      webBgColor: 'linear-gradient(to right, #ff0000, #ff0000)',
    );
    logoutUser();
  }

  static void logoutUser() async {
    await getIt.get<AppRepository>().clearData();
    getIt.get<UserProvider>().clearUser();
    await getIt.get<DioClient>().updateAuthToken();
    await getIt<AppRouter>().replaceAll([const MicrosoftSignInRoute()]);
  }
}
