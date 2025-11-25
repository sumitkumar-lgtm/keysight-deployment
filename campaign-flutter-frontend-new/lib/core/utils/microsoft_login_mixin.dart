import 'dart:developer';
import 'package:aad_oauth/aad_oauth.dart';
import 'package:aad_oauth/model/config.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/mslogin_response.dart';
import 'package:campaign_flutter_frontend/core/utils/dev_config.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:web/web.dart' as web;
import '../navigation/navigation.dart';

class MicrosoftLoginRedirect {
  static bool _hasToken = false;

  static bool get hasToken => _hasToken;
  static void clearToken() {
    _hasToken = false;
  }

  static void get() {
    final uri = Uri.base;
    // 1. First check fragment (#code=...)
    if (uri.fragment.isNotEmpty) {
      final params = Uri.splitQueryString(uri.fragment);

      params.forEach((final key, final value) {
        if (key == 'code' && value.isNotEmpty) {
          _hasToken = true;
          return;
        }
      });
    }

    // 2. Also check query (?code=...)
    if (uri.queryParameters.containsKey('code') &&
        uri.queryParameters['code']!.isNotEmpty) {
      _hasToken = true;
      return;
    }
  }
}

mixin MicrosoftLoginMixin {
  late AadOAuth oauth;

  void initOAuth() {
    final Config config = Config(
      tenant: DevConfig.tenantId,
      clientId: DevConfig.clientId,
      scope:
          'openid profile email offline_access User.Read Calendars.ReadWrite',
      redirectUri: DevConfig.redirectUri,
      navigatorKey: getIt<AppRouter>().navigatorKey,
      prompt: 'none',
      // domainHint: 'keysight.com',
      webUseRedirect: true,
    );
    try {
      oauth = AadOAuth(config);
    } on Exception catch (e) {
      log(e.toString());
    }
  }

  Future<MsloginResponse?> login() async {
    try {
      final result = await oauth.login();
      result.fold(
        (final failure) async {
          await logout();
          final Config config = Config(
            tenant: DevConfig.tenantId,
            clientId: DevConfig.clientId,
            scope:
                'openid profile email offline_access User.Read Calendars.ReadWrite',
            redirectUri: DevConfig.redirectUri,
            navigatorKey: getIt<AppRouter>().navigatorKey,
            prompt: 'select_account',
            webUseRedirect: true,
          );
          oauth = AadOAuth(config);
          await login();
        },
        (final token) => log('Logged in successfully'),
      );
      final MsloginResponse response = await getTokens();
      return response;
    } on Exception catch (e) {
      log('Login Error: $e');
      return null;
    }
  }

  Future<MsloginResponse> getTokens() async {
    final accessToken = await oauth.getAccessToken();
    final idToken = await oauth.getIdToken();
    // log tokens
    // log("Here Token: $accessToken");
    // log("Here idToken: $idToken");
    return MsloginResponse(
      accessToken: accessToken!,
      idToken: idToken!,
    );
  }

  Future<void> logout() async {
    MicrosoftLoginRedirect.clearToken();
    clearMsalInteraction();
    await oauth.logout();
  }

  void clearMsalInteraction() {
    web.window.sessionStorage
        .removeItem('msal.${DevConfig.clientId}.interaction.status');
  }
}
