import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UnapprovedWidget extends StatefulWidget {
  const UnapprovedWidget({
    super.key,
    required this.status,
    required this.tacticSubType,
    required this.draftId,
    required this.campaignListResponse,
  });
  final String? draftId;
  final String? status;
  final String? tacticSubType;
  final CampaignListResponse campaignListResponse;

  @override
  State<UnapprovedWidget> createState() => _UnapprovedWidgetState();
}

class _UnapprovedWidgetState extends State<UnapprovedWidget> {
  late Status selectedStatus;

  @override
  Widget build(final BuildContext context) {
    selectedStatus = getStatus(widget.status);

    return Column(
      children: [
        _buildCampaignDetails(context.screenWidth, widget.campaignListResponse),
      ],
    );
  }

  Widget _buildCampaignDetails(
    final double deviceWidth,
    final CampaignListResponse campaignsResponse,
  ) {
    final isMobile = context.screenWidth < 220;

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
                  buildResponsiveWidgets2(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    isMobile,
                    widgets: [
                      _AddionalFormItemWidget(
                        title: AppStrrings.reasonForRejection,
                        description: _stringCheck(campaignDataConverted.reason),
                      ),
                      _AddionalFormItemWidget(
                        title: AppStrrings.rejectedBy,
                        description: _stringCheck(
                          campaignDataConverted.reviewBy,
                        ),
                      ),
                    ],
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

Status getStatus(final String? status) {
  if (status == "accepted") return Status.approved;
  if (status == "in-review") return Status.inReview;
  if (status == "draft") return Status.draft;
  if (status == "rejected") return Status.rejected;
  // Default case if status doesn't match any known value
  return Status.draft;
}
