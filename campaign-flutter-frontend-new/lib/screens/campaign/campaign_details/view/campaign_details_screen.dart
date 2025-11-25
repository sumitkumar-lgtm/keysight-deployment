import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/screens/campaign/campaign_details/view/widgets/campaign_form_details_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';

// import 'widgets/approve_dialog.dart';

@RoutePage()
class CampaignDetailsScreen extends StatefulWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});
  final String? campaignId;

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  @override
  void initState() {
    super.initState();
  }

  final Campaign dummyCampaign = Campaign(
    id: "campaign_123",
    fiscalYear: "FY25",
    userId: "user_456",
    primaryCampaign: "Automotive",
    topic: "Cybersecurity",
    parentProgramDescriptor: "Q3 FY25 Program",
    additionalCampaignDescriptor: "Extra Touchpoint",
    offerType: "Contact Us",
    programFamily: "Digital Engagement",
    campaignProduct: "Cloud Analyzer",
    product: "Optimizer Pro",
    offerSubType: "Technical Guide",
    campaignProductSubtype: "Optimization Tools",
    primarySalesChannel: "Online",
    programImplementation: "Always-On",
    audience: "Developers",
    marcomLead: "Jane Doe",
    mimUser: "john.smith",
    emailGroup: "marketing@company.com",
    funnelType: "Top of Funnel",
    campaignServices: "Email, Content",
    campaignSoftware: "Eloqua",
    numberOfTouches: 3,
    campaignSummary: "Campaign to raise awareness of cloud optimization tools.",
    isTranslationRequired: false,
    languageUsed: "English",
    routingInstructions: "Route to Marcom team",
    plannedStartDate: "2025-07-15T00:00:00.000Z",
    customerViewableCampName: "Optimize Cloud Performance",
    webSiteLink: "https://company.com/campaign",
    eventLocation: "Las Vegas Convention Center",
    eventStartDate: "2025-08-01T09:00:00.000Z",
    eventEndDate: "2025-08-03T17:00:00.000Z",
    location: Location(region: "Americas", country: "United States"),
    campaignName: "FY25_AUTO_CYBER_Q3_EXTRA_Americas_US_CONTACT_AD",
    tacticSubType: "Advert - List Rental",
    status: "draft",
    draftId: "draft_XYZ123",
    parentProgram: "FY25 Main Program",
  );

  bool isAdmin = true;

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      webViewWidth: 750,
      child: SingleChildScrollView(
        child: Expanded(
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: CampaignFormDetailsWidget(
                  tacticType: "Hello",
                  formDeatils: dummyCampaign,
                  bottomWidget: isAdmin
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                // Reject logic
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              child: const Text(
                                'Reject',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton(
                              onPressed: () {
                                // Approve logic

                                // showApproveDialog(context, widget.campaignId,
                                //     Status.approved.status,widget.tacticSubType);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              child: const Text(
                                'Approve',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                // if (onSubmit != null && isLoading == false) {
                                //   onSubmit!();
                                // }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xff212121),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Send for Review',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w300,
                                    color: Colors.white,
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
        ),
      ),
    );
  }
}
