import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign_fields/blocs/admin_campaign_fields_bloc/admin_campaign_fields_bloc.dart';
import 'package:flutter/material.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<Map<String, String>?> editCampaignFieldDescription(
  final BuildContext context, {
  final String? fieldName,
  final String? campaigndescription,
}) {
  final formKey = GlobalKey<FormState>();
  final TextEditingController campaignDescription = TextEditingController();

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (final context) {
      campaignDescription.text = campaigndescription ?? "";
      return StatefulBuilder(
        builder: (final context, final setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: SingleChildScrollView(
              child: Container(
                width: context.screenWidth * 0.35,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrrings.editDescription,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xff30323A),
                        ),
                      ),
                      const SizedBox(height: 5),
                      PrimaryTextField(
                        label: const Text(""),
                        isTooltipRequired: false,
                        maxLines: 3,
                        hintText: AppStrrings.usedInNamingFolderAssetsMetadata,
                        inputFormatters: [
                          TrailingSpaceFormatter(RegExp(r'^(?!\s).{0,150}$')),
                        ],
                        controller: campaignDescription,
                        validator: (final value) =>
                            FormValidator.validateFieldDescription(
                          value,
                          AppStrrings.campaignFieldDescription,
                        ),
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
                                context.read<AdminCampaignFieldsBloc>().add(
                                      CampaignFieldsDescriptionEvent(
                                        request: UpdateFieldDescriptionRequest(
                                          fieldName: fieldName ?? "",
                                          description:
                                              campaignDescription.text.trim(),
                                        ),
                                      ),
                                    );

                                Navigator.pop(context);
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
            ),
          );
        },
      );
    },
  );
}

class TrailingSpaceFormatter extends TextInputFormatter {
  TrailingSpaceFormatter(this.regex);
  final RegExp regex;
  @override
  TextEditingValue formatEditUpdate(
    final TextEditingValue oldValue,
    final TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (regex.hasMatch(text)) {
      return newValue; // valid input
    }
    if (oldValue.text.length == 1) {
      return newValue.copyWith(text: ''); // allow deletion to empty
    }
    return oldValue; // revert to last valid value
  }
}
