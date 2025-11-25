import 'package:auto_route/auto_route.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/app_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/region_location_reponse.dart';
import 'package:campaign_flutter_frontend/core/models/users/get_users_response.dart';
import 'package:campaign_flutter_frontend/core/navigation/routes.gr.dart';
import 'package:campaign_flutter_frontend/core/providers/user_provider.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/export_campaign_bloc/export_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/dashboard/bloc/fetch_campaign_bloc/fetch_campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/custom_manage_lanes_popup.dart';
import 'package:campaign_flutter_frontend/screens/widgets/pagination_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

@RoutePage()
class TacticScreen extends StatefulWidget {
  const TacticScreen({
    super.key,
    @QueryParam('parentProgram') this.parentProgram,
    @PathParam('status') this.status,
  });

  final String? parentProgram;
  final String? status;

  @override
  State<TacticScreen> createState() => _TacticScreenState();
}

class _TacticScreenState extends State<TacticScreen> {
  Status selectedStatus = Status.all;
  Map<dynamic, bool> _selectedOptions = {};
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    selectedStatus = getStatus(widget.status);
    loadLanes();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<String> campaignStatus = ["Accepted", "In-Review", "Draft", "Rejected"];

  Future<void> getInitialDetails() async {
    selectedStatus = getStatus(await _appRepository.readStatus());
  }

  void loadLanes() async {
    await _loadLanePreferences().then((final _) async {
      await getInitialDetails().then((final _) {
        if (!mounted) return;

        context.read<FetchCampaignBloc>().add(
              FetchCampaignsEvent(
                filtersRequest: campaignFiltersRequest.copyWith(
                  parentProgram: widget.parentProgram,
                  page: currentPage,
                ),
              ),
            );
        final campaignBloc = context.read<CampaignBloc>();
        // Future.delayed(const Duration(milliseconds: 1000), () {
        campaignBloc.add(LoadCampaignFields());
        // });
      });
    });
  }

  Future<void> _loadLanePreferences() async {
    final savedString = await secureStorage.read(key: 'tactic_screen_lanes');
    final savedMap = savedString?.split(',') ?? [];

    // Set lane visibility based on saved preferences
    if (savedMap.isNotEmpty) {
      setState(() {
        for (final option in TacticManageLaneOption.values) {
          _selectedOptions[option.label] = savedMap.contains(option.label);
        }
      });
    } else {
      _selectedOptions = {
        TacticManageLaneOption.startDate.label: true,
        TacticManageLaneOption.endDate.label: true,
      };
    }

    final startDateStr = await secureStorage.read(key: 'dashboard_start_date');
    final endDateStr = await secureStorage.read(key: 'dashboard_end_date');

    // Build filters request object directly instead of setting individual state variables
    campaignFiltersRequest = CampaignFiltersRequest(
      status: await secureStorage.read(key: 'status'),
      startDate: startDateStr != null ? DateTime.tryParse(startDateStr) : null,
      endDate: endDateStr != null ? DateTime.tryParse(endDateStr) : null,
      region: await secureStorage.read(key: 'region_filter'),
      country: await secureStorage.read(key: 'country_filter'),
      primaryCampaign: await secureStorage.read(key: 'primary_campaign_filter'),
      topic: await secureStorage.read(key: 'topic_filter'),
      tactic: await secureStorage.read(key: 'tactic_filter'),
    );

    setState(() {});
  }

  Future<void> _saveLanePreferences() async {
    final selected = _selectedOptions.entries
        .where((final entry) => entry.value)
        .map((final entry) => entry.key.toString())
        .toList();

    // Save selected lanes
    await secureStorage.write(
      key: 'tactic_screen_lanes',
      value: selected.join(','),
    );

    // Save start date if available
    if (campaignFiltersRequest.startDate != null) {
      await secureStorage.write(
        key: 'dashboard_start_date',
        value: campaignFiltersRequest.startDate!.toIso8601String(),
      );
    }

    // Save end date if available
    if (campaignFiltersRequest.endDate != null) {
      await secureStorage.write(
        key: 'dashboard_end_date',
        value: campaignFiltersRequest.endDate!.toIso8601String(),
      );
    }

    await secureStorage.write(key: 'status', value: selectedStatus.status);

    // Save filters
    await secureStorage.write(
      key: 'region_filter',
      value: campaignFiltersRequest.region,
    );
    await secureStorage.write(
      key: 'country_filter',
      value: campaignFiltersRequest.country,
    );
    await secureStorage.write(
      key: 'primary_campaign_filter',
      value: campaignFiltersRequest.primaryCampaign,
    );
    await secureStorage.write(
      key: 'topic_filter',
      value: campaignFiltersRequest.topic,
    );
    await secureStorage.write(
      key: 'tactic_filter',
      value: campaignFiltersRequest.tactic,
    );
  }

  final List<TacticManageLaneOption> _options = TacticManageLaneOption.values;

