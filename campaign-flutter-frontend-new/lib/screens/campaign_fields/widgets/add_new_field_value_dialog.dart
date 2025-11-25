import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:flutter/services.dart';

Future<Map<String, String>?> showAddValueOrUpdateDialog(
  final BuildContext context, {
  final bool isContainBackendValue = true,
  required final String fieldName,
  final String? title,
  final String? initDisplayValue,
  final String? initValue,
  final String? initBackendValue,
}) {
  final displayValueController =
      TextEditingController(text: initDisplayValue ?? '');
  final valueController = TextEditingController(text: initValue ?? '');
  final backendValueController =
      TextEditingController(text: initBackendValue ?? '');
  final formKey = GlobalKey<FormState>();

  return showDialog(
    barrierDismissible: false,
    context: context,
    builder: (final context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: context.screenWidth * 0.35,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? AppStrrings.addNewValue,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xff30323A),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryTextField(
                  hintText: AppStrrings.enterDisplayName,
                  controller: displayValueController,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                  validator: (final value) =>
                      (fieldName == "Region" || fieldName == "Country")
                          ? FormValidator.validateAlphabeticName(
                              value,
                              AppStrrings.displayName,
                            )
                          : FormValidator.displayNameValueValidator(
                              value,
                              AppStrrings.displayValue,
                            ),
                ),
                const SizedBox(height: 20),
                PrimaryTextField(
                  hintText: AppStrrings.enterDisplayValue,
                  controller: valueController,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(100),
                  ],
                  validator: (final value) =>
                      (fieldName == "Region" || fieldName == "Country")
                          ? FormValidator.validateAlphabeticName(
                              value,
                              "Display Value",
                            )
                          : FormValidator.displayNameValueValidator(
                              value,
                              "Display Value",
                            ),
                ),
                if (isContainBackendValue) const SizedBox(height: 16),
                if (isContainBackendValue)
                  PrimaryTextField(
                    hintText: AppStrrings.enterAbbreviationValue,
                    controller: backendValueController,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: FormValidator.abbreviationValidator,
                  ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                          side: const BorderSide(
                            color: Colors.grey, // border color
                            width: 1, // border width
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        AppStrrings.back,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xff212121),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          Navigator.pop(context, {
                            'value': valueController.text,
                            'backendValue': backendValueController.text,
                            'displayValue': displayValueController.text,
                          });
                        }
                      },
                      child: const Text(
                        AppStrrings.save,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
