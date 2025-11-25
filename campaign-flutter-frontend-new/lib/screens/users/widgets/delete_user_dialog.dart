import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import '../../widgets/common_widgets.dart';

class DeleteUserDialog extends StatefulWidget {
  const DeleteUserDialog({
    super.key,
    required this.id,
    this.message,
    required this.onDelete,
  });

  final String? id;
  final String? message;
  final Function(DeleteUserRequest) onDelete;

  @override
  State<DeleteUserDialog> createState() => _DeleteUserDialogState();
}

class _DeleteUserDialogState extends State<DeleteUserDialog> {
  @override
  Widget build(final BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SizedBox(
          width: 250,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                size: 60,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                widget.message ?? '',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  BuildButton(
                    text: AppStrrings.cancel,
                    width: 100,
                    bgColor: Colors.white,
                    textColor: Colors.black,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  const Spacer(),
                  BuildButton(
                    text: AppStrrings.delete,
                    width: 100,
                    onPressed: () {
                      Navigator.pop(context);
                      final deleteUserRequest =
                          DeleteUserRequest(id: widget.id);
                      widget.onDelete(deleteUserRequest);
                      showLoaderDialog(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
