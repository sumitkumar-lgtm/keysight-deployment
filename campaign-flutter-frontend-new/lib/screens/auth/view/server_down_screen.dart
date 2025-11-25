import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';

@RoutePage()
class ServerDownScreen extends StatelessWidget {
  const ServerDownScreen({
    super.key,
    this.returnPath,
  });

  final String? returnPath;

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(AppStrrings.serverUnavailable),
            const SizedBox(height: 20),
            BuildButton(
              onPressed: () async {
                await context.router.popAndPush(DashboardRoute());
                // context.router.replaceNamed(returnPath);
              },
              text: "Retry",
            ),
          ],
        ),
      ),
    );
  }
}
