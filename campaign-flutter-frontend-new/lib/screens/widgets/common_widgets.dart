import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class BuildButton extends StatelessWidget {
  const BuildButton({
    super.key,
    required this.text,
    this.bgColor = Colors.black,
    this.textColor = Colors.white,
    required this.onPressed,
    this.height = 50,
    this.width,
  });

  final String text;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onPressed;
  final double height;
  final double? width;

  @override
  Widget build(final BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

class BuildIconButton extends StatelessWidget {
  const BuildIconButton({
    super.key,
    required this.text,
    required this.icon,
    required this.bgColor,
    required this.textColor,
    required this.onPressed,
    this.height = 50,
  });

  final String text;
  final IconData icon;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onPressed;
  final double height;

  @override
  Widget build(final BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton.icon(
        style: IconButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
        iconAlignment: IconAlignment.end,
        label: Text(
          text,
          style: const TextStyle(fontSize: 16),
        ),
        icon: Icon(
          icon,
          color: textColor,
        ),
      ),
    );
  }
}

class CustomVerticalDivider extends StatelessWidget {
  const CustomVerticalDivider({super.key});

  @override
  Widget build(final BuildContext context) {
    return Container(
      width: 1, // Width of the border
      color: const Color.fromRGBO(229, 229, 229, 1), // Border color
      height: double.infinity, // Full height of the screen
    );
  }
}

Widget buildResponsiveWidgets(
  final bool isMobile,
  final Widget widget1,
  final Widget widget2, {
  final Widget? widget3,
  final CrossAxisAlignment? crossAxisAlignment,
}) {
  if (isMobile) {
    return Column(
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        widget1,
        const SizedBox(height: 12),
        widget2,
        if (widget3 != null) const SizedBox(height: 12),
        if (widget3 != null) widget3,
      ],
    );
  } else {
    return Row(
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
      children: [
        Expanded(child: widget1),
        const SizedBox(width: 10),
        Expanded(child: widget2),
        if (widget3 != null) const SizedBox(width: 10),
        if (widget3 != null) Expanded(child: widget3),
      ],
    );
  }
}

Widget buildResponsiveWidgets2(
  final bool isMobile, {
  required final List<Widget> widgets,
  final CrossAxisAlignment? crossAxisAlignment,
  final EdgeInsetsGeometry? margin,
}) {
  if (isMobile) {
    return Container(
      margin: margin,
      child: Column(
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < widgets.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            widgets[i],
          ],
        ],
      ),
    );
  } else {
    return Container(
      margin: margin,
      child: Row(
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < widgets.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: widgets[i]),
          ],
        ],
      ),
    );
  }
}

void ssoDisabledDialog(
  final BuildContext context, {
  final String? message,
}) async {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (final context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          AppStrrings.contactAdministrator,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.2,
          child: Text.rich(
            TextSpan(
              text:
                  "${message ?? AppStrrings.itLooksLikeYourSsoIsDisabled} ${AppStrrings.kindlyContactWithAdministrator}\n",
              children: const [
                TextSpan(
                  text: AppStrrings.emailPdlMaStarTeamKeysightCom,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    height: 2,
                  ),
                ),
              ],
            ),
            // textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      );
    },
  );
}
