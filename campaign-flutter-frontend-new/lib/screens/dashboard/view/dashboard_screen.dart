import 'dart:async';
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
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/custom_manage_lanes_popup.dart';
import 'package:campaign_flutter_frontend/screens/widgets/filter_button_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/pagination_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:campaign_flutter_frontend/screens/widgets/search_input_formatter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Status selectedStatus = Status.all;
  Map<dynamic, bool> _selectedOptions = {};
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  String? lastSyncTime;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLane();

    delay();
  }

  void loadLane() async {
    await _loadLanePreferences().then((final _) async {
      await getInitialDetails().then((final _) {
        if (!mounted) return;
        context.read<FetchCampaignBloc>().add(
              FetchCampaignsEvent(
                filtersRequest:
                    campaignFiltersRequest.copyWith(page: currentPage),
              ),
            );

        final campaignBloc = context.read<CampaignBloc>();
        Future.delayed(const Duration(milliseconds: 600), () {
          campaignBloc.add(LoadCampaignFields());
        });
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void delay() {
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Timer? _debounce;

  Future<void> getInitialDetails() async {
    selectedStatus = getStatus(await _appRepository.readStatus());
  }

  Future<void> _loadLanePreferences() async {
    final savedString = await secureStorage.read(key: 'dashboard_lanes');
    final savedMap = savedString?.split(',') ?? [];

    if (savedMap.isNotEmpty) {
      setState(() {
        for (final option in DashboardManageLaneOption.values) {
          _selectedOptions[option.label] = savedMap.contains(option.label);
        }
      });
    } else {
      _selectedOptions = {
        DashboardManageLaneOption.primaryCampaign.label: true,
        DashboardManageLaneOption.topic.label: true,
        DashboardManageLaneOption.startDate.label: true,
        DashboardManageLaneOption.endDate.label: true,
      };
    }

    final startDateStr = await secureStorage.read(key: 'dashboard_start_date');
    final endDateStr = await secureStorage.read(key: 'dashboard_end_date');

    campaignFiltersRequest = CampaignFiltersRequest(
      status: await secureStorage.read(key: 'status'),
      startDate: startDateStr != null ? DateTime.tryParse(startDateStr) : null,
      endDate: endDateStr != null ? DateTime.tryParse(endDateStr) : null,
      region: await secureStorage.read(key: 'region_filter'),
      country: await secureStorage.read(key: 'country_filter'),
      primaryCampaign: await secureStorage.read(key: 'primary_campaign_filter'),
      topic: await secureStorage.read(key: 'topic_filter'),
      tactic: await secureStorage.read(key: 'tactic_filter'),
      tacticSubType: await secureStorage.read(key: 'tactic_sub_type_filter'),
    );

    setState(() {});
  }

  Future<void> _saveLanePreferences() async {
    final selected = _selectedOptions.entries
        .where((final entry) => entry.value)
        .map((final entry) => entry.key.toString())
        .toList();

    await secureStorage.write(
      key: 'dashboard_lanes',
      value: selected.join(','),
    );

    if (campaignFiltersRequest.startDate != null) {
      await secureStorage.write(
        key: 'dashboard_start_date',
        value: campaignFiltersRequest.startDate!.toIso8601String(),
      );
    }

    if (campaignFiltersRequest.endDate != null) {
      await secureStorage.write(
        key: 'dashboard_end_date',
        value: campaignFiltersRequest.endDate!.toIso8601String(),
      );
    }

    await secureStorage.write(key: 'status', value: selectedStatus.status);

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
    await secureStorage.write(
      key: 'tactic_sub_type_filter',
      value: campaignFiltersRequest.tacticSubType,
    );
  }

  List<String> campaignStatus = ["Accepted", "In-Review", "Draft", "Rejected"];

  final List<dynamic> _options = DashboardManageLaneOption.values;

  Future<void> _handleToggle(final dynamic key) async {
    setState(() {
      _selectedOptions[key] = !(_selectedOptions[key] ?? false);
    });
    await _saveLanePreferences(); // Save updated selection
  }

  bool get _showTopic =>
      _selectedOptions[DashboardManageLaneOption.topic.label] ?? true;
  bool get _showStartDate =>
      _selectedOptions[DashboardManageLaneOption.startDate.label] ?? true;
  bool get _showEndDate =>
      _selectedOptions[DashboardManageLaneOption.endDate.label] ?? true;
  bool get _showPrimaryCampaign =>
      _selectedOptions[DashboardManageLaneOption.primaryCampaign.label] ?? true;

  List<RegionLocationModel> campaignRegion = [];
  CampaignFields? campaignFields;

  CampaignFiltersRequest campaignFiltersRequest = CampaignFiltersRequest();
  int currentPage = 1;
  final AppRepository _appRepository = getIt.get<AppRepository>();

  Widget _buildSearchAndFilterRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.max,
      children: [
        Flexible(
          child: TextField(
            inputFormatters: [SearchInputFormatter()],
            onChanged: (final query) {
              if (_debounce?.isActive ?? false) _debounce?.cancel();

              _debounce = Timer(const Duration(milliseconds: 500), () {
                context.read<FetchCampaignBloc>().add(
                      FetchCampaignsEvent(
                        filtersRequest: campaignFiltersRequest.copyWith(
                          page: currentPage,
                          searchQuery: query == "" ? null : query,
                        ),
                      ),
                    );
              });
            },
            decoration: InputDecoration(
              hintText: AppStrrings.search,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: Color.fromRGBO(177, 78, 78, 1)),
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: Color.fromRGBO(223, 223, 223, 1)),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 20,
        ),
        AbsorbPointer(
          absorbing: isLoading,
          child: Stack(
            alignment: Alignment.center,
            children: [
              FilterButtonWidget(
                selectedCountry: campaignFiltersRequest.country,
                selectedRegion: campaignFiltersRequest.region,
                selectedDates: [
                  campaignFiltersRequest.startDate,
                  campaignFiltersRequest.endDate,
                ].whereType<DateTime>().toList(),
                selectedPrimaryCampaign: campaignFiltersRequest.primaryCampaign,
                selectedTopic: campaignFiltersRequest.topic,
                selectedTactic: campaignFiltersRequest.tactic,
                selectedTacticSubType: campaignFiltersRequest.tacticSubType,
                countries: campaignRegion,
                campaignFields: campaignFields,
                status: selectedStatus.status,
                showContent: !isLoading,
                onTap: (final newFilters) async {
                  setState(() {
                    campaignFiltersRequest = newFilters;
                  });

                  context.read<FetchCampaignBloc>().add(
                        FetchCampaignsEvent(
                          filtersRequest: campaignFiltersRequest.copyWith(
                            page: currentPage,
                          ),
                        ),
                      );

                  await _saveLanePreferences();
                },
              ),
              if (isLoading)
                const SizedBox(
                  height: 24,
                  width: 24,
                  child: AdaptivePlatformLoader(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(final BuildContext context) {
    final User? user = getIt.get<UserProvider>().user;
    return ResponsiveScaffold(
      title: AppStrrings.dashboard,
      showCreateButton: true,
      buttonTitle: AppStrrings.addNewCampaign,
      buttonIcon: Icons.add_circle_outline,
      buttonOnPressed: () => {
        AutoRouter.of(context).push(
          CreateCampaignRoute(),
        ),
      },
      // Only show secondaryButtonWidget for screens >= 1080px
      // Search & Filter button
      secondaryButtonWidget: context.screenWidth >= 1080
          ? Expanded(child: _buildSearchAndFilterRow())
          : null,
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
                      filtersRequest: campaignFiltersRequest.copyWith(),
                    ),
                  );
            },
          ),
      ],
      child: Column(
        children: [
          if (user?.role == UserRole.admin.role ||
              user?.isExportEnabled == true)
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
                  onPressed: () {
                    context.read<ExportCampaignBloc>().add(
                          ExportCampaignsEvent(
                            filtersRequest: campaignFiltersRequest.copyWith(),
                          ),
                        );
                  },
                ),
              ),
            ],
          // Show search and filter below title for screens < 1080px
          if (context.screenWidth < 1080) ...[
            const SizedBox(height: 16),
            _buildSearchAndFilterRow(),
            const SizedBox(height: 16),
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
              listener: (final context, final state) {
                if (state is EloquaSyncCompleted) {
                  context.read<FetchCampaignBloc>().add(
                        FetchCampaignsEvent(
                          filtersRequest: campaignFiltersRequest.copyWith(
                            page: currentPage,
                          ),
                        ),
                      );
                }
              },
              builder: (final context, final state) {
                if (state is FetchCampaignLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else {
                  lastSyncTime = state.response?.adminConfig?.lastSyncAt ?? "";
                  return Expanded(
                    child: Column(
                      children: [
                        Flexible(
                          child: _buildDashboardTable(
                            context.screenWidth,
                            state,
                            UserRole.admin.role == user?.role,
                          ),
                        ),
                        PaginationWidget(
                          initialPage: currentPage,
                          totalPages: state.response?.totalPages ?? 1,
                          onPageChanged: (final page) {
                            setState(() {
                              currentPage = page;
                            });
                            context.read<FetchCampaignBloc>().add(
                                  FetchCampaignsEvent(
                                    filtersRequest: campaignFiltersRequest
                                        .copyWith(page: currentPage),
                                  ),
                                );
                          },
                        ),
                      ],
                    ),
                  );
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
    final FetchCampaignState state,
    final bool isAdmin,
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
                      if (isAdmin)
                        InkWell(
                          onTap: () {
                            context
                                .read<FetchCampaignBloc>()
                                .add(SyncWithEloqua());
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color.fromRGBO(184, 184, 184, 1),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 11,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    AppStrrings.sync,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(Icons.sync),
                                  const SizedBox(width: 5),
                                  Tooltip(
                                    message:
                                        "${AppStrrings.lastSyncTime}: ${formatUtcToLocalTime(lastSyncTime ?? "")}",
                                    child: const Icon(
                                      Icons.info_outline,
                                      color: Colors.black,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(
                        width: 12,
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
                        prefsKey: "dashboard_lanes",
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
                              : 700,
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
                                0: FlexColumnWidth(1.2),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(1),
                                3: FixedColumnWidth(120),
                                4: FixedColumnWidth(120),
                                5: FixedColumnWidth(100),
                                6: FixedColumnWidth(75),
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
                                      0: FlexColumnWidth(1.2),
                                      1: FlexColumnWidth(1),
                                      2: FlexColumnWidth(1),
                                      3: FixedColumnWidth(120),
                                      4: FixedColumnWidth(120),
                                      5: FixedColumnWidth(100),
                                      6: FixedColumnWidth(75),
                                    },
                                    children: (state.response?.campaigns ?? [])
                                            .isEmpty
                                        ? [
                                            TableRow(
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                    color: Colors.grey.shade300,
                                                  ),
                                                ),
                                              ),
                                              children: List.generate(
                                                7,
                                                (final i) => _buildTableCell(
                                                  i == 2
                                                      ? AppStrrings
                                                          .noCampaignsFound
                                                      : "",
                                                ),
                                              ),
                                            ),
                                          ]
                                        : state.response!.campaigns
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
        _buildTableCell(AppStrrings.parentProgram, isHeader: true),
        if (_showPrimaryCampaign)
          _buildTableCell(AppStrrings.primaryCampaign, isHeader: true),
        if (_showTopic) _buildTableCell(AppStrrings.topic, isHeader: true),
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
        _buildTableCell(campaign.parentProgram, isPrimaryProgram: true),
        if (_showPrimaryCampaign)
          _buildTableCell(campaign.primaryCampaign ?? ""),
        if (_showTopic) _buildTableCell(campaign.topic ?? ""),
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
        _buildActionColumn(
          campaign.parentProgram,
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
      padding: const EdgeInsets.all(15.0),
      child: Text(
        text,
        style: TextStyle(
          fontWeight:
              isHeader || isPrimaryProgram ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionColumn(final String parentProgram) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: GestureDetector(
            onTap: () => {
              AutoRouter.of(context).push(
                TacticRoute(
                  parentProgram: parentProgram,
                  status: selectedStatus.status,
                ),
              ),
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
    if (status.status == "accepted") return AppStrrings.approvedRequests;
    if (status.status == "in-review") return AppStrrings.inReviewRequests;
    if (status.status == "draft") return AppStrrings.draftRequests;
    if (status.status == "rejected") return AppStrrings.rejectedRequests;
    return AppStrrings.parentProgram;
  }
}
