// ignore_for_file: prefer_if_null_operators

import 'dart:convert';
import 'dart:math' as math;
import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/flutter_log.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_field_campaign_bloc/additional_field_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/additional_details_form_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/delete_dialog_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/dropdown_header_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/core.dart';
import '../../../widgets/common_widgets.dart';
import '../../../widgets/no_result_widget.dart';
import '../../bloc/campaign_bloc/campaign_bloc.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';
import '../widget/confirmation_dialog_widget.dart';

@RoutePage()
class AdditionalDetailsScreen extends StatefulWidget {
  const AdditionalDetailsScreen({
    super.key,
    @PathParam('draftId') required this.draftId,
  });
  final String draftId;

  @override
  State<AdditionalDetailsScreen> createState() =>
      _AdditionalDetailsScreenState();
}

class _AdditionalDetailsScreenState extends State<AdditionalDetailsScreen> {
  // tactickKey, forms
  ValueNotifier<Map<String, List<AdditionalCampaignFormDetailsModel>>>
      filledCampaignForms = ValueNotifier({});
  Map<String, AdditionalCampaignFormDetailsModel>? copyfilledCampaignFormsData;

  ValueNotifier<Set<String>> isExpandedIdsValueNotifier = ValueNotifier({});
  bool isSaveAllPress = false;
  bool isErrorInForm = false;

  String? parentProgramName;
  String? draftId;

