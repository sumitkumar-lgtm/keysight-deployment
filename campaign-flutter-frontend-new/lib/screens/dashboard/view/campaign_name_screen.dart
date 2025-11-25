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
class CampaignNameScreen extends StatefulWidget {
  const CampaignNameScreen({
    super.key,
    @QueryParam('parentProgram') this.parentProgram,
    @PathParam('status') this.status,
    @QueryParam('tacticSubType') this.tacticSubType,
  });

  final String? parentProgram;
  final String? status;
  final String? tacticSubType;

  @override
  State<CampaignNameScreen> createState() => _CampaignNameScreenState();
}

class _CampaignNameScreenState extends State<CampaignNameScreen> {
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
                filtersRequest: CampaignFiltersRequest(
                  status: selectedStatus.status,
                  parentProgram: widget.parentProgram,
                  tacticSubType: widget.tacticSubType,
                  page: currentPage,
                  startDate:
                      selectedDates.isNotEmpty ? selectedDates.first : null,
                  endDate:
                      selectedDates.length == 2 ? selectedDates.last : null,
                  region: selectedRegion,
                  country: selectedCountry,
                  primaryCampaign: selectedPrimaryCampaign,
                  topic: selectedTopic,
                  tactic: selectedTactic,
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
    final savedString =
        await secureStorage.read(key: 'campaign_name_screen_lanes');
    final savedMap = savedString?.split(',') ?? [];

    if (savedMap.isNotEmpty) {
      setState(() {
        for (final option in CampaignNameManageLaneOption.values) {
          _selectedOptions[option.label] = savedMap.contains(option.label);
        }
      });
    } else {
      _selectedOptions = {
        CampaignNameManageLaneOption.region.label: true,
        CampaignNameManageLaneOption.emailGroup.label: false,
        CampaignNameManageLaneOption.startDate.label: true,
        CampaignNameManageLaneOption.endDate.label: true,
      };
    }

    final startDateStr = await secureStorage.read(key: 'dashboard_start_date');
    final endDateStr = await secureStorage.read(key: 'dashboard_end_date');
    final region = await secureStorage.read(key: 'region_filter');
    final country = await secureStorage.read(key: 'country_filter');
    final primaryCampaign =
        await secureStorage.read(key: 'primary_campaign_filter');
    final topic = await secureStorage.read(key: 'topic_filter');
    final tactic = await secureStorage.read(key: 'tactic_filter');
    final tacticSubType =
        await secureStorage.read(key: 'tactic_sub_type_filter');

    setState(() {
      selectedDates = [
        if (startDateStr != null) DateTime.tryParse(startDateStr),
        if (endDateStr != null) DateTime.tryParse(endDateStr),
      ].whereType<DateTime?>().toList();
    });

    selectedRegion = region;
    selectedCountry = country;
    selectedPrimaryCampaign = primaryCampaign;
    selectedTopic = topic;
    selectedTactic = tactic;
    selectedTacticSubType = tacticSubType;
  }

  Future<void> _saveLanePreferences() async {
    final selected = _selectedOptions.entries
        .where((final entry) => entry.value)
        .map((final entry) => entry.key.toString())
        .join(',');

    await secureStorage.write(
      key: 'campaign_name_screen_lanes',
      value: selected,
    );

    if (selectedDates.isNotEmpty) {
      await secureStorage.write(
        key: 'dashboard_start_date',
        value: selectedDates.first?.toIso8601String(),
      );
      if (selectedDates.length > 1) {
        await secureStorage.write(
          key: 'dashboard_end_date',
          value: selectedDates.last?.toIso8601String(),
        );
      }
    }

    await secureStorage.write(
      key: 'region_filter',
      value: selectedRegion,
    );

    await secureStorage.write(
      key: 'country_filter',
      value: selectedCountry,
    );

    await secureStorage.write(
      key: 'primary_campaign_filter',
      value: selectedPrimaryCampaign,
    );

    await secureStorage.write(
      key: 'topic_filter',
      value: selectedTopic,
    );

    await secureStorage.write(
      key: 'tactic_filter',
      value: selectedTactic,
    );

    await secureStorage.write(
      key: 'tactic_sub_type_filter',
      value: selectedTacticSubType,
    );
  }

  final List<CampaignNameManageLaneOption> _options =
      CampaignNameManageLaneOption.values;

  Future<void> _handleToggle(final dynamic key) async {
    setState(() {
      _selectedOptions[key] = !(_selectedOptions[key] ?? false);
    });
    await _saveLanePreferences();
  }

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

  final AppRepository _appRepository = getIt.get<AppRepository>();

