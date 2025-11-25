import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/navigation/navigation.dart';
import '../../../core/utils/helper_functions.dart';

@RoutePage()
class AcceptInviteScreen extends StatefulWidget {
  const AcceptInviteScreen({super.key});

  @override
  State<AcceptInviteScreen> createState() => _AcceptInviteScreenState();
}

class _AcceptInviteScreenState extends State<AcceptInviteScreen> {
  late String? token;
  @override
  void initState() {
    token = AutoRouter.of(context).current.queryParams.rawMap['token'];
    if (token != null) {
      context.read<AuthenticationBloc>().add(AcceptInvite(token: token!));
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    if (token == null) {
      return const Scaffold(
        body: Center(child: Text(AppStrrings.invalidOrMissingToken)),
      );
    }

    return Scaffold(
      body: Center(
        child: BlocBuilder<AuthenticationBloc, AuthenticationState>(
          builder: (final context, final state) {
            if (state is AcceptedInvite) {
              if (state.response.result!.ssoEnabled! &&
                  !(state.response.result?.isPasswordEnabled ?? false)) {
                showToast(
                  msg: AppStrrings.acceptedInviteLoginSso,
                  webBgColor: "linear-gradient(to right, #28a745, #28a745)",
                );
                WidgetsBinding.instance.addPostFrameCallback((final _) async {
                  await AutoRouter.of(context).replaceAll(
                    [const SignInRoute()],
                  );
                });
              } else {
                WidgetsBinding.instance.addPostFrameCallback((final _) async {
                  await AutoRouter.of(context)
                      .replaceAll([const CreatePasswordRoute()]);
                });
              }
            } else if (state is AcceptInvitateFailure) {
              Future.delayed(const Duration(seconds: 2), () {
                if (context.mounted) {
                  WidgetsBinding.instance.addPostFrameCallback((final _) async {
                    await AutoRouter.of(context).replaceAll(
                      [const LoginRoute()],
                    );
                  });
                }
              });
              return const Center(
                child: Text(AppStrrings.failedToAcceptInvitation),
              );
            } else if (state is InvitationAlreadySent) {
              return Text(state.errorMessage.toString());
            } else if (state is AuthLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AdaptivePlatformLoader(),
                SizedBox(
                  height: 10,
                ),
                Text(AppStrrings.acceptingInvitation),
              ],
            );
          },
        ),
      ),
    );
  }
}
