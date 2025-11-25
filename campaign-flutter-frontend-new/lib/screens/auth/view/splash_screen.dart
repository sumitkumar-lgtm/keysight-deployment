import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/navigation/navigation.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthenticationBloc>().add(CheckAuthentication());
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthenticationBloc, AuthenticationState>(
        listener: (final context, final state) {
          if (state is Authenticated) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              await AutoRouter.of(context).replaceAll([const DashboardRoute()]);
            });
          } else if (state is UnAuthenticated) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              await AutoRouter.of(context).replaceAll([const SignInRoute()]);
            });
          }
        },
        child: Center(
          child: Image.asset(
            AssetsPaths.logo,
            height: 25,
          ), // KeySight logo,
        ),
      ),
    );
  }
}
