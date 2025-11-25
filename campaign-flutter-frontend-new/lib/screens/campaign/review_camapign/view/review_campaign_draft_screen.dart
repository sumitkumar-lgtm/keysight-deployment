import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/campaign_bloc/campaign_bloc.dart';

@RoutePage()
class ReviewCampaignDraftScreen extends StatefulWidget {
  const ReviewCampaignDraftScreen({
    super.key,
    @PathParam('draftId') required this.draftId,
  });
  final String draftId;

  @override
  State<ReviewCampaignDraftScreen> createState() =>
      _ReviewCampaignDraftScreenState();
}

class _ReviewCampaignDraftScreenState extends State<ReviewCampaignDraftScreen> {
  final Map<String, List<Map<String, String>>> _sectionItems = {
    'Advert': [
      {
        'Primary Campaign': 'Aerospace and Defense',
        'Topic': 'Aerospace-Cybersecurity',
        'Program Implementation': 'ABM (Account-Based Marketing)',
        'Program Family': 'Demand',
        'Parent Program Descriptor': '2025 Global Awareness Campaign',
        'Audience': 'IT Decision Makers',
        'Tactic': 'Advert',
        'Tactic Subtype': 'Advert-List Rental',
        'Summary':
            'Targeted email ad campaign to promote the new cybersecurity webinar series.',
        'Email Group': 'Non-Email',
        'Touches': '1',

        // Additional fields
        'Region': 'AMO',
        'Country': 'ALL Americas',
        'Translation Required': 'Yes',
        'Language': 'English',
        'Offer Type': 'Contact Us',
        'Offer Subtype': 'Course Workbook',
        'Routing Instructions': 'Route all leads to North America Sales team.',
        'Product Type': 'SaaS',
        'Product Subtype': 'AI Network',
        'Product': 'Bench',
        'Primary Sales Channel': 'DIRECT – TARGET',
        'Funnel Type': 'TOFU',
        'Planned Start Date': '2025-07-01',
        'Campaign Summary': '30-day trial campaign promoting SalesEdge Pro',
        'Website': 'https://www.salesedgepro.com/trial',
        'Event Location': 'Austin, TX',
        'Event Start': '2025-07-10',
        'Event End': '2025-07-12',
      },
      {
        'Primary Campaign': 'Aerospace and Defense',
        'Topic': 'Aerospace-Cybersecurity',
        'Program Implementation': 'ABM (Account-Based Marketing)',
        'Program Family': 'Demand',
        'Parent Program Descriptor': '2025 Global Awareness Campaign',
        'Audience': 'IT Decision Makers',
        'Tactic': 'Advert',
        'Tactic Subtype': 'Advert-List Rental',
        'Summary':
            'Targeted email ad campaign to promote the new cybersecurity webinar series.',
        'Email Group': 'Non-Email',
        'Touches': '1',

        // Additional fields
        'Region': 'AMO',
        'Country': 'ALL Americas',
        'Translation Required': 'Yes',
        'Language': 'English',
        'Offer Type': 'Contact Us',
        'Offer Subtype': 'Course Workbook',
        'Routing Instructions': 'Route all leads to North America Sales team.',
        'Product Type': 'SaaS',
        'Product Subtype': 'AI Network',
        'Product': 'Bench',
        'Primary Sales Channel': 'DIRECT – TARGET',
        'Funnel Type': 'TOFU',
        'Planned Start Date': '2025-07-01',
        'Campaign Summary': '30-day trial campaign promoting SalesEdge Pro',
        'Website': 'https://www.salesedgepro.com/trial',
        'Event Location': 'Austin, TX',
        'Event Start': '2025-07-10',
        'Event End': '2025-07-12',
      },
      {
        'Primary Campaign': 'Aerospace and Defense',
        'Topic': 'Aerospace-Cybersecurity',
        'Program Implementation': 'ABM (Account-Based Marketing)',
        'Program Family': 'Demand',
        'Parent Program Descriptor': '2025 Global Awareness Campaign',
        'Audience': 'IT Decision Makers',
        'Tactic': 'Advert',
        'Tactic Subtype': 'Advert-List Paid',
        'Summary':
            'Targeted email ad campaign to promote the new cybersecurity webinar series.',
        'Email Group': 'Non-Email',
        'Touches': '1',

        // Additional fields
        'Region': 'AMO',
        'Country': 'ALL Americas',
        'Translation Required': 'Yes',
        'Language': 'English',
        'Offer Type': 'Contact Us',
        'Offer Subtype': 'Course Workbook',
        'Routing Instructions': 'Route all leads to North America Sales team.',
        'Product Type': 'SaaS',
        'Product Subtype': 'AI Network',
        'Product': 'Bench',
        'Primary Sales Channel': 'DIRECT – TARGET',
        'Funnel Type': 'TOFU',
        'Planned Start Date': '2025-07-01',
        'Campaign Summary': '30-day trial campaign promoting SalesEdge Pro',
        'Website': 'https://www.salesedgepro.com/trial',
        'Event Location': 'Austin, TX',
        'Event Start': '2025-07-10',
        'Event End': '2025-07-12',
      }
    ],
    'Email': [
      {
        'Primary Campaign': 'Aerospace and Defense',
        'Topic': 'Aerospace-Cybersecurity',
        'Program Implementation': 'ABM (Account-Based Marketing)',
        'Program Family': 'Demand',
        'Parent Program Descriptor': '2025 Global Awareness Campaign',
        'Audience': 'IT Decision Makers',
        'Tactic': 'Advert',
        'Tactic Subtype': 'Advert-List Rental',
        'Summary':
            'Targeted email ad campaign to promote the new cybersecurity webinar series.',
        'Email Group': 'Non-Email',
        'Touches': '1',

        // Additional fields
        'Region': 'AMO',
        'Country': 'ALL Americas',
        'Translation Required': 'Yes',
        'Language': 'English',
        'Offer Type': 'Contact Us',
        'Offer Subtype': 'Course Workbook',
        'Routing Instructions': 'Route all leads to North America Sales team.',
        'Product Type': 'SaaS',
        'Product Subtype': 'AI Network',
        'Product': 'Bench',
        'Primary Sales Channel': 'DIRECT – TARGET',
        'Funnel Type': 'TOFU',
        'Planned Start Date': '2025-07-01',
        'Campaign Summary': '30-day trial campaign promoting SalesEdge Pro',
        'Website': 'https://www.salesedgepro.com/trial',
        'Event Location': 'Austin, TX',
        'Event Start': '2025-07-10',
        'Event End': '2025-07-12',
      }
    ],
  };

