import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/microsoft_login_mixin.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../widgets/powered_by_footer_widget.dart';

@RoutePage()
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with MicrosoftLoginMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscure = true;
  bool _isSubmitting = false;
  bool _isLoading = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      initOAuth(); // Ensures navigatorKey is initialized
    });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _login(final BuildContext context) async {
    // Add your login logic here
    setState(() {
      _isSubmitting = true;
    });
    if (_formKey.currentState!.validate()) {
      final request = LoginRequest(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      context.read<AuthenticationBloc>().add(LogIn(request: request));
    }
  }

  InputDecoration styleTextField(
    final String hintText,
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
                                        AppStrrings.signIn,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      const Text(AppStrrings.email),
                                      const SizedBox(height: 5),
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
                                        validator: emailValidator,
                                        textCapitalization:
                                            TextCapitalization.none,
                                        onChanged: _isSubmitting
                                            ? (final val) => _formKey
                                                .currentState!
                                                .validate()
                                            : null,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(AppStrrings.password),
                                      const SizedBox(height: 5),
                                      TextFormField(
                                        obscureText: _isObscure,
                                        controller: _passwordController,
                                        decoration: styleTextField(
                                          AppStrrings.enterPassword,
                                          Transform.scale(
                                            scale: 0.5,
                                            child: SvgPicture.asset(
                                              AssetsPaths.passwordLogo,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _isObscure = !_isObscure;
                                              });
                                            },
                                            color: _isObscure
                                                ? Colors.black54
                                                : Colors.black,
                                            icon: Icon(
                                              _isObscure
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons
                                                      .remove_red_eye_outlined,
                                            ),
                                          ),
                                        ),
                                        validator: validatePassword,
                                        onChanged: _isSubmitting
                                            ? (final val) => _formKey
                                                .currentState!
                                                .validate()
                                            : null,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        AppStrrings.passwordNoteMin6Chars,
                                        style: TextStyle(color: Colors.black38),
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback(
                                                    (final _) async {
                                              await AutoRouter.of(context).push(
                                                const ForgetPasswordRoute(),
                                              );
                                            });
                                          },
                                          child: const Text(
                                            AppStrrings.forgotPassword,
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
                                        text: AppStrrings.signIn,
                                        onPressed: () {
                                          _login(context);
                                        },
                                      ),
                                      const SizedBox(height: 50),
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
