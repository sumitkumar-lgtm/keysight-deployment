import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/microsoft_login_mixin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/authentication_bloc.dart';

@RoutePage()
class MicrosoftSignInScreen extends StatefulWidget {
  const MicrosoftSignInScreen({super.key});

  @override
  State<MicrosoftSignInScreen> createState() => _MicrosoftSignInScreenState();
}

class _MicrosoftSignInScreenState extends State<MicrosoftSignInScreen>
    with MicrosoftLoginMixin {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      initOAuth(); // Ensures navigatorKey is initialized
      // if (MicrosoftLoginRedirect.hasToken) {
      //   _msLogin(context);
      // }
      _msLogin(context);
    });
    super.initState();
  }

  bool _isLoading = false;

  void _msLogin(final BuildContext context) async {
    final AppRepository appRepo = getIt.get<AppRepository>();
    int retryCount = int.tryParse(await appRepo.readRetryCount() ?? '0') ?? 0;
    if (retryCount >= 3) {
      await appRepo.setRetryCount('0');
      if (context.mounted) {
        ssoDisabledDialog(
          context,
          message: AppStrrings.unableToLoginViaSso,
        );
      }
      return;
    } else {
      retryCount += 1;
      await appRepo.setRetryCount(retryCount.toString());
      final MsloginResponse? response = await login();
      if (response == null) {
        return;
      }
      await appRepo.saveIdToken(response.idToken);
      await appRepo.saveMsAccessToken(response.accessToken);
      if (context.mounted) {
        context
            .read<AuthenticationBloc>()
            .add(MsLogin(token: response.idToken));
      }
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (final context, final constraints) {
          return Center(
            child: BlocConsumer<AuthenticationBloc, AuthenticationState>(
              listener: (final context, final state) {
                if (state is AuthLoading) {
                  _isLoading = true;
                  showLoaderDialog(context);
                } else if (state is Authenticated) {
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await AutoRouter.of(context)
                        .replaceAll([const DashboardRoute()]);
                  });
                } else if (state is UnAuthenticated) {
                  if (_isLoading) {
                    Navigator.of(context).pop(); // Close the loader dialog
                    _isLoading = false;
                  }
                } else if (state is PolicyNotAccepted) {
                  if (_isLoading) {
                    Navigator.of(context).pop(); // Close the loader dialog
                    _isLoading = false;
                  }
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await AutoRouter.of(context)
                        .push(const MicrosoftSsoRoute());
                  });
                } else if (state is SsoDisabled) {
                  if (_isLoading) {
                    Navigator.of(context).pop(); // Close the loader dialog
                    _isLoading = false;
                  }
                  ssoDisabledDialog(context);
                }
              },
              builder: (final context, final state) {
                return Center(
                  child: Image.asset(
                    AssetsPaths.logo,
                    height: 40,
                  ), // Keysight logo,
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Show SSO Disabled Dialog for future use if needed
  // Future<void> _ssoDisabledDialog(BuildContext context) {
  //   return showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (context) {
  //         return Dialog(
  //           shape:
  //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //           child: Padding(
  //             padding: const EdgeInsets.all(24),
  //             child: SizedBox(
  //               width: MediaQuery.of(context).size.width * 0.22,
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   SelectableText(
  //                     "It looks like your SSO is Disabled. Kindly contact administrator.\nEmail: pdl-ma-star-team@keysight.com",
  //                     style: const TextStyle(
  //                         fontSize: 18, fontWeight: FontWeight.w500),
  //                     textAlign: TextAlign.center,
  //                   ),
  //                   const SizedBox(
  //                     height: 16,
  //                   ),
  //                   BuildButton(
  //                     text: "Ok",
  //                     onPressed: () async {
  //                       final AppRepository appRepository =
  //                           getIt.get<AppRepository>();
  //                       await appRepository.clearData();
  //                       (web.window).close();
  //                     },
  //                   )
  //                 ],
  //               ),
  //             ),
  //           ),
  //         );
  //       });
  // }
}
