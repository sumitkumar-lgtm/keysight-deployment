import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.description,
    this.onYes,
    this.onNo,
    this.yesText,
    this.noText,
    this.isShowYesButton = true,
    this.isShowNoButton = true,
  });

  final String title;
  final String description;
  final VoidCallback? onYes;
  final VoidCallback? onNo;
  final String? yesText;
  final String? noText;
  final bool isShowYesButton;
  final bool isShowNoButton;

  @override
  Widget build(final BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(description),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      actions: [
        // No Button
        if (isShowNoButton)
          TextButton(
            onPressed: onNo ?? () {},
            style: TextButton.styleFrom(
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(noText ?? AppStrrings.no),
          ),
        // Yes Button
        if (isShowYesButton)
          ElevatedButton(
            onPressed: onYes ?? () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: Text(yesText ?? AppStrrings.yes),
          ),
      ],
    );
  }
}
