import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/routes.gr.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.isDivider = false,
    this.onBackButtonPressed,
    this.backgroundColor = Colors.transparent,
    this.leading,
    this.actions,
  });
  final String title;
  final bool showBackButton;
  final Function()? onBackButtonPressed;
  final bool isDivider;
  final Color backgroundColor;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Widget build(final BuildContext context) {
    return Column(
      children: [
        AppBar(
          scrolledUnderElevation: 0.0,
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
          iconTheme: const IconThemeData(
            color: Colors.black,
            size: 18,
          ),
          leading: leading ??
              (showBackButton && !kIsWeb
                  ? IconButton(
                      icon: Icon(
                        defaultTargetPlatform == TargetPlatform.iOS
                            ? Icons.arrow_back_ios
                            : Icons.arrow_back,
                      ),
                      onPressed: onBackButtonPressed ??
                          () => AutoRouter.of(context).maybePop(),
                    )
                  : const Offstage()),
          actions: [
            ...?actions,
            if (context.screenWidth < 880)
              IconButton(
                icon: const Icon(
                  Icons.menu,
                  size: 24,
                ),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
          ],
        ),
        if (isDivider)
          Divider(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
      ],
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(isDivider ? kToolbarHeight + 6 : kToolbarHeight);
}

class CommonWebAppbar extends StatelessWidget {
  const CommonWebAppbar({
    super.key,
    this.title,
    this.showBackButton,
    this.isDivider = true,
    this.backgroundColor = Colors.white,
    this.actions,
  });
  final String? title;
  final bool isDivider;
  final Color backgroundColor;
  final List<Widget>? actions;
  final bool? showBackButton;

  @override
  Widget build(final BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: backgroundColor),
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (showBackButton == true) ...?actions,
                    const Spacer(),
                    GestureDetector(
                      onTap: () async {
                        final currentRouteName = context.router.current.name;
                        if (currentRouteName != "ProfileRoute") {
                          await context.router.push(const ProfileRoute());
                        }
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.grey.shade200,
                            child:
                                const Icon(Icons.person, color: Colors.black),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          ChangeNotifierProvider.value(
                            value: getIt<UserProvider>(),
                            child: Builder(
                              builder: (final context) {
                                final user = getIt.get<UserProvider>().user;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.firstName ?? "Andrew",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      UserRole.values
                                              .where(
                                                (final element) =>
                                                    element.role == user?.role,
                                              )
                                              .firstOrNull
                                              ?.title ??
                                          AppStrrings.role,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Color.fromRGBO(118, 118, 118, 1),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
