import 'package:campaign_flutter_frontend/core/data/network/dio_client.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/app_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/users/create_password_request.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/powered_by_footer_widget.dart';
import 'package:flutter/material.dart';
import 'package:campaign_flutter_frontend/core/navigation/navigation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class CreatePasswordScreen extends StatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  ValueNotifier<bool?> isEqual = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    passwordController.addListener(_checkPasswords);
    confirmPasswordController.addListener(_checkPasswords);
  }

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
                      child:
                          BlocConsumer<AuthenticationBloc, AuthenticationState>(
                        listener: (final context, final state) {
                          if (state is AuthLoading) {
                            showLoaderDialog(context);
                          } else if (state is PasswordCreated) {
                            Navigator.of(context).pop();
                            _showSuccessDialog(context);
                          } else if (state is PasswordCreateFailure) {
                            Navigator.of(context).pop();
                            showToast(
                              msg: AppStrrings.unableToCreatePassword,
                              webBgColor:
                                  "linear-gradient(to right, #ff0000, #ff0000)",
                            );
                          }
                        },
                        builder: (final context, final state) {
                          return Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 32.0),
                            constraints: const BoxConstraints(maxWidth: 500),
                            child: SingleChildScrollView(
                              child: Form(
                                key: _formKey,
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
                                      AppStrrings.createPassword,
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
                                      AppStrrings.password,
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
                                      AppStrrings.confirmPassword,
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
                                    const SizedBox(height: 16),
                                    BuildButton(
                                      width: double.infinity,
                                      text: AppStrrings.savePassword,
                                      onPressed: () => _savePassword(state),
                                    ),
                                    const SizedBox(
                                      height: 50,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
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
  }

  /// save password logic
  void _savePassword(final AuthenticationState state) {
    setState(() {
      _isSubmitting = true;
    });
    if (confirmPasswordController.text.isEmpty) {
      showToast(
        msg: AppStrrings.pleaseEnterTheConfirmPassword,
        webBgColor: "linear-gradient(to right, #ff0000, #ff4d4d)",
      );
      return;
    }
    if (passwordController.text != confirmPasswordController.text) {
      showToast(
        msg: AppStrrings.passwordsDoNotMatch,
        webBgColor: "linear-gradient(to right, #ff0000, #ff4d4d)",
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      if (state is AcceptedInvite) {
        final CreatePasswordRequest request = CreatePasswordRequest(
          email: state.response.result!.email!,
          password: passwordController.text,
        );
        context
            .read<AuthenticationBloc>()
            .add(CreatePassword(request: request));
      }
    }
  }

  Widget _buildPasswordField(
    final String label,
    final VoidCallback onPressed,
    final TextEditingController controller, {
    final bool obscure = true,
  }) {
    return TextFormField(
      obscureText: obscure,
      controller: controller,
      decoration: InputDecoration(
        hintText: '${AppStrrings.enter} $label',
        prefixIcon: const Icon(Icons.lock),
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

  void _showSuccessDialog(final BuildContext context) async {
    await showDialog(
      context: context,
      builder: (final BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500, // Maximum width
              minWidth: 300, // Minimum width
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 60, color: Colors.black),
                  const SizedBox(height: 16),
                  const Text(
                    AppStrrings.passwordCreatedSuccessfully,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    AppStrrings.passwordSetLoginCredentials,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  BuildButton(
                    text: AppStrrings.continueText,
                    onPressed: () async {
                      Navigator.pop(context);
                      final AppRepository appRepository =
                          getIt.get<AppRepository>();
                      await appRepository.clearData();
                      await getIt.get<DioClient>().updateAuthToken();
                      if (context.mounted) {
                        await AutoRouter.of(context)
                            .replaceAll([const LoginRoute()]);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