  Future<void> _handleToggle(final dynamic key) async {
    setState(() {
      _selectedOptions[key] = !(_selectedOptions[key] ?? false);
    });
    await _saveLanePreferences();
  }

  bool get _showStartDate =>
      _selectedOptions[TacticManageLaneOption.startDate.label] ?? true;
  bool get _showEndDate =>
      _selectedOptions[TacticManageLaneOption.endDate.label] ?? true;

  List<RegionLocationModel> campaignRegion = [];
  CampaignFiltersRequest campaignFiltersRequest = CampaignFiltersRequest();
  CampaignFields? campaignFields;
  int currentPage = 1;

  final AppRepository _appRepository = getIt.get<AppRepository>();

  @override
  Widget build(final BuildContext context) {
    final User? user = getIt.get<UserProvider>().user;

    return ResponsiveScaffold(
      title: AppStrrings.dashboard,
      showCreateButton: true,
      showBackButton: true,
      onTapBack: () async {
        await AutoRouter.of(context).popAndPush(
          const DashboardRoute(),
        );
      },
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
        if (user?.role == UserRole.admin.role || user?.isExportEnabled == true)
          BuildIconButton(
            text: AppStrrings.exportBy,
            icon: Icons.file_upload_outlined,
            bgColor: Colors.black,
            textColor: Colors.white,
            onPressed: () {
              context.read<ExportCampaignBloc>().add(
                    ExportCampaignsEvent(
                      filtersRequest: campaignFiltersRequest.copyWith(
                        parentProgram: widget.parentProgram,
                      ),
                    ),
                  );
            },
          ),
      ],
      child: Column(
        children: [
          if (context.screenWidth < 880) ...[
            const SizedBox(
              height: 16,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.max,
              children: [
                //keep for ref until phase 2
                // FilterButtonWidget(
                //   selectedCountry: campaignFiltersRequest.country,
                //   selectedRegion: campaignFiltersRequest.region,
                //   selectedDates: [
                //     campaignFiltersRequest.startDate,
                //     campaignFiltersRequest.endDate,
                //   ].whereType<DateTime>().toList(),
                //   selectedPrimaryCampaign:
                //       campaignFiltersRequest.primaryCampaign,
                //   selectedTopic: campaignFiltersRequest.topic,
                //   selectedTactic: campaignFiltersRequest.tactic,
                //   selectedTacticSubType: campaignFiltersRequest.tacticSubType,
                //   countries: campaignRegion,
                //   campaignFields: campaignFields,
                //   status: selectedStatus.status,
                //   onTap: (newFilters) async {
                //     setState(() {
                //       campaignFiltersRequest = newFilters;
                //     });

                //     context.read<FetchCampaignBloc>().add(
                //           FetchCampaignsEvent(
                //             filtersRequest: campaignFiltersRequest.copyWith(
                //                 parentProgram: widget.parentProgram,
                //                 page: currentPage),
                //           ),
                //         );

                //     await _saveLanePreferences();
                //   },
                // ),
                if (user?.role == UserRole.admin.role ||
                    user?.isExportEnabled == true)
                  Align(
                    alignment: Alignment.centerRight,
                    child: BuildIconButton(
                      text: AppStrrings.exportBy,
                      icon: Icons.file_upload_outlined,
                      bgColor: Colors.black,
                      textColor: Colors.white,
                      onPressed: () {
                        context.read<ExportCampaignBloc>().add(
                              ExportCampaignsEvent(
                                filtersRequest: campaignFiltersRequest.copyWith(
                                  parentProgram: widget.parentProgram,
                                ),
                              ),
                            );
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
          ],
          BlocListener<CampaignBloc, CampaignState>(
            listener: (final context, final state1) {
              if (state1 is CampaignFieldsLoaded) {
                setState(() {
                  campaignFields = state1.campaignFields;

                  final regionData = RegionLocationResponse.fromJson(
                    campaignFields?.campaignRegion?.values ?? {},
                  );

                  campaignRegion = regionData.groups;
                });
              }
            },
            child: BlocConsumer<FetchCampaignBloc, FetchCampaignState>(
              listener: (final context, final state) {},
              builder: (final context, final state) {
                if (state is TacticsLoaded) {
                  return Expanded(
                    child: Column(
                      children: [
                        Flexible(
                          child: _buildDashboardTable(
                            context.screenWidth,
                            state.response!,
                          ),
                        ),
                        PaginationWidget(
                          initialPage: currentPage,
                          totalPages: state.response!.totalPages,
                          onPageChanged: (final page) {
                            setState(() {
                              currentPage = page;
                            });
                            context.read<FetchCampaignBloc>().add(
                                  FetchCampaignsEvent(
                                    filtersRequest:
                                        campaignFiltersRequest.copyWith(
                                      parentProgram: widget.parentProgram,
                                      page: currentPage,
                                    ),
                                  ),
                                );
                          },
                        ),
                      ],
                    ),
                  );
                } else if (state is FetchCampaignErr) {
                  return Center(
                    child: Text(state.error),
                  );
                } else if (state is FetchCampaignLoading ||
                    state is FetchCampaignStateInitial) {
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

  Widget _buildDashboardTable(
    final double deviceWidth,
    final CampaignListResponse campaignListResponse,
  ) {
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
                SizedBox(
                  width: kIsWeb ? constraints.maxWidth : 500,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          headingFromStatus(selectedStatus),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: PrimaryDropdown(
                          isSearchable: false,
                          value: selectedStatus.title,
                          items:
                              Status.values.map((final e) => e.title).toList(),
                          onChanged: (final newStatus) async {
                            setState(() {
                              selectedStatus =
                                  getStatus(newStatus?.toLowerCase());
                            });

                            FocusScope.of(context).requestFocus(FocusNode());

                            context.read<FetchCampaignBloc>().add(
                                  FetchCampaignsEvent(
                                    filtersRequest:
                                        campaignFiltersRequest.copyWith(
                                      status: selectedStatus.status,
                                      parentProgram: widget.parentProgram,
                                      page: currentPage,
                                    ),
                                  ),
                                );

                            await _saveLanePreferences();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      CustomPopupMenu(
                        options: _options,
                        selectedMap: _selectedOptions,
                        onOptionsConfirmed: _handleToggle,
                        title: AppStrrings.manageLanesView,
                        prefsKey: "tactic_screen_lanes",
                      ),
                    ],
                  ),
                ),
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
                              columnWidths: const {
                                0: FlexColumnWidth(1),
                                1: FlexColumnWidth(1.5),
                                2: FlexColumnWidth(1),
                                3: FixedColumnWidth(120),
                                4: FixedColumnWidth(120),
                                5: FixedColumnWidth(120),
                                6: FixedColumnWidth(100),
                              },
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
                                    ),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(8),
                                      bottomRight: Radius.circular(8),
                                    ),
                                  ),
                                  child: Table(
                                    border: const TableBorder(
                                      verticalInside: BorderSide.none,
                                    ),
                                    defaultVerticalAlignment:
                                        TableCellVerticalAlignment.middle,
                                    columnWidths: const {
                                      0: FlexColumnWidth(1),
                                      1: FlexColumnWidth(1.5),
                                      2: FlexColumnWidth(1),
                                      3: FixedColumnWidth(120),
                                      4: FixedColumnWidth(120),
                                      5: FixedColumnWidth(120),
                                      6: FixedColumnWidth(100),
                                    },
                                    children: campaignListResponse
                                            .campaigns.isEmpty
                                        ? [
                                            TableRow(
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                    color: Colors.grey.shade300,
                                                  ),
                                                ),
                                              ),
                                              children: [
                                                _buildTableCell(""),
                                                _buildTableCell(""),
                                                _buildTableCell(
                                                  AppStrrings.noCampaignsFound,
                                                ),
                                                _buildTableCell(""),
                                                _buildTableCell(""),
                                                _buildTableCell(""),
                                                _buildTableCell(""),
                                              ],
                                            ),
                                          ]
                                        : campaignListResponse.campaigns
                                            .map(_buildTableRow)
                                            .toList(),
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
        _buildTableCell(AppStrrings.tactic, isHeader: true),
        _buildTableCell(AppStrrings.subTactic, isHeader: true),
        if (_showStartDate)
          _buildTableCell(AppStrrings.startDate, isHeader: true),
        if (_showEndDate) _buildTableCell(AppStrrings.endDate, isHeader: true),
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
        _buildTableCell(campaign.tactic ?? "", isPrimaryProgram: true),
        _buildTableCell(campaign.tacticSubType ?? ""),
        if (_showStartDate)
          _buildTableCell(
            campaign.startDate == null || campaign.startDate == "-"
                ? "-"
                : DateFormat('yyyy-MM-dd')
                    .format(DateTime.parse(campaign.startDate!)),
          ),
        if (_showEndDate)
          _buildTableCell(
            campaign.endDate == null || campaign.endDate == "-"
                ? "-"
                : DateFormat('yyyy-MM-dd').format(
                    DateTime.parse(campaign.endDate!),
                  ),
          ),
        _buildActionColumn(campaign.tacticSubType),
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

  Widget _buildActionColumn(final String? tacticSubType) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: GestureDetector(
            onTap: () async {
              await AutoRouter.of(context).push(
                CampaignNameRoute(
                  parentProgram: widget.parentProgram,
                  // status: widget.status,
                  tacticSubType: tacticSubType,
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

  String headingFromStatus(final Status status) {
    if (status.status == "accepted") return AppStrrings.approvedTactics;
    if (status.status == "in-review") return AppStrrings.inReviewTactics;
    if (status.status == "draft") return AppStrrings.draftTactics;
    if (status.status == "rejected") return AppStrrings.rejectedTactics;
    return AppStrrings.tacticSubtactic;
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
