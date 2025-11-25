import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/providers/user_provider.dart';
import '../../../core/utils/microsoft_login_mixin.dart';
import '../../widgets/powered_by_footer_widget.dart';
import '../bloc/authentication_bloc.dart';

@RoutePage()
class MicrosoftSsoScreen extends StatefulWidget {
  const MicrosoftSsoScreen({super.key});

  @override
  State<MicrosoftSsoScreen> createState() => _MicrosoftSsoScreenState();
}

class _MicrosoftSsoScreenState extends State<MicrosoftSsoScreen>
    with MicrosoftLoginMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      initOAuth(); // Ensures navigatorKey is initialized
    });
  }

  bool _isLoading = false;

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (final context, final constraints) {
          final bool isMobile = constraints.maxWidth < 600;
          return Center(
            child: BlocConsumer<AuthenticationBloc, AuthenticationState>(
              listener: (final context, final state) async {
                if (state is Authenticated) {
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await AutoRouter.of(context)
                        .replaceAll([const DashboardRoute()]);
                  });
                } else if (state is UnAuthenticated) {
                  if (_isLoading) {
                    Navigator.of(context).pop(); // Close the loader dialog
                    _isLoading = false;
                  }
                  getIt.get<UserProvider>().clearUser();
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await context.router.replaceAll([const SignInRoute()]);
                  });
                  await logout();
                }
              },
              builder: (final context, final state) {
                return Row(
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
                                    const BoxConstraints(maxWidth: 500),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Image.asset(
                                      AssetsPaths.logo,
                                      height: 30,
                                    ),
                                    const SizedBox(height: 20),
                                    SvgPicture.asset(AssetsPaths.microsoftLogo),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    const Text(
                                      AppStrrings.signIn,
                                      style: TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    RichText(
                                      text: TextSpan(
                                        text:
                                            AppStrrings.microsoftSharingNotice,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text: AppStrrings.privacyPolicy,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              color: Color.fromRGBO(
                                                0,
                                                164,
                                                239,
                                                1,
                                              ),
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () async {
                                                await showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (final BuildContext context) {
                                                    return Dialog(
                                                      child: ConstrainedBox(
                                                        constraints: BoxConstraints(
                                                          minWidth: 450,
                                                        ),
                                                        child: SizedBox(
                                                          width: MediaQuery.of(context).size.width * 0.35,
                                                          child: Padding(
                                                            padding: const EdgeInsets.all(16.0),
                                                            child: SingleChildScrollView(
                                                              child: Column(
                                                                children: [
                                                                  Align(
                                                                    alignment: Alignment.centerRight,
                                                                    child: InkWell(
                                                                      onTap: () async {
                                                                        await AutoRouter.of(context).maybePop();
                                                                      },
                                                                      child: Icon(Icons.close),
                                                                    ),
                                                                  ),
                                                                  SelectableText(
                                                                    "Privacy Policy",
                                                                    style: TextStyle(
                                                                      fontSize: 24,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(height: 10,),
                                                                  SelectableText(
                                                                    AppStrrings.privacyPolicyText,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },  // show policy in dialog box
                                          ),
                                          const TextSpan(
                                            text: " ${AppStrrings.and} ",
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          TextSpan(
                                            text: AppStrrings.termsOfService,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              color: Color.fromRGBO(
                                                0,
                                                164,
                                                239,
                                                1,
                                              ),
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap = () async {
                                                await showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (final BuildContext context) {
                                                    return Dialog(
                                                      child: ConstrainedBox(
                                                        constraints: BoxConstraints(
                                                          minWidth: 450,
                                                        ),
                                                        child: SizedBox(
                                                          width: MediaQuery.of(context).size.width * 0.35,
                                                          child: Padding(
                                                            padding: const EdgeInsets.all(16.0),
                                                            child: SingleChildScrollView(
                                                              child: Column(
                                                                children: [
                                                                  Align(
                                                                    alignment: Alignment.centerRight,
                                                                    child: InkWell(
                                                                      onTap: () async {
                                                                        await AutoRouter.of(context).maybePop();
                                                                      },
                                                                      child: Icon(Icons.close),
                                                                    ),
                                                                  ),
                                                                  SelectableText(
                                                                    "Terms Of Service",
                                                                    style: TextStyle(
                                                                      fontSize: 24,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(height: 10,),
                                                                  SelectableText(
                                                                    AppStrrings.termsOfServiceText,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              },  // show terms of service in dialog box
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 24,
                                    ),
                                    Row(
                                      children: [
                                        BuildButton(
                                          text: AppStrrings.cancel,
                                          bgColor: Colors.white,
                                          textColor: Colors.black,
                                          onPressed: () {
                                            context
                                                .read<AuthenticationBloc>()
                                                .add(PolicyAcceptanceCancel());
                                          },
                                        ),
                                        const Spacer(),
                                        BuildButton(
                                          text: AppStrrings.continueText,
                                          bgColor: Colors.black,
                                          textColor: Colors.white,
                                          onPressed: () {
                                            context
                                                .read<AuthenticationBloc>()
                                                .add(
                                                  AcceptPolicy(
                                                    UpdateUserProfileRequest(
                                                      isPolicyAccepted: true,
                                                    ),
                                                  ),
                                                );
                                          },
                                        ),
                                        const SizedBox(
                                          height: 100,
                                        ),
                                      ],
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
                );
              },
            ),
          );
        },
      ),
    );
  }
}
