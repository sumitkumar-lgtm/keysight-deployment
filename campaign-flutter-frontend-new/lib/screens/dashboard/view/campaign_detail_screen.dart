import 'dart:convert';
import 'dart:developer';

import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_update_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/region_location_reponse.dart';
import 'package:campaign_flutter_frontend/core/navigation/routes.gr.dart';
import 'package:campaign_flutter_frontend/core/providers/user_provider.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/date_parser.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_field_campaign_bloc/additional_field_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/additional_form_review_bloc/additional_form_review_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/widgets/approve_dialog.dart';
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/widgets/approved_success_dialog.dart';
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/widgets/campaign_form_details_widget.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/view/widget/unapproved_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

@RoutePage()
class CampaignDetailScreen extends StatefulWidget {
  const CampaignDetailScreen({
    super.key,
    @QueryParam('isEditable') this.isEditable,
    @QueryParam('campaignId') this.campaignId,
    @QueryParam('isTacticLevelEditable') this.isTacticLevelEditable,
    @QueryParam('draftId') this.draftId,
    @QueryParam('tacticSubType') this.tacticSubType,
    @QueryParam('parentProgram') this.parentProgram,
    @QueryParam('status') this.status,
    @QueryParam('isDuplicateCampaign') this.isDuplicateCampaign,
  });

  final String? campaignId;
  final bool? isEditable;
  final bool? isTacticLevelEditable;
  final String? tacticSubType;
  final String? parentProgram;
  final String? status;
  final String? draftId;
  final bool? isDuplicateCampaign;

