import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/region_location_reponse.dart';
import 'package:campaign_flutter_frontend/core/navigation/routes.gr.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/duplicate_campaigns_bloc/duplicate_camapigns_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/pagination_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

@RoutePage()
class DuplicateCampaignsScreen extends StatefulWidget {
  const DuplicateCampaignsScreen({
    super.key,
    @QueryParam('campaignId') this.campaignId,
  });

  final String? campaignId;

  @override
  State<DuplicateCampaignsScreen> createState() =>
      _DuplicateCampaignsScreenState();
}

class _DuplicateCampaignsScreenState extends State<DuplicateCampaignsScreen> {
  Status selectedStatus = Status.all;
  final Map<dynamic, bool> _selectedOptions = {};
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();

    if (!mounted) return;

    final uri = Uri.base;

    // When using hash routing, the query params are inside the fragment
    String? campaignId;

    if (uri.fragment.isNotEmpty) {
      final fragmentUri = Uri.parse(uri.fragment);
      campaignId = fragmentUri.queryParameters['campaignId'];
    } else {
      campaignId = uri.queryParameters['campaignId'];
    }

    if (campaignId != null) {
      context
          .read<DuplicateCamapignsBloc>()
          .add(FetchDuplicateCampaignsEvent(campaignId: campaignId));
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> campaignStatus = ["Accepted", "In-Review", "Draft", "Rejected"];

  bool get _showStartDate =>
      _selectedOptions[CampaignNameManageLaneOption.startDate.label] ?? true;
  bool get _showEndDate =>
      _selectedOptions[CampaignNameManageLaneOption.endDate.label] ?? true;
  bool get _showRegion =>
      _selectedOptions[CampaignNameManageLaneOption.region.label] ?? true;
  bool get _showEmailGroup =>
      _selectedOptions[CampaignNameManageLaneOption.emailGroup.label] ?? false;

  List<RegionLocationModel> campaignRegion = [];
  CampaignFiltersRequest campaignFiltersRequest = CampaignFiltersRequest();
  List<DateTime?> selectedDates = [];
  String? selectedRegion;
  String? selectedCountry;
  String? selectedPrimaryCampaign;
  String? selectedTopic;
  String? selectedTactic;
  String? selectedTacticSubType;
  CampaignFields? campaignFields;
  int currentPage = 1;
  bool isTacticLevelEditable = false;

  @override
  Widget build(final BuildContext context) {
    return ResponsiveScaffold(
      title: AppStrrings.dashboard,
      showCreateButton: false,
      showBackButton: false,
      child: Column(
        children: [
          if (context.screenWidth < 880) ...[
            const SizedBox(
              height: 16,
            ),
            const SizedBox(
              height: 16,
            ),
          ],
          BlocConsumer<DuplicateCamapignsBloc, DuplicateCamapignsState>(
            listener: (final context, final state) {},
            builder: (final context, final state) {
              if (state is DuplicateCamapignsLoaded) {
                return Expanded(
                  child: Column(
                    children: [
                      Flexible(
                        child: _buildDashboardTable(
                          context.screenWidth,
                          state.campaigns,
                        ),
                      ),
                      PaginationWidget(
                        initialPage: currentPage,
                        totalPages: state.campaigns.length ~/ 10 + 1,
                        onPageChanged: (final page) {
                          setState(() {
                            currentPage = page;
                          });
                          context.read<FetchCampaignBloc>().add(
                                FetchCampaignsEvent(
                                  filtersRequest: CampaignFiltersRequest(
                                    status: selectedStatus.status,
                                    startDate: selectedDates.isNotEmpty
                                        ? selectedDates.first
                                        : null,
                                    endDate: selectedDates.length == 2
                                        ? selectedDates.last
                                        : null,
                                    region: selectedRegion,
                                    country: selectedCountry,
                                    page: currentPage,
                                    primaryCampaign: selectedPrimaryCampaign,
                                    topic: selectedTopic,
                                    tactic: selectedTactic,
                                  ),
                                ),
                              );
                        },
                      ),
                    ],
                  ),
                );
              } else if (state is DuplicateCamapignsError) {
                return Center(
                  child: Text(state.message),
                );
              } else if (state is DuplicateCamapignsLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else {
                return const Center(
                  child: Text(""),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTable(
    final double deviceWidth,
    final List<Campaigns> campaigns,
  ) {
    isTacticLevelEditable =
        campaigns.any((final c) => c.status?.toLowerCase() == "accepted");
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (final context, final constraints) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                Flexible(
                  fit: FlexFit.loose,
                  child: Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      primary: true,
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth > 700
                              ? constraints.maxWidth
                              : 700, // Ensures table spreads properly
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Table(
                              border: const TableBorder(
                                verticalInside: BorderSide.none,
                              ),
                              defaultVerticalAlignment:
                                  TableCellVerticalAlignment.middle,
                              columnWidths: buildColumnWidths(
                                selectedStatus: Status.approved,
                              ),
                              children: [_buildTableHeader()],
                            ),
                            Flexible(
                              fit: FlexFit.loose,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: DecoratedBox(
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      left: BorderSide(
                                        color: Color.fromRGBO(223, 223, 223, 1),
                                      ),
                                      right: BorderSide(
                                        color: Color.fromRGBO(223, 223, 223, 1),
                                      ),
                                      bottom: BorderSide(
                                        color: Color.fromRGBO(223, 223, 223, 1),
                                      ),
                                    ),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: campaigns.isEmpty
                                      ? Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        'No campaigns Found',
                                      ),
                                    ),
                                  )
                                      : Table(
                                    border: const TableBorder(
                                      verticalInside: BorderSide.none,
                                    ),
                                    defaultVerticalAlignment:
                                        TableCellVerticalAlignment.middle,
                                    columnWidths: buildColumnWidths(
                                      selectedStatus: Status.approved,
                                    ),
                                    children: [
                                        ...(campaigns).map(_buildTableRow),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  TableRow _buildTableHeader() {
    return TableRow(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(245, 245, 245, 1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        border: Border.all(color: const Color.fromRGBO(223, 223, 223, 1)),
      ),
      children: [
        _buildTableCell(AppStrrings.campaignName, isHeader: true),
        if (selectedStatus == Status.approved)
          _buildTableCell(AppStrrings.campaignId, isHeader: true),
        if (_showRegion) _buildTableCell(AppStrrings.region, isHeader: true),
        if (_showEmailGroup)
          _buildTableCell(AppStrrings.emailGroup, isHeader: true),
        if (_showStartDate)
          _buildTableCell(AppStrrings.startDate, isHeader: true),
        if (_showEndDate) _buildTableCell(AppStrrings.endDate, isHeader: true),
        _buildTableCell(AppStrrings.status, isHeader: true),
        _buildTableCell(AppStrrings.action, isHeader: true),
      ],
    );
  }

  TableRow _buildTableRow(final Campaigns campaign) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      children: [
        _buildTableCell(campaign.campaignName ?? "", isPrimaryProgram: true),
        if (selectedStatus == Status.approved)
          _buildTableCell(campaign.campaignEloquaId ?? "-"),
        if (_showRegion) _buildTableCell(campaign.location?.region ?? "-"),
        if (_showEmailGroup) _buildTableCell(campaign.emailGroup ?? ""),
        if (_showStartDate)
          _buildTableCell(
            campaign.plannedStartDate == null ||
                    campaign.plannedStartDate == "-"
                ? "-"
                : DateFormat('yyyy-MM-dd')
                    .format(DateTime.parse(campaign.plannedStartDate!)),
          ),
        if (_showEndDate)
          _buildTableCell(
            campaign.campaignEndDate == null || campaign.campaignEndDate == "-"
                ? "-"
                : DateFormat('yyyy-MM-dd').format(
                    DateTime.parse(campaign.campaignEndDate!),
                  ),
          ),
        _buildStatusColumn(campaign.status ?? ""),
        _buildActionColumn(
          campaign.campaignId,
          campaign.status,
          campaign.draftId,
          campaign.parentProgram,
          campaign.tacticSubType,
        ),
      ],
    );
  }

  Widget _buildTableCell(
    final String text, {
    final bool isHeader = false,
    final bool isPrimaryProgram = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        text,
        style: TextStyle(
          fontWeight:
              isHeader || isPrimaryProgram ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionColumn(
    final String? campaignId,
    final String? status,
    final String? draftId,
    final String? parentProgram,
    final String? tacticSubType,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: GestureDetector(
            onTap: () async {
              await AutoRouter.of(context).push(
                CampaignDetailRoute(
                  isEditable: true,
                  isTacticLevelEditable: isTacticLevelEditable,
                  parentProgram: parentProgram,
                  status: status,
                  tacticSubType: tacticSubType,
                  campaignId: campaignId,
                  draftId: draftId,
                  isDuplicateCampaign: true,
                ),
              );
            },
            child: SvgPicture.asset(
              AssetsPaths.actionEyeIcon,
            ),
          ),
        ),
      ],
    );
  }

  Map<int, TableColumnWidth> buildColumnWidths({
    required final Status selectedStatus,
    final Map<int, TableColumnWidth>? overrides,
  }) {
    final defaultWidths = <int, TableColumnWidth>{
      0: FlexColumnWidth(
        selectedStatus == Status.approved ? 1 : 1.2,
      ),
      1: const FlexColumnWidth(0.4),
      2: const FlexColumnWidth(0.5),
      3: const FlexColumnWidth(0.5),
      4: const FlexColumnWidth(0.4),
      5: const FixedColumnWidth(130),
      6: const FixedColumnWidth(130),
      7: const FixedColumnWidth(100),
    };

    // Merge overrides
    if (overrides != null) {
      defaultWidths.addAll(overrides);
    }

    return defaultWidths;
  }

  String headingFromStatus(final Status status) {
    if (status.status == "accepted") return AppStrrings.approvedCampaigns;
    if (status.status == "in-review") return AppStrrings.inReviewCampaigns;
    if (status.status == "draft") return AppStrrings.draftCampaigns;
    if (status.status == "rejected") return AppStrrings.rejectedCampaigns;
    return AppStrrings.campaigns;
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

Widget _buildStatusColumn(final String status) {
  return Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      decoration: getDecoration(status),
      child: Text(
        Status.values
            .firstWhere(
              (final e) => e.status == status,
              orElse: () => Status.draft,
            )
            .title,
        style: TextStyle(color: getTextColor(status)),
        textAlign: TextAlign.center,
      ),
    ),
  );
}
