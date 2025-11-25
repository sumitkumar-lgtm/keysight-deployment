import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/powered_by_footer_widget.dart';

@RoutePage()
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late String? token;

  @override
  void initState() {
    super.initState();
    token = AutoRouter.of(context).current.queryParams.rawMap['token'];
    if (token != null) {
      context
          .read<AuthenticationBloc>()
          .add(ResetPasswordSaveToken(token: token));
    }
    passwordController.addListener(_checkPasswords);
    confirmPasswordController.addListener(_checkPasswords);
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  ValueNotifier<bool?> isEqual = ValueNotifier(null);

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    isEqual.dispose();
    super.dispose();
  }

  void _checkPasswords() {
    if (passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      isEqual.value = null;
    } else if (passwordController.text == confirmPasswordController.text) {
      isEqual.value = true;
    } else {
      isEqual.value = false;
    }
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (final context, final constraints) {
          final bool isDesktop = constraints.maxWidth > 600;
          return BlocConsumer<AuthenticationBloc, AuthenticationState>(
            listener: (final context, final state) {
              if (state is AuthLoading) {
                showLoaderDialog(context);
              } else if (state is ResetPasswordSuccess) {
                WidgetsBinding.instance.addPostFrameCallback((final _) async {
                  await AutoRouter.of(context).replaceAll([const LoginRoute()]);
                });
              } else if (state is ResetPasswordFailure) {
                showToast(
                  msg: AppStrrings.resetPasswordFailed,
                  webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
                );
              }
            },
            builder: (final context, final state) {
              return Row(
                children: [
                  if (isDesktop)
                    Expanded(
                      flex: 2,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          image: DecorationImage(
                            image: AssetImage(AssetsPaths.pattern),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    flex: 8,
                    child: Stack(
                      children: [
                        Center(
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 32.0),
                            constraints: const BoxConstraints(maxWidth: 500),
                            child: Form(
                              key: _formKey,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Image.asset(
                                      AssetsPaths.logo,
                                      height: 30,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      AppStrrings.resetPassword,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    const Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(text: AppStrrings.password),
                                          WidgetSpan(
                                            child: Text(
                                              '*',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildPasswordField(
                                      () => setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      }),
                                      passwordController,
                                      obscure: _obscurePassword,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: AppStrrings.confirmPassword,
                                          ),
                                          WidgetSpan(
                                            child: Text(
                                              '*',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildPasswordField(
                                      () => setState(() {
                                        _obscureConfirmPassword =
                                            !_obscureConfirmPassword;
                                      }),
                                      confirmPasswordController,
                                      obscure: _obscureConfirmPassword,
                                    ),
                                    ValueListenableBuilder<bool?>(
                                      valueListenable: isEqual,
                                      builder: (
                                        final context,
                                        final equal,
                                        final _,
                                      ) {
                                        if (equal == null) {
                                          return const Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(height: 10),
                                              Text(
                                                AppStrrings
                                                    .passwordNoteMin6Chars,
                                                style: TextStyle(
                                                  color: Colors.black38,
                                                ),
                                              ),
                                              SizedBox(height: 5),
                                            ],
                                          );
                                        }
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const SizedBox(height: 5),
                                            Text(
                                              equal
                                                  ? AppStrrings.passwordMatched
                                                  : AppStrrings
                                                      .passwordDoesnTMatch,
                                              style: TextStyle(
                                                color: equal
                                                    ? Colors.green
                                                    : Colors.red,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 40),
                                    BuildButton(
                                      width: double.infinity,
                                      text: AppStrrings.resetPassword,
                                      onPressed: () {
                                        if (passwordController.text.trim() !=
                                            confirmPasswordController.text
                                                .trim()) {
                                          showToast(
                                            msg: AppStrrings.passwordMismatch,
                                            webBgColor:
                                                "linear-gradient(to right, #ff0000, #ff4d4d)",
                                          );
                                          return;
                                        }
                                        if (_formKey.currentState!.validate()) {
                                          setState(() {
                                            _isSubmitting = true;
                                          });
                                          final ResetPasswordRequest
                                              resetPasswordRequest =
                                              ResetPasswordRequest(
                                            password:
                                                passwordController.text.trim(),
                                            confirmPassword:
                                                confirmPasswordController.text
                                                    .trim(),
                                          );
                                          context
                                              .read<AuthenticationBloc>()
                                              .add(
                                                ResetPassword(
                                                  resetPasswordRequest,
                                                ),
                                              );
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
          );
        },
      ),
    );
  }

  Widget _buildPasswordField(
    final VoidCallback onPressed,
    final TextEditingController controller, {
    final bool obscure = true,
  }) {
    return TextFormField(
      obscureText: obscure,
      controller: controller,
      decoration: InputDecoration(
        hintText: AppStrrings.min8Characters,
        suffixIcon: IconButton(
          icon: Icon(
            obscure
                ? Icons.visibility_off_outlined
                : Icons.remove_red_eye_outlined,
          ),
          onPressed: onPressed,
        ),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
      ),
      validator: validatePassword,
      onChanged: (final value) =>
          _isSubmitting ? _formKey.currentState!.validate() : null,
    );
  }
}
