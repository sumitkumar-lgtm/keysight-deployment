import 'dart:convert';

import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_field_campaign_bloc/additional_field_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/widgets/campaign_form_details_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/delete_dialog_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/dropdown_header_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import '../../bloc/additional_form_review_bloc/additional_form_review_bloc.dart';
// ignore_for_file: avoid_synchronous_navigation

@RoutePage()
class AdditionalFormReviewScreen extends StatefulWidget {
  const AdditionalFormReviewScreen({
    super.key,
    @PathParam('draftId') required this.draftId,
    @QueryParam('tacticSubType') this.tacticSubType,
  });

  final String? draftId;
  final String? tacticSubType;

  @override
  State<AdditionalFormReviewScreen> createState() =>
      _AdditionalFormReviewScreenState();
}

class _AdditionalFormReviewScreenState
    extends State<AdditionalFormReviewScreen> {
  String? campaignName;
  ValueNotifier<Set<String>> isExpandedForms = ValueNotifier({});
  ValueNotifier<String?> onEditIdValueNotifier = ValueNotifier(null);

  void expandOrCollapseForm({final String? formId}) {
    if (formId == null) {
      isExpandedForms.value = {};
      return;
    }
    final current = isExpandedForms.value;
    final updated = Set<String>.from(current);

    if (current.contains(formId)) {
      updated.remove(formId);
    } else {
      updated.add(formId);
    }

    isExpandedForms.value = updated;
  }

  late final String decodedDraftId;
  late final String? decodedTacticSubType;

  @override
  void initState() {
    decodedDraftId = jsonDecode(utf8.decode(base64Decode(widget.draftId!)));
    decodedTacticSubType = widget.tacticSubType != null
        ? jsonDecode(utf8.decode(base64Decode(widget.tacticSubType!)))
        : null;
    context.read<AdditionalFormReviewBloc>().add(
          GetAdditionalFormReviewListEvent(
            draftId: decodedDraftId,
            tacticSubType: decodedTacticSubType,
            isLoadingRun: true,
          ),
        );
    Future.delayed(const Duration(milliseconds: 700), () {
      WidgetsBinding.instance.addPostFrameCallback((final _) {
        context.read<CampaignBloc>().add(LoadCampaignFields());
      });
    });
    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;

    return BlocConsumer<AdditionalFormReviewBloc, AdditionalFormReviewState>(
      listener: (final context, final additionalFormReviewState) {
        if (additionalFormReviewState is SubmitAdditionalReviewFormSuccess) {
          expandOrCollapseForm(
            formId: additionalFormReviewState.formTacticAndId!.values.first,
          );
          if ((additionalFormReviewState.reviewForms ?? {}).isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              // AutoRouter.of(context).replaceAll([const DashboardRoute()]);
              await AutoRouter.of(context).popAndPush(const DashboardRoute());
            });
          }
        }

        if (additionalFormReviewState is SubmitAllAdditionalReviewFormSuccess) {
          expandOrCollapseForm();
          if ((additionalFormReviewState.reviewForms ?? {}).isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              // AutoRouter.of(context).replaceAll([const DashboardRoute()]);
              await AutoRouter.of(context).popAndPush(const DashboardRoute());
            });
          }
        }

        if (additionalFormReviewState is DeleteAdditionalReviewFormSuccess) {
          expandOrCollapseForm(
            formId: additionalFormReviewState.tacticAndId.values.first,
          );
          if ((additionalFormReviewState.reviewForms ?? {}).isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((final _) async {
              // AutoRouter.of(context).replaceAll([const DashboardRoute()]);
              await AutoRouter.of(context).popAndPush(const DashboardRoute());
            });
          } else {
            Future.delayed(const Duration(milliseconds: 150), () {
              // ignore: use_build_context_synchronously
              context.read<AdditionalFormReviewBloc>().add(
                    GetAdditionalFormReviewListEvent(
                      draftId: decodedDraftId,
                      tacticSubType: decodedTacticSubType,
                      isLoadingRun: true,
                    ),
                  );
            });
          }
        }
      },
      builder: (final context, final additionalFormReviewState) {
        final parentProgramKeys =
            (additionalFormReviewState.reviewForms ?? {}).keys.toList();
        return ResponsiveScaffold(
          webViewWidth: 750,
          title: "",
          showBackButton: true,
          onTapBack: () {
            if (widget.tacticSubType != null) {
              WidgetsBinding.instance.addPostFrameCallback((final _) async {
                await AutoRouter.of(context).popAndPush(
                  CampaignNameRoute(
                    parentProgram: parentProgramKeys[0],
                    tacticSubType: decodedTacticSubType,
                  ),
                );
              });
            } else {
              WidgetsBinding.instance.addPostFrameCallback((final _) async {
                await AutoRouter.of(context).popAndPush(
                  AdditionalDetailsRoute(draftId: decodedDraftId),
                );
              });
            }
          },
          child: (additionalFormReviewState is AdditionalFormReviewListLoading)
              ?
              // on loading
              const SizedBox(
                  child: Center(
                    child: AdaptivePlatformLoader(),
                  ),
                )

              // data error
              : (additionalFormReviewState is AdditionalFormReviewListFailed)
                  ? const SizedBox(
                      child: Center(
                        child: Text(
                          'Unable to load. Try Again!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    )
                  : ((additionalFormReviewState.reviewForms ?? {}).isEmpty)
                      ? const SizedBox(
                          child: Center(
                            child: Text(
                              AppStrrings.noAdditionalFormsFound,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              for (int parentProgramIndex = 0;
                                  parentProgramIndex < parentProgramKeys.length;
                                  parentProgramIndex++)
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    // Header
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        // Header with Campaign Name and Program Name
                                        Wrap(
                                          direction: isMobile
                                              ? Axis.vertical
                                              : Axis.horizontal,
                                          crossAxisAlignment: isMobile
                                              ? WrapCrossAlignment.start
                                              : WrapCrossAlignment.center,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(5),
                                              constraints: BoxConstraints(
                                                maxWidth: isMobile
                                                    ? context.screenWidth * 0.3
                                                    : context.screenWidth * 0.5,
                                              ),
                                              child: Text(
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                // ignore: unnecessary_string_interpolations
                                                "${parentProgramKeys[parentProgramIndex]}",
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xff282828),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12),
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

                                        // Send button
                                        if (parentProgramIndex == 0)
                                          InkWell(
                                            onTap: () {
                                              context
                                                  .read<
                                                      AdditionalFormReviewBloc>()
                                                  .add(
                                                    SubmitAllAdditionalReviewFormEvent(
                                                      froms: additionalFormReviewState
                                                              .reviewForms![
                                                                  parentProgramKeys[
                                                                      parentProgramIndex]]
                                                              ?.values
                                                              .expand(
                                                                (final e) => e,
                                                              )
                                                              .toList() ??
                                                          [],
                                                      draftId: decodedDraftId,
                                                      isUpdate: false,
                                                    ),
                                                  );
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xff212121),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                (additionalFormReviewState
                                                        is SubmitAdditionalReviewFormBulkLoading)
                                                    ? AppStrrings.loading3Dot
                                                    : AppStrrings
                                                        .sendCampaignsForReview,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w300,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    // Tactic Header dropdown
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: (additionalFormReviewState
                                                      .reviewForms![
                                                  parentProgramKeys[
                                                      parentProgramIndex]] ??
                                              {})
                                          .length,
                                      itemBuilder:
                                          (final context, final headerIndex) {
                                        final List<String>? tactics =
                                            additionalFormReviewState
                                                .reviewForms![parentProgramKeys[
                                                    parentProgramIndex]]
                                                ?.keys
                                                .toList();

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                          child: DropdownHeader(
                                            isExpanded: true,
                                            titleWidget: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Wrap(
                                                  // mainAxisAlignment:
                                                  //     MainAxisAlignment
                                                  //         .start,
                                                  direction: isMobile
                                                      ? Axis.vertical
                                                      : Axis.horizontal,

                                                  children: [
                                                    Text(
                                                      tactics?[headerIndex] ??
                                                          '',
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Color(
                                                          0xff282828,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      width: 8,
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          12,
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        AppStrrings.tactic,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                GestureDetector(
                                                  child: Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 15,
                                                      vertical: 5,
                                                    ),
                                                    child: SvgPicture.asset(
                                                      AssetsPaths
                                                          .editPenIconSvg,
                                                      width: 20,
                                                      height: 20,
                                                    ),
                                                  ),
                                                  onTap: () async {
                                                    await AutoRouter.of(context)
                                                        .replace(
                                                      CreateCampaignRoute(
                                                        draftId: decodedDraftId,
                                                        parentProgram:
                                                            parentProgramKeys[
                                                                parentProgramIndex],
                                                        subTactic: tactics?[
                                                                headerIndex] ??
                                                            '',
                                                        fromCampaignEdit: widget
                                                                .tacticSubType !=
                                                            null,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                            backgroundColor: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            onTap: () {},
                                            child:

                                                // Review Forms Doropdown

                                                Column(
                                              children: List.generate(
                                                (additionalFormReviewState
                                                                    .reviewForms![
                                                                parentProgramKeys[
                                                                    parentProgramIndex]]![
                                                            tactics![
                                                                headerIndex]] ??
                                                        [])
                                                    .length,
                                                (final formIndex) {
                                                  final reviewForm =
                                                      additionalFormReviewState
                                                                  .reviewForms![
                                                              parentProgramKeys[
                                                                  parentProgramIndex]]![
                                                          tactics[headerIndex]];

                                                  return ValueListenableBuilder(
                                                    valueListenable:
                                                        isExpandedForms,
                                                    builder: (
                                                      final context,
                                                      final isExpandedFormsData,
                                                      final _,
                                                    ) {
                                                      return DropdownHeader2(
                                                        isExpanded:
                                                            isExpandedFormsData
                                                                .contains(
                                                          reviewForm![formIndex]
                                                              .id,
                                                        ),
                                                        onTap: () {
                                                          expandOrCollapseForm(
                                                            formId: reviewForm[
                                                                    formIndex]
                                                                .id,
                                                          );
                                                        },
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                          left: 20,
                                                          top: 12,
                                                        ),
                                                        titleWidget: Wrap(
                                                          direction:
                                                              Axis.horizontal,
                                                          alignment:
                                                              WrapAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              "${reviewForm[formIndex].tacticSubType} - ${reviewForm[formIndex].location?.region} - ${reviewForm[formIndex].tactic!.contains("Eloqua Email") ? reviewForm[formIndex].emailGroup : reviewForm[formIndex].canvasType} - ${reviewForm[formIndex].campaignName?.split("_").last.replaceAll('T', 'Touch')}",
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Color(
                                                                  0xff282828,
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              width: 8,
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 8,
                                                                vertical: 2,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Colors
                                                                    .white,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  12,
                                                                ),
                                                              ),
                                                              child: const Text(
                                                                AppStrrings
                                                                    .subTactic,
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  color: Colors
                                                                      .black,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        rightWidget: Row(
                                                          children: [
                                                            // Delete Form
                                                            (additionalFormReviewState
                                                                        is DeleteAdditionalReviewFormLoading &&
                                                                    additionalFormReviewState.tacticAndId[tactics[
                                                                            headerIndex]] ==
                                                                        reviewForm[formIndex]
                                                                            .id)
                                                                ? const Text(
                                                                    AppStrrings
                                                                        .deleting3Dot,
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w300,
                                                                      color: Colors
                                                                          .black,
                                                                    ),
                                                                  )
                                                                : InkWell(
                                                                    onTap:
                                                                        () async {
                                                                      await showDialog(
                                                                        context:
                                                                            context,
                                                                        barrierDismissible:
                                                                            false,
                                                                        builder:
                                                                            (final _) =>
                                                                                DeleteConfirmationDialog(
                                                                          onCancel: () =>
                                                                              Navigator.of(context).pop(false),
                                                                          onConfirm:
                                                                              () {
                                                                            Navigator.of(context).pop(true);
                                                                            context.read<AdditionalFormReviewBloc>().add(
                                                                                  DeleteAdditionalReviewFormEvent(
                                                                                    parentProgramKey: parentProgramKeys[parentProgramIndex],
                                                                                    tacticAndId: {
                                                                                      tactics[headerIndex]: reviewForm[formIndex].id,
                                                                                    },
                                                                                  ),
                                                                                );
                                                                          },
                                                                        ),
                                                                      );
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      color: Colors
                                                                          .transparent,
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .all(
                                                                        6,
                                                                      ),
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        AssetsPaths
                                                                            .deleteIconSvg,
                                                                        width:
                                                                            20,
                                                                        height:
                                                                            20,
                                                                      ),
                                                                    ),
                                                                  ),
                                                            const SizedBox(
                                                              width: 15,
                                                            ),
                                                          ],
                                                        ),
                                                        backgroundColor:
                                                            Colors.white,
                                                        child:
                                                            ValueListenableBuilder(
                                                          valueListenable:
                                                              onEditIdValueNotifier,
                                                          builder: (
                                                            final context,
                                                            final onEditId,
                                                            final child,
                                                          ) {
                                                            return BlocConsumer<
                                                                AdditionalFieldCampaignBloc,
                                                                AdditionalFieldCampaignState>(
                                                              listener: (
                                                                final context,
                                                                final additionalFieldCampaignState,
                                                              ) {
                                                                if (additionalFieldCampaignState
                                                                    is SaveAdditionalFieldCampaign) {
                                                                  context
                                                                      .read<
                                                                          AdditionalFormReviewBloc>()
                                                                      .add(
                                                                        GetAdditionalFormReviewListEvent(
                                                                          draftId:
                                                                              decodedDraftId,
                                                                          isLoadingRun:
                                                                              false,
                                                                        ),
                                                                      );

                                                                  onEditIdValueNotifier
                                                                          .value =
                                                                      null;
                                                                }
                                                              },
                                                              builder: (
                                                                final context,
                                                                final state,
                                                              ) {
                                                                return CampaignFormDetailsWidget(
                                                                  isEditable:
                                                                      true,
                                                                  isAdditionalDeatilsEditing:
                                                                      (reviewForm[formIndex]
                                                                              .id ==
                                                                          onEditId),
                                                                  onEdit:
                                                                      (final form) {
                                                                    onEditIdValueNotifier
                                                                            .value =
                                                                        null;
                                                                    onEditIdValueNotifier
                                                                            .value =
                                                                        form.campaignId;
                                                                  },
                                                                  onCancel: () {
                                                                    onEditIdValueNotifier
                                                                            .value =
                                                                        null;
                                                                  },

                                                                  isLoading: (state
                                                                          is LoadingAdditionalFieldCampaign &&
                                                                      state.tacticAndCampaignId?.values
                                                                              .last ==
                                                                          reviewForm[formIndex]
                                                                              .id),
                                                                  campaignsForms:
                                                                      additionalFormReviewState
                                                                          .reviewForms,
                                                                  onTapSave:
                                                                      (final formData) {
                                                                    context
                                                                        .read<
                                                                            AdditionalFieldCampaignBloc>()
                                                                        .add(
                                                                          SaveCampaignFormEvent(
                                                                            formData: {
                                                                              tactics[headerIndex]: formData,
                                                                            },
                                                                          ),
                                                                        );
                                                                  },
                                                                  // << Todo: Currently we are not using signle submit Commented code for future use
                                                                  // bottomWidget: Row(
                                                                  //   mainAxisAlignment:
                                                                  //       MainAxisAlignment
                                                                  //           .end,
                                                                  //   children: [
                                                                  //     // On Submit
                                                                  //     InkWell(
                                                                  //       onTap: () {
                                                                  //         context
                                                                  //             .read<
                                                                  //                 AdditionalFormReviewBloc>()
                                                                  //             .add(
                                                                  //               SubmitSingleAdditionalReviewFormEvent(
                                                                  //                 campaign: reviewForm[formIndex],
                                                                  //                 tactic: tactics[headerIndex],
                                                                  //                 isUpdate: true,
                                                                  //               ),
                                                                  //             );
                                                                  //       },
                                                                  //       child:
                                                                  //           Container(
                                                                  //         padding: const EdgeInsets
                                                                  //             .symmetric(
                                                                  //             horizontal:
                                                                  //                 10,
                                                                  //             vertical:
                                                                  //                 8),
                                                                  //         decoration:
                                                                  //             BoxDecoration(
                                                                  //           color: Color(
                                                                  //               0xff212121),
                                                                  //           borderRadius:
                                                                  //               BorderRadius.circular(6),
                                                                  //         ),
                                                                  //         child:
                                                                  //             Text(
                                                                  //           (additionalFormReviewState is SubmitAdditionalReviewFormLoading &&
                                                                  //                   additionalFormReviewState.formTacticAndId[tactics[headerIndex]] == reviewForm[formIndex].id)
                                                                  //               ? 'Loading...'
                                                                  //               : 'Send for Review',
                                                                  //           style: TextStyle(
                                                                  //               fontSize:
                                                                  //                   12,
                                                                  //               fontWeight:
                                                                  //                   FontWeight.w300,
                                                                  //               color: Colors.white),
                                                                  //         ),
                                                                  //       ),
                                                                  //     ),
                                                                  //   ],
                                                                  // ),
                                                                  // >>
                                                                  tacticType:
                                                                      tactics[
                                                                          headerIndex],
                                                                  formDeatils:
                                                                      reviewForm[
                                                                          formIndex],
                                                                );
                                                              },
                                                            );
                                                          },
                                                        ),
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
        );
      },
    );
  }
}
