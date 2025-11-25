import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/navigation/navigation.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/microsoft_login_mixin.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/auth/bloc/authentication_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/models/users/get_users_response.dart';
import 'package:web/web.dart' as web;

final Map<String, int> routeToIndex = {
  DashboardRoute.name: 0,
  UserRoute.name: 1,
  CampaignFieldsRoute.name: 2,
  TeamRoute.name: 3,
  NotificationsRoute.name: 4,
  CampaignTemplateRoute.name: 5,
};

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with MicrosoftLoginMixin {
  @override
  void initState() {
    initOAuth();
    super.initState();
    if (getIt.get<UserProvider>().user == null) {
      context.read<AuthenticationBloc>().add(CheckAuthentication());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentRouteName = AutoRouter.of(context).current.name;
    if (routeToIndex.containsKey(currentRouteName)) {
      selectedIndex.value = routeToIndex[currentRouteName]!;
    }
  }

  void _logoutDialog(final BuildContext context) async {
    await showDialog(
        context: context,
        builder: (final BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            contentPadding: const EdgeInsets.all(24),
            title: const Text(AppStrrings.logout),
            content: const Text(AppStrrings.areYouSureYouWantToLogout),
            actions: [
              Row(
                children: [
                  BuildButton(
                      text: AppStrrings.cancel,
                      width: 100,
                      textColor: Colors.black,
                      bgColor: Colors.white,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },),
                  const Spacer(),
                  BuildButton(
                      text: "Logout",
                      width: 100,
                      onPressed: () async {
                        context.read<AuthenticationBloc>().add(const LogOut());
                      },),
                ],
              ),
            ],
          );
        },);
  }

  final selectedIndex = getIt<ValueNotifier<int>>();

  Widget buildDrawerItem(final int index, final String assetName, final String title,
      [final VoidCallback? onTapCallback,final  Widget? trailing,]) {
    return ValueListenableBuilder(
      valueListenable: selectedIndex,
      builder: (final context, final currentIndex, final _) {
        final isSelected = currentIndex == index;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: isSelected
              ? BoxDecoration(
                  color: const Color.fromRGBO(245, 245, 245, 1),
                  borderRadius: BorderRadius.circular(2.8),
                )
              : null,
          child: ListTile(
            leading: SvgPicture.asset(
              assetName,
              height: 20,
              width: 20,
            ),
            title: Text(title),
            onTap: () {
              selectedIndex.value = index;

              if (onTapCallback != null) {
                onTapCallback();
              }
            },
            trailing: trailing,
          ),
        );
      },
    );
  }

  @override
  Widget build(final BuildContext context) {
    User? user = getIt.get<UserProvider>().user;
    return Drawer(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      backgroundColor: Colors.white,
      child: BlocListener<AuthenticationBloc, AuthenticationState>(
        listener: (final context, final state) {
          if (state is Authenticated) {
            setState(() {
              user = getIt.get<UserProvider>().user;
            });
          }
          if (state is UnAuthenticated) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              await AutoRouter.of(context).replaceAll([const SignInRoute()]);
            });
          }
          if (state is LogoutSuccess) {
            (web.window).close();
            getIt.get<UserProvider>().clearUser();
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              await AutoRouter.of(context).replaceAll([const SignInRoute()]);
              await logout();
            });
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                padding: const EdgeInsets.only(top: 20.0),
                margin: const EdgeInsets.only(
                  bottom: 0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        selectedIndex.value = 0;
                        if (AutoRouter.of(context).current.name !=
                            DashboardRoute.name) {
                          await AutoRouter.of(context).replaceAll([
                            const DashboardRoute(),
                          ], updateExistingRoutes: false,);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: Image.asset(
                          AssetsPaths.logo,
                          height: 25,
                        ), // KeySight logo
                      ),
                    ),
                    buildDrawerItem(
                        0, AssetsPaths.dashboardIcon, AppStrrings.dashboard,
                        () async {
                      if (AutoRouter.of(context).current.name !=
                          DashboardRoute.name) {
                        await AutoRouter.of(context).replaceAll([
                          const DashboardRoute(),
                        ], updateExistingRoutes: false,);
                      }
                    }),
                    const SizedBox(
                      height: 10,
                    ),
                    const Divider(
                      indent: 20,
                      endIndent: 20,
                      color: Color.fromRGBO(229, 229, 229, 1),
                    ),
                  ],
                ),
              ),
              if (user != null) ...[
                if (user.role == UserRole.admin.role) ...[
                  buildDrawerItem(
                      1, AssetsPaths.userIcon, AppStrrings.usersRoles, () async {
                    if (AutoRouter.of(context).current.name != UserRoute.name) {
                      await AutoRouter.of(context).push(const UserRoute());
                    }
                  }),
                ],
                if (user.role == UserRole.admin.role) ...[
                  buildDrawerItem(2, AssetsPaths.campaignFieldIcon,
                      AppStrrings.campaignFields, () async {
                    if (AutoRouter.of(context).current.name !=
                        CampaignFieldsRoute.name) {
                      await AutoRouter.of(context).push(const CampaignFieldsRoute());
                    }
                  }),
                ],

                if (user.role == UserRole.admin.role) ...[
                  buildDrawerItem(5, AssetsPaths.campaignFieldIcon,
                      AppStrrings.campaignTemplate, () async {
                    if (AutoRouter.of(context).current.name !=
                        CampaignTemplateRoute.name) {
                      await AutoRouter.of(context)
                          .push(const CampaignTemplateRoute());
                    }
                  }),
                ],
                // for future use
                // buildDrawerItem(
                //   4,
                //   AssetsPaths.notificationsIcon,
                //   "Notifications",
                //   () {
                //     if (AutoRouter.of(context).current.name !=
                //         NotificationsRoute.name) {
                //       AutoRouter.of(context).push(NotificationsRoute());
                //     }
                //   },
                //   Badge(
                //     backgroundColor: Colors.amber,
                //     label: Text("2"),
                //   ),
                // ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListTile(
                  leading: SvgPicture.asset(
                    AssetsPaths.logoutIcon,
                    height: 20,
                    width: 20,
                  ),
                  title: const Text(AppStrrings.logout),
                  onTap: () {
                    _logoutDialog(context);
                  },
                ),
              ),
              const Spacer(),
              // const SizedBox(height: 12,),
              const Divider(
                indent: 20,
                endIndent: 20,
                color: Color.fromRGBO(229, 229, 229, 1),
              ),
              Tooltip(
                message: AppStrrings.clickToView,
                child: InkWell(
                  onTap: openUrl,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 8.0,),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          AppStrrings.poweredBy,
                          style: TextStyle(
                              fontSize: 14,
                              color: Color.fromRGBO(118, 118, 118, 1),
                              fontWeight: FontWeight.w400,),
                        ),
                        const SizedBox(
                          width: 6,
                        ),
                        SvgPicture.asset(
                          AssetsPaths.witsLabLogo,
                          height: 40,
                          width: 80,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