  @override
  void initState() {
    context
        .read<CampaignBloc>()
        .add(FetchReviewCampaign(draftId: widget.draftId));
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      title: AppStrrings.reviewCampaign,
      child: SingleChildScrollView(
        child: BlocConsumer<CampaignBloc, CampaignState>(
          listener: (final context, final state) {
            if (state is ErrorCampaignState) {
              // showToast(msg: "msg");
            }
          },
          builder: (final context, final state) {
            if (state is CampaignLoading) {
              return const Center(
                child: AdaptivePlatformLoader(),
              );
            } else if (state is ReviewDraftLoaded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _sectionItems.keys
                    .map(_buildTacticTile)
                    .toList(),
              );
            }
            return const Center(child: Text(AppStrrings.unableToLoadDraft));
          },
        ),
      ),
    );
  }

  Widget _buildTacticTile(final String title) {
    final items = _sectionItems[title] ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
          ),
        ],
      ),
      child: ExpansionTile(
        minTileHeight: 55,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
          side: const BorderSide(
            width: 1.0,
            color: Colors.black26,
          ),
        ),
        title: Text(title),
        children: items
            .map(
              (final item) => Container(
                margin: const EdgeInsets.symmetric(
                  vertical: 8.0,
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                    ),
                  ],
                ),
                child: ExpansionTile(
                  childrenPadding: const EdgeInsets.all(0),
                  tilePadding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 12.0,
                  ),
                  backgroundColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  trailing: IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.delete_outlined,
                      size: 18,
                      color: Colors.black,
                    ),
                  ),
                  title: Text(item['Tactic Subtype'] ?? ''),
                  children: [
                    CampaignDetailCard(
                      title: AppStrrings.parentProgram,
                      details: {
                        'Primary Campaign': item['Primary Campaign'] ?? '',
                        'Topic': item['Topic'] ?? '',
                        'Program Implementation':
                            item['Program Implementation'] ?? '',
                        'Program Family': item['Program Family'] ?? '',
                        'Parent Program Descriptor':
                            item['Parent Program Descriptor'] ?? '',
                        'Audience': item['Audience'] ?? '',
                      },
                    ),
                    CampaignDetailCard(
                      title: AppStrrings.tactics,
                      details: {
                        'Tactic': item['Tactic'] ?? '',
                        'Tactic Subtype': item['Tactic Subtype'] ?? '',
                        'Summary': item['Summary'] ?? '',
                        'Email Group': item['Email Group'] ?? '',
                        'Touches': item['Touches'] ?? '',
                      },
                    ),
                    CampaignDetailCard(
                      title: AppStrrings.regionCountryInfo,
                      details: {
                        'Region': item['Region'] ?? '',
                        'Country': item['Country'] ?? '',
                        'Translation Required':
                            item['Translation Required'] ?? '',
                        'Language': item['Language'] ?? '',
                      },
                    ),
                    CampaignDetailCard(
                      title: AppStrrings.additionalCampaignDetails,
                      details: {
                        'Offer Type': item['Offer Type'] ?? '',
                        'Offer Subtype': item['Offer Subtype'] ?? '',
                        'Routing Instructions':
                            item['Routing Instructions'] ?? '',
                        'Product Type': item['Product Type'] ?? '',
                        'Product Subtype': item['Product Subtype'] ?? '',
                        'Product': item['Product'] ?? '',
                        'Primary Sales Channel':
                            item['Primary Sales Channel'] ?? '',
                        'Funnel Type': item['Funnel Type'] ?? '',
                        'Planned Start Date': item['Planned Start Date'] ?? '',
                        'Campaign Summary': item['Campaign Summary'] ?? '',
                        'Website': item['Website'] ?? '',
                        'Event Location': item['Event Location'] ?? '',
                        'Event Start': item['Event Start'] ?? '',
                        'Event End': item['Event End'] ?? '',
                      },
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class CampaignDetailCard extends StatelessWidget {
  const CampaignDetailCard({
    super.key,
    required this.title,
    required this.details,
  });

  final String title;
  final Map<String, String> details;

  @override
  Widget build(final BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(0),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              spacing: 20,
              children: details.entries.map((final entry) {
                return buildResponsiveWidgets(
                  context.screenWidth < 650,
                  Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  Text(entry.value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
