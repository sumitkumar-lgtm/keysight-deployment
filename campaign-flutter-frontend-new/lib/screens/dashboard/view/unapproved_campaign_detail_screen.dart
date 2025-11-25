import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/region_location_reponse.dart';
import 'package:campaign_flutter_frontend/core/navigation/routes.gr.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

@RoutePage()
class UnapprovedCampaignDetailScreen extends StatefulWidget {
  const UnapprovedCampaignDetailScreen({
    super.key,
    @QueryParam('isEditable') this.isEditable,
    @QueryParam('campaignId') this.campaignId,
    @QueryParam('tacticSubType') this.tacticSubType,
    @QueryParam('parentProgram') this.parentProgram,
    @QueryParam('status') this.status,
    @QueryParam('draftId') this.draftId,
  });

  final String? campaignId;
  final bool? isEditable;
  final String? tacticSubType;
  final String? parentProgram;
  final String? status;
  final String? draftId;

  @override
  State<UnapprovedCampaignDetailScreen> createState() =>
      _UnapprovedCampaignDetailScreenState();
}

class _UnapprovedCampaignDetailScreenState
    extends State<UnapprovedCampaignDetailScreen> {
  @override
  void initState() {
    context.read<FetchCampaignBloc>().add(
          FetchCampaignsEvent(
            filtersRequest: CampaignFiltersRequest(
              status: widget.status,
              campaignId: widget.campaignId,
              page: currentPage,
            ),
          ),
        );
    // context.read<FetchCampaignBloc>().add(LoadRegionEvent());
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

  @override
  Widget build(final BuildContext context) {
    selectedStatus = getStatus(widget.status);

    return ResponsiveScaffold(
      title: AppStrrings.rejected,
      showCreateButton: true,
      showBackButton: true,
      buttonTitle: AppStrrings.addNewCampaign,
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: () => {
        AutoRouter.of(context).push(
          CreateCampaignRoute(),
        ),
      },
      actions: [
        const SizedBox(
          width: 20,
        ),
        BuildIconButton(
          text: AppStrrings.exportBy,
          icon: Icons.file_upload_outlined,
          bgColor: Colors.black,
          textColor: Colors.white,
          onPressed: () {
            // testing
            // AutoRouter.of(context).push(
            //   ReviewCampaignDraftRoute(draftId: "draft_A5VFW8"),
            // );
          },
        ),
      ],
      onTapBack: () async {
        await AutoRouter.of(context).replace(
          CampaignNameRoute(
            parentProgram: widget.parentProgram,
            tacticSubType: widget.tacticSubType,
            status: widget.status,
          ),
        );
      },
      child: Column(
        children: [
          if (context.screenWidth < 880) ...[
            const SizedBox(
              height: 16,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: BuildIconButton(
                text: AppStrrings.exportBy,
                icon: Icons.file_upload_outlined,
                bgColor: Colors.black,
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
            const SizedBox(
              height: 16,
            ),
          ],
          Expanded(
            child: BlocConsumer<FetchCampaignBloc, FetchCampaignState>(
              listener: (final context, final state) {},
              builder: (final context, final state) {
                if (state is CampaignDetailLoaded) {
                  return _buildCampaignDetails(
                    context.screenWidth,
                    state.response!,
                  );
                } else if (state is FetchCampaignErr) {
                  return Center(
                    child: Text(state.error),
                  );
                } else if (state is FetchCampaignLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else {
                  return const SizedBox.shrink();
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
    // final user = getIt.get<UserProvider>().user;
    final isMobile = context.screenWidth < 1000;

    // bool isAdminOrManager = ((user?.role == UserRole.admin.role ||
    //         user?.role == UserRole.manager.role))
    //     ? true
    //     : false;

    if (campaignsResponse.campaigns.isEmpty) {
      return const Center(child: Text(AppStrrings.noCampaignDetailsAvailable));
    }

    final campaignDataConverted = Campaign(
      id: campaignsResponse.campaigns.first.campaignId.toString(),
      primaryCampaign: campaignsResponse.campaigns.first.primaryCampaign,
      status: campaignsResponse.campaigns.first.status,
      topic: campaignsResponse.campaigns.first.topic,
      eventStartDate: campaignsResponse.campaigns.first.startDate,
      eventEndDate: campaignsResponse.campaigns.first.endDate,
      tacticSubType: campaignsResponse.campaigns.first.tacticSubType,
      numberOfTouches:
          int.parse(campaignsResponse.campaigns.first.numberOfTouches ?? "0.0"),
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
      routingInstructions:
          campaignsResponse.campaigns.first.routingInstructions,
      plannedStartDate: campaignsResponse.campaigns.first.plannedStartDate,
      customerViewableCampName:
          campaignsResponse.campaigns.first.customerViewableCampName,
      webSiteLink: campaignsResponse.campaigns.first.webSiteLink,
      eventLocation: campaignsResponse.campaigns.first.eventLocation,
      location: campaignsResponse.campaigns.first.location,
      draftId: campaignsResponse.campaigns.first.draftId,
      parentProgram: campaignsResponse.campaigns.first.parentProgram,
      reason: campaignsResponse.campaigns.first.reason,
      reviewBy: campaignsResponse.campaigns.first.reviewBy,
      updatedAt: campaignsResponse.campaigns.first.updatedAt,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Container(
              padding: const EdgeInsets.only(
                left: 18,
                right: 18,
                top: 0,
                bottom: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  // Campaign Name and Program Name

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: context.screenWidth * 0.5,
                        child: Text(
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          _stringCheck(
                            campaignDataConverted.campaignName,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xff282828),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          final encodedDraftId = base64UrlEncode(utf8.encode(jsonEncode(widget.draftId!)));
                          final encodedTacticSubType = base64UrlEncode(utf8.encode(jsonEncode(widget.tacticSubType)));
                          await AutoRouter.of(context).push(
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
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  buildResponsiveWidgets(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    isMobile,
                    _AddionalFormItemWidget(
                      title: AppStrrings.reasonForRejection,
                      description: _stringCheck(campaignDataConverted.reason),
                    ),
                    _AddionalFormItemWidget(
                      title: AppStrrings.unapprovedBy,
                      description: _stringCheck(campaignDataConverted.reviewBy),
                    ),
                  ),
                  _AddionalFormItemWidget(
                    title: AppStrrings.date,
                    description: DateFormat('yyyy-MM-dd').format(
                      DateTime.parse(
                        _stringCheck(
                          campaignDataConverted.updatedAt,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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

class _AddionalFormItemWidget extends StatelessWidget {
  const _AddionalFormItemWidget({
    required this.title,
    required this.description,
    // ignore: unused_element_parameter
    this.padding,
  });
  final String title;
  final String description;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.only(left: 0, top: 12, bottom: 12, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Color(0xff767676),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xff212121),
            ),
          ),
        ],
      ),
    );
  }
}

String _stringCheck(final String? value) {
  if (value == null || value == 'null' || value.isEmpty) {
    return '-';
  } else {
    return value;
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