  @override
  State<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends State<CampaignDetailScreen> {
  @override
  void initState() {
    selectedStatus = getStatus(widget.status);
    context.read<FetchCampaignBloc>().add(
          FetchCampaignsEvent(
            filtersRequest: CampaignFiltersRequest(
              status: widget.status,
              campaignId: widget.campaignId,
              page: currentPage,
            ),
          ),
        );

    final campaignBloc = context.read<CampaignBloc>();
    // Future.delayed(const Duration(milliseconds: 1000), () {
    campaignBloc.add(LoadCampaignFields());
    // });
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> campaignStatus = ["Accepted", "In-Review", "Draft", "Rejected"];

  late Status selectedStatus;
  List<RegionLocationModel> campaignRegion = [];
  int currentPage = 1;
  Campaign? campaignDataConverted;
  ValueNotifier<String?> onEditIdValueNotifier = ValueNotifier(null);

  bool? allowParentEdit = false;
  late bool isManager;
  @override
  Widget build(final BuildContext context) {
    final user = getIt.get<UserProvider>().user;

    return ResponsiveScaffold(
      title: (widget.isDuplicateCampaign ?? false)
          ? null
          : headingFromStatus(selectedStatus),
      showCreateButton: false,
      showBackButton: true,
      onTapBack: () async {
        widget.isDuplicateCampaign == true
            ? await AutoRouter.of(context).replace(
                DuplicateCampaignsRoute(
                  campaignId: widget.campaignId,
                ),
              )
            : AutoRouter.of(context).replace(
                CampaignNameRoute(
                  parentProgram: widget.parentProgram,
                  tacticSubType: widget.tacticSubType,
                  status: widget.status,
                ),
              );
      },
      secondaryButtonWidget: (widget.isDuplicateCampaign ?? false)
          ? const SizedBox()
          : allowParentEdit == true
              ? InkWell(
                  onTap: () async {
                    final encodedDraftId = base64UrlEncode(utf8.encode(jsonEncode(widget.draftId!)));
                    final encodedTacticSubType = base64UrlEncode(utf8.encode(jsonEncode(widget.tacticSubType)));
                    await AutoRouter.of(context).replace(
                      AdditionalFormReviewRoute(
                        draftId: encodedDraftId,
                        tacticSubType: encodedTacticSubType,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    child: SvgPicture.asset(
                      AssetsPaths.editPenIconSvg,
                      width: 20,
                      height: 20,
                    ),
                  ),
                )
              : const SizedBox(),
      child: Column(
        children: [
          if (context.screenWidth < 880) ...[
            const SizedBox(
              height: 16,
            ),
            (widget.isDuplicateCampaign ?? false)
                ? const SizedBox()
                : allowParentEdit == true
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            onTap: () async {
                              await AutoRouter.of(context).push(
                                AdditionalDetailsRoute(
                                  draftId: widget.draftId!,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              child: SvgPicture.asset(
                                AssetsPaths.editPenIconSvg,
                                width: 20,
                                height: 20,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(),
            const SizedBox(
              height: 16,
            ),
          ],
          Expanded(
            child: BlocConsumer<FetchCampaignBloc, FetchCampaignState>(
              listener: (final context, final state) {
                if (state is CampaignUpdateSuccess) {
                  showApprovedSuccessDialog(
                    context,
                    selectedStatus.status,
                    widget.parentProgram,
                    widget.tacticSubType,
                  );
                }
                if (state is CampaignDetailLoaded) {
                  setState(() {
                    selectedStatus = getStatus(
                      state.response?.campaigns.first.status ?? widget.status,
                    );
                    allowParentEdit =
                        state.response?.campaigns.first.allowParentEdit;
                    isManager =
                        user?.role == UserRole.manager.role ? true : false;
                  });
                }
              },
              builder: (final context, final state) {
                if (state is FetchCampaignLoading ||
                    state is CampaignUpdateLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else if ((state.response?.campaigns ?? []).isEmpty) {
                  return const Center(
                    child: Text(AppStrrings.noCampaignDetailsAvailable),
                  );
                } else {
                  return _buildCampaignDetails(
                    context.screenWidth,
                    state.response!,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignDetails(
    final double deviceWidth,
    final CampaignListResponse campaignsResponse,
  ) {
    final user = getIt.get<UserProvider>().user;
    final bool isAdminOrManager = ((user?.role == UserRole.admin.role ||
            user?.role == UserRole.manager.role))
        ? true
        : false;

    final bool isAdmin = user?.role == UserRole.admin.role ? true : false;

    if (campaignsResponse.campaigns.isEmpty) {
      return const Center(child: Text(AppStrrings.noCampaignDetailsAvailable));
    }

    campaignDataConverted = Campaign(
      id: campaignsResponse.campaigns.first.campaignId.toString(),
      primaryCampaign: campaignsResponse.campaigns.first.primaryCampaign,
      status: campaignsResponse.campaigns.first.status,
      topic: campaignsResponse.campaigns.first.topic,
      eventStartDate:
          extractDate(campaignsResponse.campaigns.first.eventStartDate),
      eventEndDate: extractDate(campaignsResponse.campaigns.first.eventEndDate),
      tacticSubType: campaignsResponse.campaigns.first.tacticSubType,
      numberOfTouches:
          int.parse(campaignsResponse.campaigns.first.numberOfTouches ?? "0"),
      emailGroup: campaignsResponse.campaigns.first.emailGroup,
      campaignName: campaignsResponse.campaigns.first.campaignName,
      fiscalYear: campaignsResponse.campaigns.first.fiscalYear,
      userId: campaignsResponse.campaigns.first.userId,
      parentProgramDescriptor:
          campaignsResponse.campaigns.first.parentProgramDescriptor,
      additionalCampaignDescriptor:
          campaignsResponse.campaigns.first.additionalCampaignDescriptor,
      offerType: campaignsResponse.campaigns.first.offerType,
      programFamily: campaignsResponse.campaigns.first.programFamily,
      campaignProduct: campaignsResponse.campaigns.first.campaignProduct,
      product: campaignsResponse.campaigns.first.product,
      offerSubType: campaignsResponse.campaigns.first.offerSubType,
      campaignProductSubtype:
          campaignsResponse.campaigns.first.campaignProductSubtype,
      primarySalesChannel:
          campaignsResponse.campaigns.first.primarySalesChannel,
      programImplementation:
          campaignsResponse.campaigns.first.programImplementation,
      audience: campaignsResponse.campaigns.first.audience,
      marcomLead: campaignsResponse.campaigns.first.marcomLead,
      mimUser: campaignsResponse.campaigns.first.mimUser,
      funnelType: campaignsResponse.campaigns.first.funnelType,
      campaignServices: campaignsResponse.campaigns.first.campaignServices,
      campaignSoftware: campaignsResponse.campaigns.first.campaignSoftware,
      campaignSummary: campaignsResponse.campaigns.first.campaignSummary,
      isTranslationRequired:
          campaignsResponse.campaigns.first.isTranslationRequired,
      languageUsed: campaignsResponse.campaigns.first.languageUsed,
      canvasType: campaignsResponse.campaigns.first.canvasType,
      routingInstructions:
          campaignsResponse.campaigns.first.routingInstructions,
      plannedStartDate:
          extractDate(campaignsResponse.campaigns.first.plannedStartDate),
      customerViewableCampName:
          campaignsResponse.campaigns.first.customerViewableCampName,
      webSiteLink: campaignsResponse.campaigns.first.webSiteLink,
      eventLocation: campaignsResponse.campaigns.first.eventLocation,
      location: campaignsResponse.campaigns.first.location,
      draftId: campaignsResponse.campaigns.first.draftId,
      parentProgram: campaignsResponse.campaigns.first.parentProgram,
      campaignEndDate: campaignsResponse.campaigns.first.campaignEndDate,
      allowParentEdit: campaignsResponse.campaigns.first.allowParentEdit,
      campaignPreview: campaignsResponse.campaigns.first.campaignPreview,
      isDuplicateCampaignName:
          campaignsResponse.campaigns.first.isDuplicateCampaignName,
    );
    return BlocConsumer<AdditionalFormReviewBloc, AdditionalFormReviewState>(
      listener: (final context, final additionalFormReviewState) {
        if (additionalFormReviewState is SubmitAdditionalReviewFormFailed) {
          showToast(
            toastLength: Toast.LENGTH_LONG,
            msg: additionalFormReviewState.errorMessage,
            webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
            textColor: Colors.white,
          );
        }
      },
      builder: (final context, final state) {
        return SingleChildScrollView(
          child: BlocConsumer<AdditionalFieldCampaignBloc,
              AdditionalFieldCampaignState>(
            listener: (final context, final additionalFieldCampaignState) {
              if (additionalFieldCampaignState is SaveAdditionalFieldCampaign) {
                context.read<AdditionalFormReviewBloc>().add(
                      GetAdditionalFormReviewListEvent(
                        draftId: widget.draftId!,
                      ),
                    );

                onEditIdValueNotifier.value = null;

                context.read<FetchCampaignBloc>().add(
                      FetchCampaignsEvent(
                        filtersRequest: CampaignFiltersRequest(
                          status: widget.status,
                          campaignId: widget.campaignId,
                          page: currentPage,
                        ),
                      ),
                    );
              }

              if (additionalFieldCampaignState
                  is ErrorAdditionalFieldCampaign) {
                showToast(
                  toastLength: Toast.LENGTH_LONG,
                  msg: additionalFieldCampaignState.errorMessage,
                  webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
                  textColor: Colors.white,
                );
              }
            },
            builder: (final context, final state) {
              return ValueListenableBuilder(
                valueListenable: onEditIdValueNotifier,
                builder: (final context, final onEditId, final child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      campaignsResponse.campaigns.first.status == "rejected"
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Static Note
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.yellow,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    AppStrrings
                                        .pleaseReviewFeedbackBeforeResubmission,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                UnapprovedWidget(
                                  campaignListResponse: campaignsResponse,
                                  draftId: widget.draftId,
                                  tacticSubType: widget.tacticSubType,
                                  status: widget.status,
                                ),
                              ],
                            )
                          : const SizedBox(),
                      const SizedBox(
                        height: 10,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: CampaignFormDetailsWidget(
                          isFromDuplicateCampaign:
                              widget.isDuplicateCampaign ?? false,
                          isEditable: (widget.isDuplicateCampaign ?? false)
                              ? false
                              : widget.status?.toLowerCase() ==
                                      Status.approved.status.toLowerCase()
                                  ? false
                                  : isAdmin
                                      ? true
                                      : user?.id ==
                                              campaignDataConverted?.userId
                                          ? true
                                          : false,
                          onTapSave: (final formData) {
                            context.read<AdditionalFieldCampaignBloc>().add(
                                  SaveCampaignFormEvent(
                                    changeToInReview:
                                        (selectedStatus == Status.rejected),
                                    formData: {
                                      campaignsResponse.campaigns.first.tactic!:
                                          formData,
                                    },
                                  ),
                                );
                          },
                          onEdit: (final form) {
                            onEditIdValueNotifier.value = null;

                            onEditIdValueNotifier.value = form.campaignId;
                          },
                          onCancel: () {
                            onEditIdValueNotifier.value = null;
                          },
                          isLoading: (state is LoadingAdditionalFieldCampaign),
                          isAdditionalDeatilsEditing: onEditId != null,
                          isAdminOrManager: isAdminOrManager,
                          padding: const EdgeInsets.only(
                            left: 18,
                            right: 18,
                            top: 0,
                            bottom: 18,
                          ),
                          formDeatils: campaignDataConverted!,
                          tacticType: campaignsResponse.campaigns.first.tactic,
                          bottomWidget: (widget.isDuplicateCampaign ?? false) ||
                                  (((campaignsResponse.assignedReviewers !=
                                                      null &&
                                                  (campaignsResponse
                                                              .assignedReviewers ??
                                                          [])
                                                      .isNotEmpty) &&
                                              !(campaignsResponse
                                                          .assignedReviewers ??
                                                      [])
                                                  .contains(user?.id)) &&
                                          user?.role ==
                                              UserRole.manager.role) ==
                                      true
                              ? const SizedBox()
                              : !isAdminOrManager ||
                                      (campaignsResponse
                                              .campaigns.first.status ==
                                          "accepted") ||
                                      (campaignsResponse
                                              .campaigns.first.status ==
                                          "rejected")
                                  ? const SizedBox()
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () async {
                                            selectedStatus = Status.rejected;

                                            showRejectionReasonDialog(
                                              context,
                                              widget.campaignId,
                                              selectedStatus.status,
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 30,
                                              vertical: 15,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          child: const Text(
                                            AppStrrings.reject,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w300,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final DateTime currentDate =
                                                DateTime.now();
                                            final campaignEndDate =
                                                campaignsResponse.campaigns
                                                    .first.campaignEndDate;

                                            DateTime? endDate;

                                            // Null or empty check
                                            if (campaignEndDate != null &&
                                                campaignEndDate
                                                    .trim()
                                                    .isNotEmpty) {
                                              try {
                                                // Try parsing
                                                endDate = DateTime.parse(
                                                  campaignEndDate,
                                                ).toLocal();
                                              } on Exception catch (e) {
                                                log(e.toString());
                                                // Invalid format
                                              }
                                            }

                                            // Expired flag
                                            final bool isExpired = endDate !=
                                                    null &&
                                                endDate.isBefore(currentDate);

                                            selectedStatus = Status.approved;

                                            if (isExpired ||
                                                widget.tacticSubType ==
                                                    "Eloqua Email" ||
                                                widget.tacticSubType!.contains(
                                                  "Virtual Event",
                                                )) {
                                              showApproveDialog(
                                                context,
                                                widget.campaignId,
                                                selectedStatus.status,
                                                widget.tacticSubType,
                                                context
                                                    .read<CampaignBloc>()
                                                    .state
                                                    .campaignFields,
                                                isExpired,
                                              );
                                            } else {
                                              context
                                                  .read<FetchCampaignBloc>()
                                                  .add(
                                                    UpdateCampaignEvent(
                                                      updateRequest:
                                                          CampaignUpdateRequest(
                                                        status: selectedStatus
                                                            .status,
                                                        campaignId:
                                                            widget.campaignId,
                                                      ),
                                                    ),
                                                  );
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 25,
                                              vertical: 15,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          child: const Text(
                                            AppStrrings.approve,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w300,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  String headingFromStatus(final Status status) {
    if (status.status == "accepted") return AppStrrings.approvedRequest;
    if (status.status == "in-review") return AppStrrings.inReviewRequest;
    if (status.status == "draft") return AppStrrings.draftRequest;
    if (status.status == "rejected") return AppStrrings.rejectedRequest;
    return AppStrrings.request;
  }
}

BoxDecoration getDecoration(final String status) {
  if (status == "accepted") {
    return BoxDecoration(
      color: const Color.fromRGBO(84, 173, 71, 0.1),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color.fromRGBO(84, 173, 71, 1)),
    );
  }
  if (status == "in-review") {
    return BoxDecoration(
      color: const Color.fromRGBO(243, 197, 28, 0.1),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color.fromRGBO(243, 197, 28, 1)),
    );
  }
  if (status == "draft") {
    return BoxDecoration(
      color: const Color.fromRGBO(0, 191, 255, 0.1),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color.fromRGBO(0, 191, 255, 1)),
    );
  }
  if (status == "rejected") {
    return BoxDecoration(
      color: const Color.fromRGBO(242, 80, 34, 0.1),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color.fromRGBO(242, 80, 34, 1)),
    );
  }
  return const BoxDecoration();
}

Color getTextColor(final String status) {
  if (status == "accepted") return const Color.fromRGBO(84, 173, 71, 1);
  if (status == "in-review") return const Color.fromRGBO(243, 197, 28, 1);
  if (status == "draft") return const Color.fromRGBO(0, 191, 255, 1);
  if (status == "rejected") return const Color.fromRGBO(242, 80, 34, 1);
  return const Color.fromRGBO(0, 0, 0, 1);
}

Status getStatus(final String? status) {
  if (status == "accepted") return Status.approved;
  if (status == "in-review") return Status.inReview;
  if (status == "draft") return Status.draft;
  if (status == "rejected") return Status.rejected;
  // Default case if status doesn't match any known value
  return Status.draft;
}