  @override
  Widget build(final BuildContext context) {
    final User? user = getIt.get<UserProvider>().user;

    return ResponsiveScaffold(
      title: "Dashboard",
      showCreateButton: true,
      showBackButton: true,
      onTapBack: () async {
        await AutoRouter.of(context).popAndPush(
          TacticRoute(
            parentProgram: widget.parentProgram,
          ),
        );
      },
      buttonTitle: "Add New Campaign",
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: () async {
        await AutoRouter.of(context).push(
          CreateCampaignRoute(),
        );
      },
      // secondaryButtonWidget: FilterButtonWidget(
      //   selectedCountry: selectedCountry,
      //   selectedRegion: selectedRegion,
      //   selectedDates: selectedDates,
      //   selectedPrimaryCampaign: selectedPrimaryCampaign,
      //   selectedTopic: selectedTopic,
      //   countries: campaignRegion,
      //   campaignFields: campaignFields,
      //   status: selectedStatus.status,
      //   selectedTactic: selectedTactic,
      //   selectedTacticSubType: selectedTacticSubType,
      //   onTap: (campaignFiltersRequest) async {
      //     setState(() {
      //       selectedDates = [
      //         if (campaignFiltersRequest.startDate != null)
      //           campaignFiltersRequest.startDate,
      //         if (campaignFiltersRequest.endDate != null)
      //           campaignFiltersRequest.endDate
      //       ];
      //       selectedRegion = campaignFiltersRequest.region;
      //       selectedCountry = campaignFiltersRequest.country;
      //       selectedPrimaryCampaign = campaignFiltersRequest.primaryCampaign;
      //       selectedTopic = campaignFiltersRequest.topic;
      //       selectedTactic = campaignFiltersRequest.tactic;
      //       selectedTacticSubType = campaignFiltersRequest.tacticSubType;
      //     });

      //     context.read<FetchCampaignBloc>().add(FetchCampaignsEvent(
      //             filtersRequest: campaignFiltersRequest.copyWith(
      //           parentProgram: widget.parentProgram,
      //           status: widget.status,
      //           tactic: selectedTactic,
      //           tacticSubType: widget.tacticSubType,
      //           page: currentPage,
      //           primaryCampaign: selectedPrimaryCampaign,
      //           topic: selectedTopic,
      //         )));

      //     await _saveLanePreferences();
      //   },
      // ),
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
                      filtersRequest: CampaignFiltersRequest(
                        status: selectedStatus.status,
                        parentProgram: widget.parentProgram,
                        startDate: selectedDates.isNotEmpty
                            ? selectedDates.first
                            : null,
                        endDate: selectedDates.length == 2
                            ? selectedDates.last
                            : null,
                        region: selectedRegion,
                        country: selectedCountry,
                        primaryCampaign: selectedPrimaryCampaign,
                        topic: selectedTopic,
                        tactic: selectedTactic,
                        tacticSubType: selectedTacticSubType,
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
                // FilterButtonWidget(
                //   selectedCountry: selectedCountry,
                //   selectedRegion: selectedRegion,
                //   selectedDates: selectedDates,
                //   selectedPrimaryCampaign: selectedPrimaryCampaign,
                //   selectedTopic: selectedTopic,
                //   countries: campaignRegion,
                //   campaignFields: campaignFields,
                //   status: selectedStatus.status,
                //   selectedTactic: selectedTactic,
                //   selectedTacticSubType: selectedTacticSubType,
                //   onTap: (campaignFiltersRequest) async {
                //     setState(() {
                //       selectedDates = [
                //         if (campaignFiltersRequest.startDate != null)
                //           campaignFiltersRequest.startDate,
                //         if (campaignFiltersRequest.endDate != null)
                //           campaignFiltersRequest.endDate
                //       ];
                //       selectedRegion = campaignFiltersRequest.region;
                //       selectedCountry = campaignFiltersRequest.country;
                //       selectedPrimaryCampaign =
                //           campaignFiltersRequest.primaryCampaign;
                //       selectedTopic = campaignFiltersRequest.topic;
                //       selectedTactic = campaignFiltersRequest.tactic;
                //       selectedTacticSubType =
                //           campaignFiltersRequest.tacticSubType;
                //     });

                //     context.read<FetchCampaignBloc>().add(FetchCampaignsEvent(
                //             filtersRequest: campaignFiltersRequest.copyWith(
                //           parentProgram: widget.parentProgram,
                //           status: widget.status,
                //           tactic: selectedTactic,
                //           tacticSubType: widget.tacticSubType,
                //           page: currentPage,
                //           primaryCampaign: selectedPrimaryCampaign,
                //           topic: selectedTopic,
                //         )));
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
                                filtersRequest: CampaignFiltersRequest(
                                  status: selectedStatus.status,
                                  parentProgram: widget.parentProgram,
                                  startDate: selectedDates.isNotEmpty
                                      ? selectedDates.first
                                      : null,
                                  endDate: selectedDates.length == 2
                                      ? selectedDates.last
                                      : null,
                                  region: selectedRegion,
                                  country: selectedCountry,
                                  primaryCampaign: selectedPrimaryCampaign,
                                  topic: selectedTopic,
                                  tactic: selectedTactic,
                                  tacticSubType: selectedTacticSubType,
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
            listener: (final context, final state) {
              if (state is CampaignFieldsLoaded) {
                setState(() {
                  campaignFields = state.campaignFields;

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
                if (state is CampaignsNameLoaded) {
                  return Expanded(
                    child: Column(
                      children: [
                        Flexible(
                          child: _buildDashboardTable(
                            context.screenWidth,
                            state.response!.campaigns,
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
                                    filtersRequest: CampaignFiltersRequest(
                                      parentProgram: widget.parentProgram,
                                      tacticSubType: widget.tacticSubType,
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

  Widget _buildDashboardTable(
      final double deviceWidth, final List<Campaigns> campaigns) {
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
                SizedBox(
                  width: kIsWeb ? constraints.maxWidth : 500,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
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
                                    filtersRequest: CampaignFiltersRequest(
                                      status: selectedStatus.status,
                                      parentProgram: widget.parentProgram,
                                      tacticSubType: widget.tacticSubType,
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

                            await _saveLanePreferences();

                            await _appRepository
                                .saveStatus(selectedStatus.status);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      CustomPopupMenu(
                        options: _options,
                        selectedMap: _selectedOptions,
                        onOptionsConfirmed: _handleToggle,
                        title: AppStrrings.manageLanesView,
                        prefsKey: "campaign_name_screen_lanes",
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
                          maxWidth: constraints.maxWidth > 1000
                              ? constraints.maxWidth
                              : 1000, // Ensures table spreads properly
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
                              columnWidths: selectedStatus == Status.approved
                                  ? {
                                      0: const FlexColumnWidth(1),
                                      1: const FlexColumnWidth(0.4),
                                      2: const FlexColumnWidth(0.5),
                                      3: const FlexColumnWidth(0.5),
                                      4: const FlexColumnWidth(0.4),
                                      5: const FixedColumnWidth(130),
                                      6: const FixedColumnWidth(130),
                                      7: const FixedColumnWidth(100),
                                    }
                                  : {
                                      0: const FlexColumnWidth(1.2),
                                      1: const FlexColumnWidth(0.4),
                                      2: const FlexColumnWidth(0.5),
                                      3: const FlexColumnWidth(0.5),
                                      4: const FlexColumnWidth(0.4),
                                      5: const FixedColumnWidth(130),
                                      6: const FixedColumnWidth(130),
                                      7: const FixedColumnWidth(100),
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
                                    columnWidths:
                                        selectedStatus == Status.approved
                                            ? {
                                                0: const FlexColumnWidth(1),
                                                1: const FlexColumnWidth(0.4),
                                                2: const FlexColumnWidth(0.5),
                                                3: const FlexColumnWidth(0.5),
                                                4: const FlexColumnWidth(0.4),
                                                5: const FixedColumnWidth(130),
                                                6: const FixedColumnWidth(130),
                                                7: const FixedColumnWidth(100),
                                              }
                                            : {
                                                0: const FlexColumnWidth(1.2),
                                                1: const FlexColumnWidth(0.4),
                                                2: const FlexColumnWidth(0.5),
                                                3: const FlexColumnWidth(0.5),
                                                4: const FlexColumnWidth(0.4),
                                                5: const FixedColumnWidth(130),
                                                6: const FixedColumnWidth(130),
                                                7: const FixedColumnWidth(100),
                                              },
                                    children: [
                                      if (campaigns.isEmpty)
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
                                            _buildTableCell(
                                              AppStrrings.noCampaignsFound,
                                            ),
                                            _buildTableCell(""),
                                            _buildTableCell(""),
                                          ],
                                        )
                                      else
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
        if (_showRegion) _buildTableCell(campaign.region ?? "-"),
        if (_showEmailGroup) _buildTableCell(campaign.emailGroup ?? ""),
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
        _buildStatusColumn(campaign.status ?? ""),
        _buildActionColumn(
          campaign.campaignId,
          campaign.status,
          campaign.draftId,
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
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: GestureDetector(
            onTap: () async {
              if (status == "draft") {
                await AutoRouter.of(context).push(
                  AdditionalDetailsRoute(
                    draftId: draftId!,
                  ),
                );
              }
              // else if (status == "rejected") {
              //   AutoRouter.of(context).push(
              //     UnapprovedCampaignDetailRoute(
              //         status: status,
              //         campaignId: campaignId,
              //         parentProgram: widget.parentProgram,
              //         tacticSubType: widget.tacticSubType,
              //         draftId: draftId),
              //   );
              // }
              else {
                await AutoRouter.of(context).push(
                  CampaignDetailRoute(
                    isEditable: true,
                    isTacticLevelEditable: isTacticLevelEditable,
                    parentProgram: widget.parentProgram,
                    status: status,
                    tacticSubType: widget.tacticSubType,
                    campaignId: campaignId,
                    draftId: draftId,
                  ),
                );
              }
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
            .firstWhere((final e) => e.status == status,
                orElse: () => Status.draft)
            .title,
        style: TextStyle(color: getTextColor(status)),
        textAlign: TextAlign.center,
      ),
    ),
  );
}
