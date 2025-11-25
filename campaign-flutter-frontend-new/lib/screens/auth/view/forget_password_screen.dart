import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import '../../widgets/powered_by_footer_widget.dart';

@RoutePage()
class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  InputDecoration styleTextField(
    final hintText,
    final Widget prefixIcon, [
    final Widget? suffixIcon,
  ]) {
    return InputDecoration(
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      hintText: hintText,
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
      fillColor: const Color.fromRGBO(245, 245, 245, 1),
      filled: true,
      contentPadding: const EdgeInsets.all(16),
    );
  }

  void closeLoader() {
    if (_isLoading && mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.pop(context);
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
              listener: (final context, final state) async {
                if (state is ForgotPasswordSuccess) {
                  showToast(msg: state.forgotPasswordResponse!.message!);
                  await context.router.replaceAll([const LoginRoute()]);
                }
                if (state is ForgotPasswordFailure ||
                    state is UserDoesNotExist) {
                  closeLoader();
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
                              fit: BoxFit.cover,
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
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Image.asset(
                                        AssetsPaths.logo,
                                        height: 30,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        AppStrrings.forgotPassword,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        AppStrrings.enterRegisteredEmailToReset,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      TextFormField(
                                        controller: _emailController,
                                        decoration: styleTextField(
                                          AppStrrings.enterEmailId,
                                          Transform.scale(
                                            scale: 0.6,
                                            child: SvgPicture.asset(
                                              AssetsPaths.userIcon,
                                            ),
                                          ),
                                        ),
                                        onChanged: (final value) =>
                                            _isSubmitting
                                                ? _formKey.currentState!
                                                    .validate()
                                                : null,
                                        validator: emailValidator,
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () async {
                                            await AutoRouter.of(context)
                                                .replaceAll(
                                              [const LoginRoute()],
                                            );
                                          },
                                          child: const Text(
                                            AppStrrings.login,
                                            style: TextStyle(
                                              color: Colors.black54,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      BuildButton(
                                        width: double.infinity,
                                        text: AppStrrings.sendMail,
                                        onPressed: () {
                                          setState(() {
                                            _isSubmitting = true;
                                          });
                                          if (_formKey.currentState!
                                              .validate()) {
                                            final ForgotPasswordRequest
                                                request = ForgotPasswordRequest(
                                              email:
                                                  _emailController.text.trim(),
                                            );
                                            context
                                                .read<AuthenticationBloc>()
                                                .add(
                                                  ForgotPassword(
                                                    request: request,
                                                  ),
                                                );
                                            setState(() {
                                              _isLoading = true;
                                            });
                                            showLoaderDialog(context);
                                          }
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
