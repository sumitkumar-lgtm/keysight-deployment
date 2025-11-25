import 'package:campaign_flutter_frontend/core/extensions/extensions.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_update_request.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/date_time_text_field.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void showApproveDialog(
  final BuildContext context,
  final String? campaignId,
  final String? status,
  final String? tacticSubType,
  final CampaignFields? campaignFields,
  final bool? isCampaindExpire,
) async {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (final context) {
      String? selectedEmailSpecialist;
      String? selectedWebinarSpecialist;
      String? selectedCampaignEndDate;
      return StatefulBuilder(
        builder: (final context, final setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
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
                    const Text(
                      AppStrrings.pleaseEnterTheDetails,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff30323A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (tacticSubType == "Eloqua Email")
                      PrimaryDropdown(
                        value: selectedEmailSpecialist,
                        label: AppStrrings.emailSpecialist,
                        items: campaignFields?.emailSpecialist?.values ?? [],
                        onChanged: (final value) {
                          setState(() {
                            selectedEmailSpecialist = value;
                          });
                        },
                        validator: (final value) =>
                            FormValidator.validateRequired(
                          value,
                          AppStrrings.emailSpecialist,
                        ),
                      ),
                    if (tacticSubType!.contains("Virtual Event"))
                      PrimaryDropdown(
                        value: selectedWebinarSpecialist,
                        label: AppStrrings.webinarSpecialist,
                        items: campaignFields?.webinarSpecialist?.values ?? [],
                        onChanged: (final value) {
                          setState(() {
                            selectedWebinarSpecialist = value;
                          });
                        },
                        validator: (final value) =>
                            FormValidator.validateRequired(
                          value,
                          AppStrrings.webinarSpecialist,
                        ),
                      ),
                    const SizedBox(height: 24),
                    if (isCampaindExpire ?? false)
                      DateTimeTextField(
                        label: AppStrrings.campaignEndDate,
                        type: DateTimeType.date,
                        firstDate: DateTime.now(),
                        validator: (final v) {
                          if (v == null || v.isEmpty) {
                            return AppStrrings.pleaseChooseAnCampaignEndDate;
                          }

                          return null;
                        },
                        onChnage: (final value) {
                          selectedCampaignEndDate = value;
                        },
                      ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            context.read<FetchCampaignBloc>().add(
                                  UpdateCampaignEvent(
                                    updateRequest: CampaignUpdateRequest(
                                      status: status,
                                      emailSpecialist: selectedEmailSpecialist,
                                      campaignId: campaignId,
                                      webinarSpecialist:
                                          selectedWebinarSpecialist,
                                      campaignEndDate: selectedCampaignEndDate,
                                    ),
                                  ),
                                );
                            context.pop();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xff212121),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            AppStrrings.save,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

void showRejectionReasonDialog(
  final BuildContext context,
  final String? campaignId,
  final String status,
) async {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (final context) {
      final TextEditingController reasonController = TextEditingController();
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
                const Text(
                  AppStrrings.pleaseGiveReasonForRejection,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff30323A),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                PrimaryTextField(
                  hintText: AppStrrings.enterReason,
                  onTap: () {},
                  maxLines: 3,
                  controller: reasonController,
                  validator: (final value) =>
                      FormValidator.validateRequired(value, AppStrrings.reason),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () {
                      if (formKey.currentState!.validate()) {
                        context.read<FetchCampaignBloc>().add(
                              UpdateCampaignEvent(
                                updateRequest: CampaignUpdateRequest(
                                  status: status,
                                  reason: reasonController.text,
                                  campaignId: campaignId,
                                ),
                              ),
                            );
                        context.pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff212121),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        AppStrrings.submit,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
