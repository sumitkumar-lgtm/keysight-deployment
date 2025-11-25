import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_appbar.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/bloc/authentication_bloc.dart';

class ResponsiveScaffold extends StatefulWidget {
  const ResponsiveScaffold({
    super.key,
    this.title,
    required this.child,
    this.actions,
    this.showCreateButton = false,
    this.showBackButton = false,
    this.buttonIcon,
    this.buttonTitle,
    this.buttonOnPressed,
    this.onTapBack,
    this.secondaryButtonWidget,
    this.webViewWidth = 880,
  });

  final String? title;
  final Widget child;
  final Widget? secondaryButtonWidget;
  final List<Widget>? actions;
  final bool showCreateButton;
  final bool showBackButton;

  final IconData? buttonIcon;
  final String? buttonTitle;
  final VoidCallback? buttonOnPressed;
  final Function()? onTapBack;

  final double webViewWidth;

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (final context, final state) {
        if (state is AuthLoading) {
          return const Center(child: AdaptivePlatformLoader());
        }
        return SelectionArea(
          child: Scaffold(
            drawer: context.screenWidth < widget.webViewWidth
                ? const Sidebar()
                : null,
            appBar: (context.screenWidth < widget.webViewWidth &&
                    widget.title != null)
                ? CommonAppBar(
                    title: widget.title ?? '',
                    showBackButton: false,
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: GestureDetector(
                        onTap: () => context.router.push(const ProfileRoute()),
                        child: CircleAvatar(
                          backgroundColor: Colors.grey.shade200,
                          child: const Icon(Icons.person, color: Colors.black),
                        ),
                      ),
                    ),
                  )
                : null,
            body: SafeArea(
              child: LayoutBuilder(builder: (final context, final constraints) {
                return Row(
                  children: [
                    if (constraints.maxWidth >= widget.webViewWidth) ...[
                      const Sidebar(),
                      const CustomVerticalDivider(),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (context.screenWidth >= widget.webViewWidth) ...[
                            CommonWebAppbar(
                              backgroundColor: Colors.white,
                              showBackButton: widget.showBackButton,
                              actions: [
                                TextButton.icon(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Color.fromRGBO(96, 96, 96, 1),
                                  ),
                                  style: ButtonStyle(
                                    shape: WidgetStateProperty.all<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (widget.onTapBack != null) {
                                      widget.onTapBack!();
                                    } else {
                                      await AutoRouter.of(context).maybePop();
                                    }
                                  },
                                  label: const Text(
                                    AppStrrings.back,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color.fromRGBO(96, 96, 96, 1),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (widget.title != null && widget.title != "")
                              const SizedBox(height: 16),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      if (widget.title != null &&
                                          context.screenWidth > 1080 &&
                                          AutoRouter.of(context).current.name ==
                                              'DashboardRoute')
                                        Text(
                                          widget.title ?? '',
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w900,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      if (widget.title != null &&
                                          context.screenWidth > 1080 &&
                                          AutoRouter.of(context).current.name !=
                                              'DashboardRoute')
                                        (widget.title != null &&
                                                widget.title != "")
                                            ? Expanded(
                                                child: Text(
                                                  widget.title ?? '',
                                                  style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w900,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              )
                                            : const SizedBox(
                                                height: 16,
                                              ),
                                      (widget.title != null &&
                                              widget.title != "" &&
                                              context.screenWidth <= 1080)
                                          ? Expanded(
                                              child: Text(
                                                widget.title ?? '',
                                                style: const TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w900,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                          : const SizedBox(
                                              height: 16,
                                            ),
                                      const SizedBox(
                                        width: 40,
                                      ),
                                      if (widget.secondaryButtonWidget != null)
                                        widget.secondaryButtonWidget!,
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      if (widget.showCreateButton)
                                        BuildIconButton(
                                          text: widget.buttonTitle!,
                                          icon: widget.buttonIcon!,
                                          bgColor: Colors.white,
                                          textColor: Colors.black,
                                          onPressed: widget.buttonOnPressed!,
                                        ),
                                      if (constraints.maxWidth > 700)
                                        ...?widget.actions,
                                    ],
                                  ),
                                  if (constraints.maxWidth < 700) ...[
                                    Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: Row(
                                        children: [...?widget.actions],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (widget.title != null && widget.title != "")
                              const SizedBox(height: 16),
                          ],
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: widget.child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },),
            ),
            floatingActionButton: widget.showCreateButton &&
                    context.screenWidth < widget.webViewWidth
                ? FloatingActionButton.extended(
                    onPressed: () => widget.buttonOnPressed,
                    icon: Icon(widget.buttonIcon),
                    label: Text(widget.buttonTitle!),
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.black,
                  )
                : null,
          ),
        );
      },
    );
  }
}
