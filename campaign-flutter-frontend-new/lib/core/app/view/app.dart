import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/providers/campaign_request_provider.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_field_campaign_bloc/additional_field_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_form_review_bloc/additional_form_review_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/duplicate_campaigns_bloc/duplicate_camapigns_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/export_campaign_bloc/export_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/admin_campaign_fields_bloc/admin_campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/campaign_fields_bloc/campaign_fields_bloc.dart';
import 'package:campaign_flutter_frontend/screens/profile/blocs/user_profile_bloc/userprofile_bloc.dart';
import 'package:campaign_flutter_frontend/screens/users/bloc/user_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../../l10n/arb/app_localizations.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(final BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (final context) => AppProvider()),
        ChangeNotifierProvider(create: (final context) => UserProvider()),
        ChangeNotifierProvider(
          create: (final context) => CampaignRequestProvider(),
        ),
      ],
      child: const AppView(),
    );
  }
}

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  // ignore: diagnostic_describe_all_properties, diagnostic_describe_all_children
  final router = getIt<AppRouter>();

  @override
  void initState() {
    super.initState();
    _registerUserProviderToServiceLocator();
    _registerCampaigenRequestToServiceLocator();
    _registerAuthenticationBlocToServiceLocator();
  }

  @override
  Widget build(final BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (final context) => AuthenticationBloc(),
        ),
        BlocProvider(create: (final context) => UserBloc()),
        BlocProvider(create: (final context) => CampaignBloc()),
        BlocProvider(create: (final context) => FetchCampaignBloc()),
        BlocProvider(create: (final context) => AdminCampaignFieldsBloc()),
        BlocProvider(create: (final context) => AdditionalFieldCampaignBloc()),
        BlocProvider(create: (final context) => ExportCampaignBloc()),
        BlocProvider(
          create: (final context) => AdditionalFormReviewBloc(),
        ),
        BlocProvider(create: (final context) => CampaignFieldsBloc()),
        BlocProvider(create: (final context) => CampaignTemplateBloc()),
        BlocProvider(create: (final context) => DuplicateCamapignsBloc()),
        BlocProvider(
          create: (final context) => UserprofileBloc(
            appRepository: getIt<AppRepository>(),
            userProvider: getIt<UserProvider>(),
          ),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerDelegate: AutoRouterDelegate(router),
        routeInformationParser: router.defaultRouteParser(),
        theme: myTheme,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (final context, final child) {
          final shortcuts = <ShortcutActivator, Intent>{
            const SingleActivator(LogicalKeyboardKey.escape):
                const DoNothingAndStopPropagationIntent(),
          };

          final actions = <Type, Action<Intent>>{
            DismissIntent: DoNothingAction(),
          };

          return Shortcuts(
            shortcuts: shortcuts,
            child: Actions(
              actions: actions,
              child: Focus(
                autofocus: true,
                child: PopScope(
                  canPop: false,
                  child: child!,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _registerUserProviderToServiceLocator() {
    if (getIt.isRegistered<UserProvider>()) return;
    getIt.registerSingleton<UserProvider>(UserProvider());
  }

  void _registerCampaigenRequestToServiceLocator() {
    if (getIt.isRegistered<CampaignRequestProvider>()) return;
    getIt.registerSingleton<CampaignRequestProvider>(CampaignRequestProvider());
  }

  void _registerAuthenticationBlocToServiceLocator() {
    if (getIt.isRegistered<AuthenticationBloc>()) return;
    getIt.registerSingleton<AuthenticationBloc>(AuthenticationBloc());
  }
}
