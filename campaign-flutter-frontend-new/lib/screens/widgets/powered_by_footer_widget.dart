import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class PoweredByFooterWidget extends StatelessWidget {
  const PoweredByFooterWidget({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Divider(
            indent: 20,
            endIndent: 20,
            color: Color.fromRGBO(229, 229, 229, 1),
          ),
          Tooltip(
            message: AppStrrings.clickToView,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding:
                    const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
                child: RichText(
                  text: const TextSpan(
                    text: "Powered by ",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color.fromRGBO(118, 118, 118, 1),
                      fontWeight: FontWeight.w400,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: "Wits Innovation Lab",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color.fromRGBO(29, 46, 136, 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
