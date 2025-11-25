import 'dart:developer';

import 'package:campaign_flutter_frontend/core/data/network/endpoints.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/dev_config.dart';

class FlavorConfig {
  static void initialize() {
    Endpoints.baseUrl = dotenv.env['BASE_URL'] ?? '';
    DevConfig.clientId = dotenv.env['CLIENT_ID'] ?? '';
    DevConfig.tenantId = dotenv.env['TENANT_ID'] ?? '';
    DevConfig.redirectUri = kIsWeb
        ? dotenv.env['REDIRECT_URI_WEB'] ?? ''
        : dotenv.env['REDIRECT_URI_MOBILE'] ?? '';
    log('Base URL: ${Endpoints.baseUrl}');
  }
}
