import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/microsoft_login_mixin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/common_widgets.dart';
import '../../widgets/divider_with_text.dart';
import '../../widgets/powered_by_footer_widget.dart';
import '../bloc/authentication_bloc.dart';

@RoutePage()
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> with MicrosoftLoginMixin {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      initOAuth(); // Ensures navigatorKey is initialized
      if (MicrosoftLoginRedirect.hasToken) {
        _msLogin(context);
      }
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
          final bool isMobile = constraints.maxWidth < 600;
          return Center(
            child: BlocConsumer<AuthenticationBloc, AuthenticationState>(
              listener: (final context, final state) {
                if (state is AuthLoading) {
                  _isLoading = true;
                  showLoaderDialog(context);
                } else if (state is Authenticated) {
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await context.router.replaceAll([const DashboardRoute()]);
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
                  child: Row(
                    children: [
                      if (!isMobile)
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              image: DecorationImage(
                                image: AssetImage(
                                  AssetsPaths.pattern,
                                ), // Optional pattern
                                fit: BoxFit.fill,
                                colorFilter: ColorFilter.mode(
                                  Colors.black54,
                                  BlendMode.darken,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        flex: 8,
                        child: Stack(
                          children: [
                            Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 24,
                                ),
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 400),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        AssetsPaths.logo,
                                        height: 30,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        AppStrrings.signIn,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      BuildButton(
                                        width: double.infinity,
                                        text: AppStrrings.signInWithSso,
                                        onPressed: () {
                                          _msLogin(context);
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      const DividerWithText(),
                                      const SizedBox(height: 16),
                                      BuildButton(
                                        width: double.infinity,
                                        text: AppStrrings.signInWithEmail,
                                        onPressed: () async {
                                          await AutoRouter.of(context)
                                              .push(const LoginRoute());
                                        },
                                      ),
                                      const SizedBox(
                                        height: 50,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Align(
                              alignment: Alignment.bottomCenter,
                              child: PoweredByFooterWidget(
                                onTap: openUrl,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
