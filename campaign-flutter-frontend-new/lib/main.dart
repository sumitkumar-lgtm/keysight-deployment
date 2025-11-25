import 'dart:async';
import 'dart:developer';

import 'package:campaign_flutter_frontend/core/app/view/app.dart';
import 'package:campaign_flutter_frontend/core/utils/microsoft_login_mixin.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/di/service_locator.dart';

void main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    MicrosoftLoginRedirect.get();
    FilePicker.platform; // Ensure plugin is registered
    // setUrlStrategy(PathUrlStrategy()); // ← this removes the hash
    await dotenv.load(fileName: '.env');
    await setupDependencyLocator();
    runApp(
      const AppView(),
    );
  }, (final onError, final stackTrace) {
    log(onError.toString());
  });
}
