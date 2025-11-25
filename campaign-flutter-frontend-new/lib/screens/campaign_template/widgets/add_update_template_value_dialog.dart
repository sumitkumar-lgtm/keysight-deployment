import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campagin_template_request.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_event.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<Map<String, String>?> showAddOrUpdateCampaignTemplateDialog(
  final BuildContext context, {
  final String? capmpaignId,
  final String? campaigndescription,
  String? region,
  final String? campaignName,
  final String? touches,
  final bool? isEditMode = false,
  final bool? isEnable = true,
  final String? campaignTemplateId,
  final List<String>? regionList,
}) {
  final campaignNameController =
      TextEditingController(text: campaignName ?? '');
  final campaignIdController = TextEditingController(text: capmpaignId ?? '');
  final campaignDescription =
      TextEditingController(text: campaigndescription ?? '');
  final formKey = GlobalKey<FormState>();

  bool? isEnabled = isEnable;

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (final context) {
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
                      Text(
                        (isEditMode ?? false)
                            ? AppStrrings.updateTemplate
                            : AppStrrings.addNewTemplate,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xff30323A),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryTextField(
                        isTooltipRequired: false,
                        hintText: "${AppStrrings.enterCampaignId} *",
                        controller: campaignIdController,
                        inputFormatters: [
                          TrailingSpaceFormatter(RegExp(r'^[0-9]{1,10}$')),
                        ],
                        validator: (final value) => FormValidator.validateTemplateId(
                          value,
                          AppStrrings.campaignId,
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryTextField(
                        isTooltipRequired: false,
                        hintText: "${AppStrrings.enterCampaignTemplateName} *",
                        inputFormatters: [
                          TrailingSpaceFormatter(
                            RegExp(r'^(?!\s)[a-zA-Z0-9() ]{1,50}$'),
                          ),
                        ],
                        controller: campaignNameController,
                        validator: (final value) =>
                            FormValidator.validateTemplateName(
                          value,
                          AppStrrings.campaignTemplateName,
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryTextField(
                        isTooltipRequired: false,
                        maxLines: 2,
                        hintText:
                            "${AppStrrings.enterCampaignTemplateDescription} *",
                        inputFormatters: [
                          TrailingSpaceFormatter(RegExp(r'^(?!\s).{1,150}$')),
                        ],
                        controller: campaignDescription,
                        validator: (final value) =>
                            FormValidator.validateTemplateDescription(
                          value,
                          AppStrrings.enterCampaignTemplateDescription,
                        ),
                      ),
                      if (isEditMode == true) ...[
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Text(
                              "${AppStrrings.enableDisable} ",
                              style: TextStyle(
                                fontSize: 16,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Checkbox(
                                value: isEnabled,
                                onChanged: (final value) {
                                  if (value == null) return;
                                  setState(
                                    () {
                                      isEnabled = value;
                                    },
                                  );
                                },
                                activeColor: Colors.black,
                                side: const BorderSide(
                                  color: Colors.black,
                                  width: 0.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      PrimaryDropdown(
                        isSearchable: false,
                        label: "${AppStrrings.region} *",
                        items: regionList ?? [],
                        value: region,
                        onChanged: (final value) {
                          if (value == null || value.isEmpty) return;

                          region = value;
                        },
                        validator: (final value) => FormValidator.validateRequired(
                          value,
                          AppStrrings.region,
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
                                if (isEditMode ?? false) {
                                  context.read<CampaignTemplateBloc>().add(
                                        UpdateCampaignTemplate(
                                          UpdateCampaginTemplateRequest(
                                            campaignId: campaignIdController
                                                .text
                                                .trim(),
                                            campaignTemplate:
                                                campaignNameController.text
                                                    .trim(),
                                            description:
                                                campaignDescription.text.trim(),
                                            region: region,
                                            isEnabled: isEnabled ?? true,
                                            campaignTemplateId:
                                                campaignTemplateId,
                                          ),
                                        ),
                                      );
                                } else {
                                  context.read<CampaignTemplateBloc>().add(
                                        AddCampaignTemplate(
                                          AddCampaignTemplateRequest(
                                            campaignId: campaignIdController
                                                .text
                                                .trim(),
                                            campaignTemplate:
                                                campaignNameController.text
                                                    .trim(),
                                            description:
                                                campaignDescription.text.trim(),
                                            region: region,
                                            isEnabled: isEnabled ?? true,
                                          ),
                                        ),
                                      );
                                }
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