  @override
  void initState() {
    context.read<CampaignBloc>().add(LoadCampaignFields());
    Future.delayed(const Duration(milliseconds: 700), () {
      // ignore: use_build_context_synchronously
      context
          .read<CampaignBloc>()
          .add(FetchReviewCampaign(draftId: widget.draftId));
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void formExpandedAndSrink({final String? id}) {
    var expandedIds = isExpandedIdsValueNotifier.value;

    if (id != null) {
      if (expandedIds.contains(id)) {
        // Collapse
        expandedIds.remove(id);
      } else {
        // Expand
        expandedIds.add(id);
      }
    } else {
      expandedIds = {};
    }

    // Trigger UI update
    isExpandedIdsValueNotifier.value = Set.from(expandedIds);
  }

  Map<String, List<AdditionalCampaignFormDetailsModel>>
      filledCampaignFormsNewMap() {
    return Map<String, List<AdditionalCampaignFormDetailsModel>>.from(
      filledCampaignForms.value.map(
        (final key, final value) =>
            MapEntry(key, List<AdditionalCampaignFormDetailsModel>.from(value)),
      ),
    );
  }

  AdditionalCampaignFormDetailsModel getFilledFormData(
    final Map<String, List<AdditionalCampaignFormDetailsModel>>
        filledCampaignFormsData,
    final String tactickKey,
    final String campaignId,
  ) {
    final list = filledCampaignFormsData[tactickKey];

    if (list == null) {
      return AdditionalCampaignFormDetailsModel(websiteLink: "https://");
    }

    return list.firstWhere(
      (final form) => form.campaignId == campaignId,
      orElse: () => AdditionalCampaignFormDetailsModel(websiteLink: "https://"),
    );
  }

  void formAddIfNotContains(final String tactickKey, final String campaignId) {
    try {
      if (filledCampaignForms.value.containsKey(tactickKey) &&
          filledCampaignForms.value[tactickKey]!
              .any((final item) => item.campaignId == campaignId)) {
      } else {
        filledCampaignForms.value.putIfAbsent(tactickKey, () => []);

        filledCampaignForms.value[tactickKey]!.add(
          AdditionalCampaignFormDetailsModel(
            campaignId: campaignId,
            websiteLink: "https://",
          ),
        );
      }
    } on Exception catch (e) {
      FlutterDev.errorLog("formAddIfNotContains Error $e");
    }
  }

  void copyForm(
    final String tactickKey,
    final String campaignId, {
    final CampaignFields? campaignFields,
  }) {
    final formList = filledCampaignForms.value[tactickKey];

    if (formList == null) return;

    final form = formList.firstWhere(
      (final e) => e.campaignId == campaignId,
      orElse: AdditionalCampaignFormDetailsModel.new,
    );

    if (form.campaignId == null) {
      showToast(msg: AppStrrings.formNotFoundForTheGivenCampaignId);
      return;
    }

    if (form.isAdditionalFieldAdded == true) {
      final offerTypeAsteriskValue =
          campaignFields?.offerType?.values?[form.offerTypeAsteriskValue];
      copyfilledCampaignFormsData = null;
      copyfilledCampaignFormsData = {
        tactickKey:
            form.copyWith(offerTypeAsteriskValue: offerTypeAsteriskValue),
      };
    } else {
      copyfilledCampaignFormsData = null;
      copyfilledCampaignFormsData = {tactickKey: form};
    }

    showToast(msg: AppStrrings.campaignDataCopied);
  }

  int getFormUpdatedIndex(final String key, final String campaignId) {
    final newMap = filledCampaignFormsNewMap();
    return newMap[key]!.indexWhere((final e) => e.campaignId == campaignId);
  }

  void pasteCoppiedFormData(
    final String tactickKey,
    final String campaignId,
  ) async {
    if (copyfilledCampaignFormsData == null ||
        copyfilledCampaignFormsData!.isEmpty) {
      showToast(
        msg: AppStrrings.pleaseCopyAFormFirst,
        webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
        textColor: Colors.white,
      );
      return;
    }

    if (copyfilledCampaignFormsData!.keys.first != tactickKey) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (final context) => ConfirmationDialog(
          title: AppStrrings.confirmPaste,
          description: AppStrrings.copiedDataDifferentTacticAlert,
          onYes: () => Navigator.of(context).pop(true),
          onNo: () => Navigator.of(context).pop(false),
        ),
      );

      if (confirmed != true) return;
    }

    final newMap = Map<String, List<AdditionalCampaignFormDetailsModel>>.from(
      filledCampaignForms.value.map(
        (final key, final value) => MapEntry(
          key,
          List<AdditionalCampaignFormDetailsModel>.from(value),
        ),
      ),
    );

    final index = newMap[tactickKey]
            ?.indexWhere((final e) => e.campaignId == campaignId) ??
        -1;
    if (index == -1) {
      showToast(msg: AppStrrings.campaignNotFound);
      return;
    }

    // Hide Event Start Date - End Date, Location
    final bool hideDataValidation = componentHideValidation(
      campaignTactic: tactickKey,
      emailGroup: newMap[tactickKey]![index].emailGroup,
    );

    final copiedForm = copyfilledCampaignFormsData!.values.first.clone(
      forCopyEventStartDate: hideDataValidation == true,
      forCopyEventEndDate: hideDataValidation == true,
      forCopyEventLocation: hideDataValidation == true,
      forCopyAdditionalCampaignDescriptor: false,
      forCopyAdditionalCampaignDescriptorLimit: true,
    );

    newMap[tactickKey]![index].updateWithNonNulls(copiedForm);

    final String? campaignPreview =
        newMap[tactickKey]?[index].campaignPreview.toString() == "null"
            ? (newMap[tactickKey]?[index].campaignNameWithAsterisk ??
                newMap[tactickKey]?[index].campaignName)
            : newMap[tactickKey]?[index].campaignPreview;

    // Update campaignName if offerTypeValue is present

    if (copiedForm.offerType != null) {
      final updatedCampaignName = stringReplaceAt(
        original: "$campaignPreview",
        match: "*",
        matchNumber: 2,
        replacement: copiedForm.offerTypeAsteriskValue ?? "*",
      );

      if (updatedCampaignName.length > 80) {
        showToast(
          msg: AppStrrings.campaignNameExceeds80Characters,
          webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
          textColor: Colors.white,
        );
        newMap[tactickKey]![index].campaignName = campaignPreview;
        newMap[tactickKey]![index].offerType = null;
        newMap[tactickKey]![index].offerTypeAsteriskValue = null;
      } else {
        newMap[tactickKey]![index].campaignName = updatedCampaignName;
      }
    }

    // Reset additionalCampaignDescriptorLimitValue

    final campaignNameLength =
        newMap[tactickKey]![index].campaignName?.length ?? 0;
    final additionalDescriptorMaxAdditionalLength =
        math.max(0, 80 - campaignNameLength);

    if (additionalDescriptorMaxAdditionalLength > 0) {
      newMap[tactickKey]![index].additionalCampaignDescriptorLimitValue =
          additionalDescriptorMaxAdditionalLength;
    } else {
      newMap[tactickKey]![index].additionalCampaignDescriptorLimitValue = -1;
    }

    var trimLength =
        newMap[tactickKey]![index].additionalCampaignDescriptor?.length ?? 0;
    if (newMap[tactickKey]![index].additionalCampaignDescriptor != null) {
      if ((newMap[tactickKey]![index].additionalCampaignDescriptor?.length ??
              0) >
          (newMap[tactickKey]![index].additionalCampaignDescriptorLimitValue ??
              0)) {
        trimLength =
            newMap[tactickKey]![index].additionalCampaignDescriptorLimitValue ??
                0;
        newMap[tactickKey]![index].additionalCampaignDescriptor =
            (newMap[tactickKey]![index]
                    .additionalCampaignDescriptor
                    ?.replaceAll(' ', '-'))
                ?.substring(0, trimLength);
        newMap[tactickKey]![index].additionalCampaignDescriptorAsteriskValue =
            (newMap[tactickKey]![index]
                    .additionalCampaignDescriptor
                    ?.replaceAll(' ', '-'))
                ?.substring(0, trimLength);
      }
      newMap[tactickKey]![index].additionalCampaignDescriptorAsteriskValue =
          newMap[tactickKey]![index].additionalCampaignDescriptor;
      final updatedCampaignName = stringReplaceAt(
        original: newMap[tactickKey]![index].campaignName ?? "$campaignPreview",
        match: "*",
        matchNumber: 1,
        replacement: (newMap[tactickKey]![index]
                    .additionalCampaignDescriptor
                    ?.replaceAll(' ', '-')
                    .toUpperCase())
                ?.substring(0, trimLength) ??
            "*",
      );
      newMap[tactickKey]![index].campaignName = updatedCampaignName;
    }

    copiedForm.campaignName = "${newMap[tactickKey]![index].campaignName}";

    // Update the filledCampaignForms with the new map

    // filledCampaignForms.value = newMap;
    WidgetsBinding.instance.addPostFrameCallback((final _) {
      filledCampaignForms.value = newMap;
    });

    showToast(msg: AppStrrings.campaignDataPasted);
  }

  void addCampaignExtraDetails({
    required final String tactickKey,
    required final Campaign campaign,
  }) {
    final newMap = filledCampaignFormsNewMap();

    final list = newMap[tactickKey];
    if (list == null) return;

    final targetForm = list.firstWhere(
      (final form) => form.campaignId == campaign.id,
      orElse: AdditionalCampaignFormDetailsModel.new, // fallback
    );

    if (targetForm.additionalCampaignDescriptorLimitValue != null) {
      return;
    }

    if (targetForm.campaignId == null || targetForm.campaignId == campaign.id) {
      targetForm.campaignId ??= campaign.id;
      targetForm.emailGroup ??= campaign.emailGroup;
      targetForm.campaignName ??= campaign.campaignName;
      targetForm.campaignNameWithAsterisk ??= campaign.campaignName;
      targetForm.campaignPreview ??= campaign.campaignPreview;

      final additionalDescriptorMaxAdditionalLength =
          math.max(0, 80 - campaign.campaignName!.length);

      if (additionalDescriptorMaxAdditionalLength > 0) {
        if (targetForm.additionalCampaignDescriptor != null) {
          targetForm.additionalCampaignDescriptorLimitValue =
              (additionalDescriptorMaxAdditionalLength +
                  (targetForm.additionalCampaignDescriptor?.length ?? 0));
        } else {
          targetForm.additionalCampaignDescriptorLimitValue =
              additionalDescriptorMaxAdditionalLength;
        }
      } else {
        targetForm.additionalCampaignDescriptorLimitValue = 0;
      }
    }

    filledCampaignForms.value = newMap;
  }

// >>

  void removeForms({final Map<String, String>? keyAndId}) {
    final newMap = Map<String, List<AdditionalCampaignFormDetailsModel>>.from(
      filledCampaignForms.value.map(
        (final key, final value) =>
            MapEntry(key, List<AdditionalCampaignFormDetailsModel>.from(value)),
      ),
    );

    if (keyAndId != null) {
      final String targetKey = keyAndId.keys.first;
      final String targetId = keyAndId.values.first;
      if (newMap.containsKey(targetKey)) {
        newMap[targetKey]!
            .removeWhere((final form) => form.campaignId == targetId);
        formExpandedAndSrink(id: targetId);
      }
    } else {
      for (final formList in newMap.entries) {
        for (var formIndex = 0;
            formIndex < formList.value.length;
            formIndex++) {
          if (formList.value[formIndex].campaignId != null &&
              formList.value[formIndex].campaignId != "") {
            formList.value.removeAt(formIndex);
          }
        }
      }

      formExpandedAndSrink();
      copyfilledCampaignFormsData == null;
    }

    filledCampaignForms.value = newMap;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      showBackButton: true,
      onTapBack: () {
        WidgetsBinding.instance.addPostFrameCallback((final _) async {
          await AutoRouter.of(context)
              .popAndPush(CreateCampaignRoute(draftId: widget.draftId));
        });
      },
      child: SizedBox(
        child: BlocConsumer<CampaignBloc, CampaignState>(
          listener: (final context, final state) async {
            if (state is CampaignEdited) {
              context
                  .read<CampaignBloc>()
                  .add(FetchReviewCampaign(draftId: widget.draftId));
            }
            if (state is ReviewDraftLoaded) {
              if (state.submitedFormsCount != null &&
                  state.submitedFormsCount! < 1) {
                final encodedDraftId =
                    base64UrlEncode(utf8.encode(jsonEncode(draftId)));
                await AutoRouter.of(context).popAndPush(
                  AdditionalFormReviewRoute(draftId: encodedDraftId),
                );
              }

              if (state.formsCount != null && state.formsCount! < 1) {
                // ignore: use_build_context_synchronously
                await AutoRouter.of(context).popAndPush(const DashboardRoute());
              }

              // <<  update submitted data on filled forms

              if ((state.result.draftTactics ?? {}).isNotEmpty) {
                final newMap = filledCampaignFormsNewMap();

                (state.result.draftTactics ?? {})
                    .forEach((final parentProgram, final tacticsMap) {
                  tacticsMap.forEach((final tactic, final forms) {
                    for (int i = 0; i < forms.length; i++) {
                      final additionalFormModel =
                          forms[i].toAdditionalCampaignFormDetailsModel();
                      // if (forms[i].isAdditionalFieldAdded == true) {
                      if (newMap.containsKey(tactic)) {
                        final int formIndex = newMap[tactic]!.indexWhere(
                          (final campaign) =>
                              campaign.campaignId == forms[i].id,
                        );
                        if (formIndex == -1) {
                          newMap[tactic]!.add(additionalFormModel);
                        } else {
                          if (forms[i].isAdditionalFieldAdded == true) {
                            newMap[tactic]![formIndex].isAdditionalFieldAdded =
                                true;
                          }
                          final AdditionalCampaignFormDetailsModel campaign =
                              newMap[tactic]![formIndex];
                          final String? campaignPreview =
                              additionalFormModel.campaignPreview ??
                                  additionalFormModel.campaignName;
                          newMap[tactic]![formIndex].campaignPreview =
                              campaignPreview;
                          final String? additionalDescr =
                              campaign.additionalCampaignDescriptor;
                          final asteriskUpdatedData = stringReplaceAt(
                            original: "$campaignPreview",
                            match: "*",
                            matchNumber: 1,
                            replacement: (additionalDescr ?? '').isEmpty
                                ? "*"
                                : additionalDescr!,
                          );
                          String? allAsteriskUpdated;
                          allAsteriskUpdated = stringReplaceAt(
                            original: asteriskUpdatedData,
                            match: "*",
                            matchNumber: RegExp(r'\*[_]')
                                        .allMatches(asteriskUpdatedData)
                                        .length >
                                    1
                                ? 2
                                : 1,
                            replacement: campaign.offerTypeAsteriskValue != null
                                ? campaign.offerTypeAsteriskValue!
                                : "*",
                          );
                          if (asteriskUpdatedData.length > 80) {
                            showToast(
                              msg: AppStrrings.limitNameUpdateDescriptor,
                              webBgColor:
                                  "linear-gradient(to right, #FF0000, #FF0000)",
                              textColor: Colors.white,
                            );
                          } else {
                            newMap[tactic]![formIndex].campaignName =
                                allAsteriskUpdated.toUpperCase().replaceAll(
                                      RegExp(
                                        r'\s+',
                                      ),
                                      "-",
                                    );
                            newMap[tactic]![formIndex]
                                    .additionalCampaignDescriptorAsteriskValue =
                                (additionalDescr ?? '').isEmpty
                                    ? "*"
                                    : additionalDescr!.toUpperCase();
                          }
                        }
                      } else {
                        if (forms[i].isAdditionalFieldAdded == true) {
                          newMap[tactic] = [additionalFormModel];
                        }
                      }
                      // }
                    }
                  });
                });

                WidgetsBinding.instance.addPostFrameCallback((final _) {
                  filledCampaignForms.value = newMap;
                });
              }
            }
          },
          builder: (final context, final state) {
            if (state is ErrorCampaignState) {
              return const Center(
                child: Text(
                  AppStrrings.unableToLoadTryAgain,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              );
            }

            if (state is CampaignLoading) {
              return const Center(
                child: AdaptivePlatformLoader(),
              );
            }

            if (state is ReviewDraftLoaded) {
              final parentProgramsKeys =
                  (state.result.draftTactics ?? {}).keys.toList();
              final parentPrograms = (state.result.draftTactics ?? {});

              if (parentPrograms.isEmpty) {
                return const NoResultWidget();
              }

              return SingleChildScrollView(
                child: Column(
                  children: [
                    for (int parentProgramIndex = 0;
                        parentProgramIndex < parentPrograms.length;
                        parentProgramIndex++)
                      Column(
                        children: [
                          // Heading
                          SizedBox(
                            height: 30,
                            child: Row(
                              children: [
                                Text(
                                  parentProgramsKeys[parentProgramIndex],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff282828),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    AppStrrings.programName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BlocConsumer<AdditionalFieldCampaignBloc,
                              AdditionalFieldCampaignState>(
                            listener: (
                              final context,
                              final additionalFieldCampaignState,
                            ) {
                              if (additionalFieldCampaignState
                                  is SaveAdditionalFieldBulkCampaign) {
                                // Validated Data
                                final Map<
                                        String,
                                        List<
                                            AdditionalCampaignFormDetailsModel>>
                                    validatedFormsData = filledCampaignForms
                                        .value
                                        .map((final key, final list) {
                                  final filteredList = list
                                      .where(
                                        (final campaign) =>
                                            campaign.validateIsNotEmpty(
                                                  campaignFields:
                                                      state.campaignFields,
                                                ) ==
                                                true &&
                                            (campaign.isAdditionalFieldAdded ==
                                                    false ||
                                                campaign.isAdditionalFieldAdded ==
                                                    null),
                                      )
                                      .toList();
                                  return MapEntry(key, filteredList);
                                });
                                context.read<CampaignBloc>().add(
                                      SubmittedFormAditionalFormEvent(
                                        additionalFromDataMap:
                                            validatedFormsData,
                                        parentProgranKey: parentProgramsKeys[
                                            parentProgramIndex],
                                      ),
                                    );

                                formExpandedAndSrink();

                                final bool hasAnyInValidForm =
                                    filledCampaignForms.value.values
                                        .expand((final list) => list)
                                        .any(
                                          (final form) =>
                                              form.validateIsNotEmpty(
                                                    campaignFields:
                                                        state.campaignFields,
                                                  ) ==
                                                  false &&
                                              (form.isAdditionalFieldAdded ==
                                                      false ||
                                                  form.isAdditionalFieldAdded ==
                                                      null),
                                        );
                                if (hasAnyInValidForm == true) {
                                  isErrorInForm = true;
                                  setState(() {});
                                  return;
                                } else {
                                  isErrorInForm = false;
                                  setState(() {});
                                }
                              }

                              if (additionalFieldCampaignState
                                  is SaveAdditionalFieldCampaign) {
                                context.read<CampaignBloc>().add(
                                      SubmittedFormAditionalFormEvent(
                                        singleFormKeyAndId:
                                            additionalFieldCampaignState
                                                .tacticAndCampaignId,
                                        parentProgranKey: parentProgramsKeys[
                                            parentProgramIndex],
                                      ),
                                    );

                                formExpandedAndSrink(
                                  id: additionalFieldCampaignState
                                      .tacticAndCampaignId?.values.first,
                                );
                              }

                              if (additionalFieldCampaignState
                                  is SuccessRmoveFormCampaignState) {
                                context.read<CampaignBloc>().add(
                                      RemoveFormAditionalFormEvent(
                                        parentProgranKey: parentProgramsKeys[
                                            parentProgramIndex],
                                        singleFormKeyAndId:
                                            additionalFieldCampaignState
                                                .fromKeyAndIdMap,
                                      ),
                                    );
                                removeForms(
                                  keyAndId: additionalFieldCampaignState
                                      .fromKeyAndIdMap,
                                );

                                Future.delayed(
                                    const Duration(milliseconds: 150), () {
                                  // ignore: use_build_context_synchronously
                                  context.read<CampaignBloc>().add(
                                        FetchReviewCampaign(
                                          draftId: widget.draftId,
                                        ),
                                      );
                                });
                              }
                            },
                            builder: (
                              final context,
                              final additionalFieldCampaignState,
                            ) {
                              final draftTactics = parentPrograms[
                                  parentProgramsKeys[parentProgramIndex]];

                              draftId ??=
                                  draftTactics?.entries.first.value[0].draftId;

                              return Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 20),
                                    // << collapsible header
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: draftTactics?.length ?? 0,
                                      itemBuilder:
                                          (final context, final headerIndex) {
                                        draftId ??= draftTactics
                                            ?.entries.first.value[0].draftId;
                                        // Update submitter form

                                        final entry = draftTactics!.entries
                                            .elementAt(headerIndex);

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          child: DropdownHeader(
                                            isExpanded: true,
                                            borderColor: (entry.value.any(
                                                      (final from) =>
                                                          from.isAdditionalFieldAdded ==
                                                          false,
                                                    ) &&
                                                    isErrorInForm)
                                                ? Colors.red
                                                : null,
                                            title: entry.key,
                                            backgroundColor: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () {},
                                            child: ValueListenableBuilder(
                                              valueListenable:
                                                  filledCampaignForms,
                                              builder: (
                                                final context,
                                                final filledCampaignFormsData,
                                                final _,
                                              ) {
                                                return ValueListenableBuilder(
                                                  valueListenable:
                                                      isExpandedIdsValueNotifier,
                                                  builder: (
                                                    final context,
                                                    final isExpandedIdsValueNotifierData,
                                                    final _,
                                                  ) {
                                                    return Column(
                                                      children: List.generate(
                                                          entry.value.length,
                                                          (final index) {
                                                        final draftTacticForm =
                                                            entry.value[index];

                                                        formAddIfNotContains(
                                                          entry.key,
                                                          draftTacticForm.id,
                                                        );

                                                        // Items
                                                        return DropdownHeader2(
                                                          isExpanded:
                                                              isExpandedIdsValueNotifierData
                                                                  .contains(
                                                            draftTacticForm.id,
                                                          ),
                                                          borderColor: (!(additionalFieldCampaignState
                                                                          is LoadingAdditionalFieldCampaign &&
                                                                      additionalFieldCampaignState
                                                                              .tacticAndCampaignId ==
                                                                          null) &&
                                                                  draftTacticForm
                                                                          .isAdditionalFieldAdded ==
                                                                      false &&
                                                                  isErrorInForm)
                                                              ? Colors.red
                                                              : null,
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                            left: 18,
                                                            top: 18,
                                                          ),
                                                          title:
                                                              "${draftTacticForm.tacticSubType} - ${draftTacticForm.location?.region} - ${"${draftTacticForm.tactic}".contains("Eloqua Email") ? draftTacticForm.emailGroup : draftTacticForm.canvasType} - ${draftTacticForm.campaignName?.split("_").last.replaceAll('T', 'Touch')}",
                                                          onTap: () {
                                                            formAddIfNotContains(
                                                              entry.key,
                                                              draftTacticForm
                                                                  .id,
                                                            );
                                                            addCampaignExtraDetails(
                                                              tactickKey:
                                                                  entry.key,
                                                              campaign:
                                                                  draftTacticForm,
                                                            );

                                                            formExpandedAndSrink(
                                                              id: draftTacticForm
                                                                  .id,
                                                            );
                                                          },
                                                          rightWidget:

                                                              // On Submitted

                                                              Row(
                                                            children: [
                                                              if (draftTacticForm
                                                                      .isAdditionalFieldAdded ==
                                                                  true)
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        12,
                                                                    vertical: 4,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        const Color(
                                                                      0xff54AD47,
                                                                    ),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(6),
                                                                  ),
                                                                  child:
                                                                      const Text(
                                                                    AppStrrings
                                                                        .saved,
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w300,
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              // copy

                                                              InkWell(
                                                                onTap: () {
                                                                  formAddIfNotContains(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  );
                                                                  copyForm(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                    campaignFields:
                                                                        state
                                                                            .campaignFields!,
                                                                  );
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                    5,
                                                                  ),
                                                                  child:
                                                                      const Icon(
                                                                    Icons.copy,
                                                                    size: 22,
                                                                  ),
                                                                ),
                                                              ),

                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              // paste
                                                              InkWell(
                                                                onTap: () {
                                                                  formAddIfNotContains(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  );
                                                                  addCampaignExtraDetails(
                                                                    tactickKey:
                                                                        entry
                                                                            .key,
                                                                    campaign:
                                                                        draftTacticForm,
                                                                  );

                                                                  Future.delayed(
                                                                      const Duration(
                                                                        milliseconds:
                                                                            300,
                                                                      ), () {
                                                                    pasteCoppiedFormData(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    );
                                                                  });
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                    5,
                                                                  ),
                                                                  child:
                                                                      const Icon(
                                                                    Icons.paste,
                                                                    size: 22,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),

                                                              // Delete

                                                              (additionalFieldCampaignState
                                                                          is LoadingRmoveFormCampaignState &&
                                                                      draftTacticForm
                                                                              .id ==
                                                                          additionalFieldCampaignState
                                                                              .formId)
                                                                  ? const Text(
                                                                      AppStrrings
                                                                          .deleting,
                                                                    )
                                                                  : InkWell(
                                                                      onTap:
                                                                          () async {
                                                                        final bool?
                                                                            onDeleteResponse =
                                                                            await showDialog(
                                                                          context:
                                                                              context,
                                                                          barrierDismissible:
                                                                              false,
                                                                          builder: (final _) =>
                                                                              DeleteConfirmationDialog(
                                                                            onCancel: () =>
                                                                                Navigator.of(context).pop(false),
                                                                            onConfirm:
                                                                                () {
                                                                              Navigator.of(context).pop(true);
                                                                            },
                                                                          ),
                                                                        );

                                                                        if (onDeleteResponse ==
                                                                            true) {
                                                                          // ignore: use_build_context_synchronously
                                                                          context
                                                                              .read<AdditionalFieldCampaignBloc>()
                                                                              .add(
                                                                                RemoveCampaignFormEvent(
                                                                                  fromKeyAndIdMap: {
                                                                                    entry.key: draftTacticForm.id,
                                                                                  },
                                                                                ),
                                                                              );
                                                                        }
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        padding:
                                                                            const EdgeInsets.all(
                                                                          5,
                                                                        ),
                                                                        child:
                                                                            const Icon(
                                                                          Icons
                                                                              .delete,
                                                                          size:
                                                                              22,
                                                                        ),
                                                                      ),
                                                                    ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                            ],
                                                          ),
                                                          child:
                                                              AdditionalDetailsForm(
                                                            tactic: entry.key,
                                                            emailGroup:
                                                                draftTacticForm
                                                                    .emailGroup,
                                                            isLoading: (additionalFieldCampaignState
                                                                    is LoadingAdditionalFieldCampaign) &&
                                                                additionalFieldCampaignState
                                                                        .tacticAndCampaignId !=
                                                                    null &&
                                                                index <
                                                                    (filledCampaignForms.value[entry.key] ??
                                                                            [])
                                                                        .length &&
                                                                const MapEquality().equals(
                                                                    additionalFieldCampaignState
                                                                        .tacticAndCampaignId,
                                                                    {
                                                                      entry.key: filledCampaignForms
                                                                          .value[
                                                                              entry.key]![
                                                                              index]
                                                                          .campaignId,
                                                                    }),
                                                            campaignName:
                                                                getFilledFormData(
                                                                      filledCampaignFormsData,
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    ).campaignName ??
                                                                    "",
                                                            filledDetail:
                                                                getFilledFormData(
                                                              filledCampaignFormsData,
                                                              entry.key,
                                                              draftTacticForm
                                                                  .id,
                                                            ),
                                                            filledCampaignForms:
                                                                filledCampaignFormsData,
                                                            campaignFields: state
                                                                .campaignFields,
                                                            onChnageOfferType: (
                                                              final key,
                                                              final value,
                                                            ) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap1 =
                                                                  filledCampaignFormsNewMap();

                                                              // RESET NAME

                                                              final String? campaignPreview = newMap1[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .campaignPreview
                                                                          .toString() ==
                                                                      "null"
                                                                  ? newMap1[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                      .campaignNameWithAsterisk
                                                                  : newMap1[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                      .campaignPreview;

                                                              newMap1[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                      .campaignName =
                                                                  campaignPreview;

                                                              newMap1[entry
                                                                          .key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .offerTypeAsteriskValue = null;

                                                              newMap1[entry
                                                                          .key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .additionalCampaignDescriptorAsteriskValue = null;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap1;

                                                              final newMap2 =
                                                                  filledCampaignFormsNewMap();

                                                              newMap2[entry
                                                                          .key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .offerType = key;

                                                              // First Asterisk Update in campaignName
                                                              final asteriskUpdatedData =
                                                                  stringReplaceAt(
                                                                original:
                                                                    "${newMap2[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)].campaignName}",
                                                                match: newMap2[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)].offerTypeAsteriskValue ==
                                                                            null &&
                                                                        newMap2[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)].additionalCampaignDescriptorAsteriskValue ==
                                                                            null
                                                                    ? "*"
                                                                    : newMap2[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)].offerTypeAsteriskValue ==
                                                                            null
                                                                        ? "*"
                                                                        : newMap2[entry.key]![getFormUpdatedIndex(
                                                                            entry.key,
                                                                            draftTacticForm.id,
                                                                          )]
                                                                            .offerTypeAsteriskValue!,
                                                                matchNumber: 2,
                                                                replacement:
                                                                    value,
                                                              );

                                                              if (asteriskUpdatedData
                                                                      .length >
                                                                  80) {
                                                                showToast(
                                                                  msg: AppStrrings
                                                                      .limitNameUpdateOfferType,
                                                                  webBgColor:
                                                                      "linear-gradient(to right, #FF0000, #FF0000)",
                                                                  textColor:
                                                                      Colors
                                                                          .white,
                                                                );
                                                              } else {
                                                                newMap2[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                        .campaignName =
                                                                    asteriskUpdatedData
                                                                        .toUpperCase();

                                                                newMap2[entry
                                                                            .key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .offerTypeAsteriskValue = value;
                                                              }
                                                              newMap2[entry
                                                                          .key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .offerSubtype = null;
                                                              final campaignNameLength =
                                                                  newMap2[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .campaignName
                                                                          ?.length ??
                                                                      0;
                                                              var additionalDescriptorMaxAdditionalLength =
                                                                  math.max(
                                                                0,
                                                                80 -
                                                                    campaignNameLength,
                                                              );
                                                              var trimLength = newMap2[
                                                                              entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptor
                                                                      ?.length ??
                                                                  0;
                                                              if (newMap2[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptor !=
                                                                  null) {
                                                                if ((newMap2[entry.key]![getFormUpdatedIndex(
                                                                          entry
                                                                              .key,
                                                                          draftTacticForm
                                                                              .id,
                                                                        )]
                                                                            .additionalCampaignDescriptor
                                                                            ?.length ??
                                                                        0) >
                                                                    additionalDescriptorMaxAdditionalLength) {
                                                                  trimLength =
                                                                      additionalDescriptorMaxAdditionalLength;
                                                                  newMap2[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptor = newMap2[
                                                                              entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptor
                                                                      ?.substring(
                                                                        0,
                                                                        trimLength,
                                                                      );

                                                                  newMap2[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptorAsteriskValue = newMap2[
                                                                              entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .additionalCampaignDescriptor
                                                                      ?.substring(
                                                                        0,
                                                                        trimLength,
                                                                      );
                                                                }
                                                                newMap2[entry
                                                                            .key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .additionalCampaignDescriptorAsteriskValue = newMap2[
                                                                            entry.key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .additionalCampaignDescriptor;
                                                                final updatedCampaignName =
                                                                    stringReplaceAt(
                                                                  original: newMap2[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .campaignName ??
                                                                      "$campaignPreview",
                                                                  match: "*",
                                                                  matchNumber:
                                                                      1,
                                                                  replacement: (newMap2[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)]
                                                                              .additionalCampaignDescriptor
                                                                              ?.replaceAll(
                                                                                ' ',
                                                                                '-',
                                                                              )
                                                                              .toUpperCase())
                                                                          ?.substring(
                                                                        0,
                                                                        trimLength,
                                                                      ) ??
                                                                      "*",
                                                                );
                                                                newMap2[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                        .campaignName =
                                                                    updatedCampaignName
                                                                        .toUpperCase();
                                                                additionalDescriptorMaxAdditionalLength =
                                                                    math.max(
                                                                  0,
                                                                  80 -
                                                                      updatedCampaignName
                                                                          .length,
                                                                );
                                                              }
                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap2;
                                                              final newMap3 =
                                                                  filledCampaignFormsNewMap();

                                                              if ((newMap2[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .additionalCampaignDescriptorAsteriskValue ??
                                                                      '')
                                                                  .isNotEmpty) {
                                                                newMap3[entry
                                                                            .key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .additionalCampaignDescriptorLimitValue = (newMap2[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .additionalCampaignDescriptorAsteriskValue!
                                                                        .length) +
                                                                    additionalDescriptorMaxAdditionalLength;
                                                              } else if ((newMap2[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .additionalCampaignDescriptorAsteriskValue ??
                                                                      '')
                                                                  .isEmpty) {
                                                                newMap3[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                        .additionalCampaignDescriptorLimitValue =
                                                                    additionalDescriptorMaxAdditionalLength;
                                                              } else if (additionalDescriptorMaxAdditionalLength >
                                                                  0) {
                                                                newMap3[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                        .additionalCampaignDescriptorLimitValue =
                                                                    additionalDescriptorMaxAdditionalLength;
                                                              } else {
                                                                newMap3[entry
                                                                            .key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .additionalCampaignDescriptorLimitValue = -1;
                                                              }

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap3;
                                                            },
                                                            onChnageOfferSubType:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .offerSubtype = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageRoutingInstructions:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .routingInstructions = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageProductType:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );
                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .productType = value;

                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .productSubtype = null;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageProductSubtype:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .productSubtype = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageProduct:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );
                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .product = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageCampaignSoftware:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );
                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .campaignSoftware = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageCampaignServices:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );
                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .campaignService = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnagePrimarySalesChannel:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .primarySalesChannel = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageFunnelType:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .funnelType = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnagePlannedStartDate:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );
                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .plannedStartDate = value;

                                                              // < Clear Date

                                                              try {
                                                                if (newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .eventStartDate !=
                                                                    null) {
                                                                  final planStartDate =
                                                                      DateTime
                                                                          .tryParse(
                                                                    value,
                                                                  );

                                                                  final eventStartDate =
                                                                      DateTime
                                                                          .tryParse(
                                                                    newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .eventStartDate!,
                                                                  );

                                                                  if (planStartDate !=
                                                                          null &&
                                                                      eventStartDate !=
                                                                          null) {
                                                                    if (!eventStartDate
                                                                        .isAfter(
                                                                      planStartDate,
                                                                    )) {
                                                                      newMap[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .eventStartDate = null;
                                                                    }
                                                                  }
                                                                }
                                                              } on Exception catch (e) {
                                                                FlutterDev.log(
                                                                  "onChnagePlannedStartDate $e",
                                                                );
                                                              }

                                                              if (newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .campaignEndDate !=
                                                                  null) {
                                                                final planStartDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  value,
                                                                );

                                                                final campEndDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .campaignEndDate!,
                                                                );

                                                                if (planStartDate !=
                                                                        null &&
                                                                    campEndDate !=
                                                                        null) {
                                                                  if (planStartDate
                                                                      .isAfter(
                                                                    campEndDate,
                                                                  )) {
                                                                    newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .campaignEndDate = null;
                                                                  }
                                                                }
                                                              }

                                                              // >

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageCustomerviewableCampName:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .customerViewableCampName = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageCampaignSummary:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .campaignSummary = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageWebsiteLink:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .websiteLink = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageEventLocation:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .eventLocation = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageEventStartDate:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .eventStartDate = value;

                                                              // < Clear Date

                                                              if (newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .eventEndDate !=
                                                                  null) {
                                                                final eventStartDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  value,
                                                                );

                                                                final eventEndDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .eventEndDate!,
                                                                );

                                                                if (eventEndDate !=
                                                                        null &&
                                                                    eventStartDate !=
                                                                        null) {
                                                                  if (!eventEndDate
                                                                      .isAfter(
                                                                    eventStartDate,
                                                                  )) {
                                                                    newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .eventEndDate = null;
                                                                  }
                                                                }
                                                              }

                                                              // >

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageEventEndDate:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .eventEndDate = value;

                                                              // < Clear Campaign End Date

                                                              if (newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .campaignEndDate !=
                                                                  null) {
                                                                final eventEndDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  value,
                                                                );

                                                                final campEndDate =
                                                                    DateTime
                                                                        .tryParse(
                                                                  newMap[entry.key]![
                                                                          getFormUpdatedIndex(
                                                                    entry.key,
                                                                    draftTacticForm
                                                                        .id,
                                                                  )]
                                                                      .campaignEndDate!,
                                                                );

                                                                if (eventEndDate !=
                                                                        null &&
                                                                    campEndDate !=
                                                                        null) {
                                                                  if (eventEndDate
                                                                      .isAfter(
                                                                    campEndDate,
                                                                  )) {
                                                                    newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                        .campaignEndDate = null;
                                                                  }
                                                                }
                                                              }

                                                              // >

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChangeCampaignEndDate:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();
                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .campaignEndDate = value;

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onChnageAdditionalCampaignDescriptor:
                                                                (final value) {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final newMap =
                                                                  filledCampaignFormsNewMap();

                                                              newMap[entry.key]![
                                                                      getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                  .additionalCampaignDescriptor = value;

                                                              // Second Asterisk Update in campaignName
                                                              final String? campaignPreview = newMap[entry.key]![
                                                                              getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                          .campaignPreview
                                                                          .toString() ==
                                                                      "null"
                                                                  ? newMap[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                      .campaignNameWithAsterisk
                                                                  : newMap[entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                      entry.key,
                                                                      draftTacticForm
                                                                          .id,
                                                                    )]
                                                                      .campaignPreview;
                                                              final asteriskUpdatedData =
                                                                  stringReplaceAt(
                                                                original:
                                                                    "$campaignPreview",
                                                                match: "*",
                                                                matchNumber: 1,
                                                                replacement:
                                                                    value.isEmpty
                                                                        ? "*"
                                                                        : value,
                                                              );

                                                              String?
                                                                  allAsteriskUpdated;

                                                              allAsteriskUpdated =
                                                                  stringReplaceAt(
                                                                original:
                                                                    asteriskUpdatedData,
                                                                match: "*",
                                                                matchNumber:
                                                                    RegExp(r'\*[_]').allMatches(asteriskUpdatedData).length >
                                                                            1
                                                                        ? 2
                                                                        : 1,
                                                                replacement: newMap[entry.key]![getFormUpdatedIndex(entry.key, draftTacticForm.id)]
                                                                            .offerTypeAsteriskValue !=
                                                                        null
                                                                    ? newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                        entry
                                                                            .key,
                                                                        draftTacticForm
                                                                            .id,
                                                                      )]
                                                                        .offerTypeAsteriskValue!
                                                                    : "*",
                                                              );

                                                              if (asteriskUpdatedData
                                                                      .length >
                                                                  80) {
                                                                showToast(
                                                                  msg: AppStrrings
                                                                      .limitNameUpdateDescriptor,
                                                                  webBgColor:
                                                                      "linear-gradient(to right, #FF0000, #FF0000)",
                                                                  textColor:
                                                                      Colors
                                                                          .white,
                                                                );
                                                              } else {
                                                                newMap[entry.key]![
                                                                            getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                        .campaignName =
                                                                    allAsteriskUpdated
                                                                        .toUpperCase()
                                                                        .replaceAll(
                                                                          RegExp(
                                                                            r'\s+',
                                                                          ),
                                                                          "-",
                                                                        );
                                                                newMap[entry.key]![
                                                                        getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )]
                                                                    .additionalCampaignDescriptorAsteriskValue = value
                                                                        .isEmpty
                                                                    ? "*"
                                                                    : value
                                                                        .toUpperCase();
                                                              }

                                                              filledCampaignForms
                                                                      .value =
                                                                  newMap;
                                                            },
                                                            onTapSave:
                                                                () async {
                                                              formAddIfNotContains(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              );

                                                              final Map<String,
                                                                      AdditionalCampaignFormDetailsModel>
                                                                  fromData = {
                                                                entry
                                                                    .key: filledCampaignForms
                                                                            .value[
                                                                        entry
                                                                            .key]![
                                                                    getFormUpdatedIndex(
                                                                  entry.key,
                                                                  draftTacticForm
                                                                      .id,
                                                                )],
                                                              };

                                                              final String?
                                                                  currentCampName =
                                                                  filledCampaignForms
                                                                      .value[
                                                                          entry
                                                                              .key]![
                                                                          getFormUpdatedIndex(
                                                                entry.key,
                                                                draftTacticForm
                                                                    .id,
                                                              )]
                                                                      .campaignName;

                                                              // First check duplicate in filledCampaignForms

                                                              final int
                                                                  duplicateCount =
                                                                  filledCampaignForms
                                                                      .value
                                                                      .values
                                                                      .expand(
                                                                (final list) =>
                                                                    list,
                                                              )
                                                                      .where(
                                                                          (final model) {
                                                                return model
                                                                        .campaignName
                                                                        ?.toLowerCase() ==
                                                                    "$currentCampName"
                                                                        .toLowerCase();
                                                              }).length;

                                                              // Second check duplicate in existing draftTactics from API

                                                              final int duplicateCampCount = state
                                                                      .result
                                                                      .draftTactics
                                                                      ?.values
                                                                      .expand(
                                                                        (final outerMap) =>
                                                                            outerMap.values,
                                                                      ) // Get all inner lists
                                                                      .expand(
                                                                        (final campaignList) =>
                                                                            campaignList,
                                                                      ) // Flatten to list of Campaign
                                                                      .where(
                                                                          (final campaign) {
                                                                    return campaign
                                                                            .campaignName
                                                                            ?.toLowerCase() ==
                                                                        "$currentCampName"
                                                                            .toLowerCase();
                                                                  }).length ??
                                                                  0;

                                                              bool isOk = false;

                                                              if ((duplicateCount +
                                                                      duplicateCampCount) >
                                                                  1) {
                                                                final okValue =
                                                                    await showDialog<
                                                                        bool>(
                                                                  barrierDismissible:
                                                                      false,
                                                                  // ignore: use_build_context_synchronously
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (final context) =>
                                                                          ConfirmationDialog(
                                                                    title: AppStrrings
                                                                        .duplicateNameWarning,
                                                                    description:
                                                                        AppStrrings
                                                                            .duplicateCampaignNameConfirm,
                                                                    onYes: () {
                                                                      Navigator
                                                                          .of(
                                                                        context,
                                                                      ).pop(
                                                                        true,
                                                                      );
                                                                    },
                                                                    onNo: () {
                                                                      Navigator
                                                                          .of(
                                                                        context,
                                                                      ).pop(
                                                                        false,
                                                                      );
                                                                    },
                                                                  ),
                                                                );

                                                                isOk =
                                                                    okValue ??
                                                                        false;

                                                                if (isOk ==
                                                                    true) {
                                                                  // ignore: use_build_context_synchronously
                                                                  context
                                                                      .read<
                                                                          AdditionalFieldCampaignBloc>()
                                                                      .add(
                                                                        SaveCampaignFormEvent(
                                                                          formData:
                                                                              fromData,
                                                                        ),
                                                                      );
                                                                }
                                                              } else {
                                                                context
                                                                    .read<
                                                                        AdditionalFieldCampaignBloc>()
                                                                    .add(
                                                                      SaveCampaignFormEvent(
                                                                        formData:
                                                                            fromData,
                                                                      ),
                                                                    );
                                                              }
                                                            },
                                                          ),
                                                        );
                                                      }),
                                                    );
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),

                                    // Footer section submit and back button

                                    if ((parentPrograms.length - 1) ==
                                        parentProgramIndex)
                                      const SizedBox(height: 16),
                                    if ((parentPrograms.length - 1) ==
                                        parentProgramIndex)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          BuildButton(
                                            text: (additionalFieldCampaignState
                                                        is LoadingAdditionalFieldCampaign &&
                                                    additionalFieldCampaignState
                                                            .tacticAndCampaignId ==
                                                        null)
                                                ? AppStrrings.loading
                                                : AppStrrings.saveContinue,
                                            onPressed: () async {
                                              if ((additionalFieldCampaignState
                                                      is LoadingAdditionalFieldCampaign &&
                                                  additionalFieldCampaignState
                                                          .tacticAndCampaignId ==
                                                      null)) {
                                                return;
                                              }
                                              if (filledCampaignForms.value ==
                                                  {}) {
                                                showToast(
                                                  msg: AppStrrings
                                                      .campaignIsRequiredBeforeSubmission,
                                                  webBgColor:
                                                      "linear-gradient(to right, #FF0000, #FF0000)",
                                                  textColor: Colors.white,
                                                );
                                              } else {
                                                // check if there Unsubmitted form
                                                final bool hasAnyUnsubmitted =
                                                    state.result.draftTactics
                                                            ?.values
                                                            .expand(
                                                              (final innerMap) =>
                                                                  innerMap
                                                                      .values,
                                                            )
                                                            .expand(
                                                              (final list) =>
                                                                  list,
                                                            )
                                                            .any(
                                                              (final campaign) =>
                                                                  campaign
                                                                      .isAdditionalFieldAdded ==
                                                                  false,
                                                            ) ??
                                                        false;

                                                final bool hasAnyValidForm =
                                                    filledCampaignForms
                                                        .value.values
                                                        .expand(
                                                          (final list) => list,
                                                        )
                                                        .any(
                                                          (final form) =>
                                                              form
                                                                      .validateIsNotEmpty(
                                                                    campaignFields:
                                                                        state
                                                                            .campaignFields,
                                                                  ) ==
                                                                  true &&
                                                              (form.isAdditionalFieldAdded ==
                                                                      false ||
                                                                  form.isAdditionalFieldAdded ==
                                                                      null),
                                                        );

                                                final bool
                                                    hasAnyIncompleteForm =
                                                    filledCampaignForms
                                                        .value.values
                                                        .expand(
                                                          (final list) => list,
                                                        )
                                                        .any(
                                                          (final form) => (form
                                                                      .isAdditionalFieldAdded ==
                                                                  false ||
                                                              form.isAdditionalFieldAdded ==
                                                                  null),
                                                        );

                                                if (hasAnyValidForm == false &&
                                                    hasAnyIncompleteForm ==
                                                        true) {
                                                  isErrorInForm = true;
                                                  setState(() {});
                                                  return;
                                                } else {
                                                  isErrorInForm = false;
                                                  setState(() {});
                                                }

                                                if (hasAnyUnsubmitted) {
                                                  if (hasAnyValidForm) {
                                                    // Validated Data
                                                    final Map<
                                                            String,
                                                            List<
                                                                AdditionalCampaignFormDetailsModel>>
                                                        validatedFormsData =
                                                        filledCampaignForms
                                                            .value
                                                            .map((
                                                      final key,
                                                      final list,
                                                    ) {
                                                      final filteredList = list
                                                          .where(
                                                              (final campaign) {
                                                        return (campaign
                                                                    .validateIsNotEmpty(
                                                                  campaignFields:
                                                                      state
                                                                          .campaignFields,
                                                                ) ==
                                                                true &&
                                                            (campaign.isAdditionalFieldAdded ==
                                                                    false ||
                                                                campaign.isAdditionalFieldAdded ==
                                                                    null));
                                                      }).toList();
                                                      return MapEntry(
                                                        key,
                                                        filteredList,
                                                      );
                                                    });

                                                    isSaveAllPress = true;
                                                    setState(() {});

                                                    // Duplcate check again before bulk
                                                    //  submission

                                                    // Name, Count

                                                    final Map<String, int>
                                                        // ignore: no_leading_underscores_for_local_identifiers
                                                        _formsName = {};

                                                    // First check duplicate in filledCampaignForms

                                                    final filledformformList =
                                                        filledCampaignForms
                                                            .value.values
                                                            .expand(
                                                              (final list) =>
                                                                  list,
                                                            )
                                                            .toList();
                                                    for (final formData
                                                        in filledformformList) {
                                                      if (!"${formData.campaignName}"
                                                              .contains("*") &&
                                                          _formsName
                                                              .containsKey(
                                                            "${formData.campaignName}",
                                                          )) {
                                                        _formsName[
                                                                "${formData.campaignName}"] =
                                                            _formsName[
                                                                    "${formData.campaignName}"]! +
                                                                1;
                                                      } else {
                                                        _formsName[
                                                            "${formData.campaignName}"] = 1;
                                                      }
                                                    }

                                                    // Second check duplicate in existing draftTactics from API

                                                    final allforms = state
                                                        .result
                                                        .draftTactics
                                                        ?.values
                                                        .expand(
                                                          (final outerMap) =>
                                                              outerMap.values,
                                                        ) // Get all inner lists
                                                        .expand(
                                                          (final campaignList) =>
                                                              campaignList,
                                                        )
                                                        .toList();

                                                    for (final campaignFrom
                                                        in allforms!) {
                                                      if (_formsName
                                                          .containsKey(
                                                        "${campaignFrom.campaignName}",
                                                      )) {
                                                        _formsName[
                                                                "${campaignFrom.campaignName}"] =
                                                            _formsName[
                                                                    "${campaignFrom.campaignName}"]! +
                                                                1;
                                                      } else {
                                                        _formsName[
                                                            "${campaignFrom.campaignName}"] = 1;
                                                      }
                                                    }

                                                    final duplicateCountForms =
                                                        _formsName.entries
                                                            .where(
                                                              (final entry) =>
                                                                  entry.value >
                                                                  1,
                                                            )
                                                            .toList();

                                                    bool isOk = false;

                                                    if (duplicateCountForms
                                                        .isNotEmpty) {
                                                      final okValue =
                                                          await showDialog<
                                                              bool>(
                                                        barrierDismissible:
                                                            false,
                                                        // ignore: use_build_context_synchronously
                                                        context: context,
                                                        builder: (final context) =>
                                                            ConfirmationDialog(
                                                          title: AppStrrings
                                                              .duplicateNameWarning,
                                                          description: AppStrrings
                                                              .duplicateCampaignNameConfirm,
                                                          onYes: () {
                                                            Navigator.of(
                                                              context,
                                                            ).pop(true);
                                                          },
                                                          onNo: () {
                                                            Navigator.of(
                                                              context,
                                                            ).pop(false);
                                                          },
                                                        ),
                                                      );

                                                      isOk = okValue ?? false;

                                                      //  send forms
                                                      if (isOk == true) {
                                                        // ignore: use_build_context_synchronously
                                                        context
                                                            .read<
                                                                AdditionalFieldCampaignBloc>()
                                                            .add(
                                                              SaveBulkCampaignFormEvent(
                                                                formDataMap:
                                                                    validatedFormsData,
                                                              ),
                                                            );
                                                      }
                                                    } else {
                                                      context
                                                          .read<
                                                              AdditionalFieldCampaignBloc>()
                                                          .add(
                                                            SaveBulkCampaignFormEvent(
                                                              formDataMap:
                                                                  validatedFormsData,
                                                            ),
                                                          );
                                                    }

                                                    // ignore: use_build_context_synchronously
                                                  } else {
                                                    isSaveAllPress = true;
                                                    setState(() {});
                                                  }
                                                } else {
                                                  final encodedDraftId =
                                                      base64UrlEncode(
                                                    utf8.encode(
                                                      jsonEncode(
                                                        draftId,
                                                      ),
                                                    ),
                                                  );
                                                  await AutoRouter.of(context)
                                                      .popAndPush(
                                                    AdditionalFormReviewRoute(
                                                      draftId: encodedDraftId,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                            height: 40,
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 5),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                  ],
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

String stringReplaceAt({
  required final String original,
  required final String match,
  required final int matchNumber,
  required final String replacement,
}) {
  try {
    String convertedData = "";
    final List<String> convertedDataList = [];
    int starIndex = 0;

    if (match.length > 1) {
      final sptilData = original.split("_");
      for (int i = 0; i < sptilData.length; i++) {
        if (sptilData[i] == match) {
          starIndex = starIndex + 1;
          if (starIndex == matchNumber) {
            convertedDataList.add(replacement);
          } else {
            convertedDataList.add(original.split("_")[i]);
          }
        } else {
          convertedDataList.add(original.split("_")[i]);
        }
      }
      return convertedDataList.join("_");
    } else {
      for (int i = 0; i < original.length; i++) {
        if (original[i] == match) {
          starIndex = starIndex + 1;

          if (starIndex == matchNumber) {
            convertedData = convertedData + replacement;
          } else {
            convertedData = convertedData + original[i];
          }
        } else {
          convertedData = convertedData + original[i];
        }
      }
      return convertedData;
    }
  } on Exception catch (_) {
    return original;
  }
}
