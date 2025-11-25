import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/region_location_reponse.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FilterButtonWidget extends StatefulWidget {
  const FilterButtonWidget({
    super.key,
    required this.onTap,
    required this.countries,
    this.campaignFields,
    this.status,
    this.selectedCountry,
    this.selectedPrimaryCampaign,
    this.selectedTopic,
    this.selectedRegion,
    this.selectedTactic,
    this.selectedTacticSubType,
    this.selectedDates = const [],
    this.showContent = true,
  });
  final Function(CampaignFiltersRequest) onTap;
  final CampaignFields? campaignFields;
  final String? selectedRegion;
  final String? selectedCountry;
  final String? selectedPrimaryCampaign;
  final String? selectedTopic;
  final String? selectedTactic;
  final String? selectedTacticSubType;

  final List<DateTime?> selectedDates;
  final String? status;
  final List<RegionLocationModel> countries;
  final bool showContent;

  @override
  State<FilterButtonWidget> createState() => _FilterButtonWidgetState();
}

class _FilterButtonWidgetState extends State<FilterButtonWidget> {
  List<DateTime?>? _selectedDates = [];
  String? _selectedRegion;
  String? _selectedCountry;
  String? _selectedPrimaryCampaign;
  String? _selectedTopic;
  String? _selectedTactic;
  String? _selectedTacticSubType;

  List<String> countries = [];

  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _selectedDates = widget.selectedDates;
    _selectedRegion = widget.selectedRegion;
    _selectedCountry = widget.selectedCountry;
    _selectedPrimaryCampaign = widget.selectedPrimaryCampaign;
    _selectedTopic = widget.selectedTopic;
    _selectedTactic = widget.selectedTactic;
    _selectedTacticSubType = widget.selectedTacticSubType;

    if (_selectedRegion != null) {
      final regionData = widget.countries.firstWhere(
        (final e) => e.code == _selectedRegion,
        orElse: () => RegionLocationModel(code: '', countries: []),
      );
      countries = regionData.countries;
    } else {
      countries = [];
    }
  }

  @override
  void didUpdateWidget(covariant final FilterButtonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedDates != oldWidget.selectedDates ||
        widget.selectedRegion != oldWidget.selectedRegion ||
        widget.selectedCountry != oldWidget.selectedCountry ||
        widget.selectedPrimaryCampaign != oldWidget.selectedPrimaryCampaign ||
        widget.selectedTopic != oldWidget.selectedTopic ||
        widget.selectedTactic != oldWidget.selectedTactic ||
        widget.selectedTacticSubType != oldWidget.selectedTacticSubType) {
      setState(() {
        _selectedDates = widget.selectedDates;
        _selectedRegion = widget.selectedRegion;
        _selectedCountry = widget.selectedCountry;
        _selectedPrimaryCampaign = widget.selectedPrimaryCampaign;
        _selectedTopic = widget.selectedTopic;
        _selectedTactic = widget.selectedTactic;
        _selectedTacticSubType = widget.selectedTacticSubType;

        if (_selectedRegion != null) {
          final regionData = widget.countries.firstWhere(
            (final e) => e.code == _selectedRegion,
            orElse: () => RegionLocationModel(code: '', countries: []),
          );
          countries = regionData.countries;
        } else {
          countries = [];
        }
      });
    }
  }

  void _showOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
      return;
    }

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  OverlayEntry _createOverlayEntry() {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) {
      // The render box is not available yet — exit early or handle gracefully
      return OverlayEntry(builder: (final _) => const SizedBox.shrink());
    }
    final size = renderObject.size;

    return OverlayEntry(
      builder: (final context) => Stack(
        children: [
          // Transparent container to dismiss overlay when tapped outside
          Positioned.fill(
            child: GestureDetector(
              onTap: _hideOverlay,
              child: Container(color: Colors.transparent),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset:
                Offset(-242.0, size.height + 16.0), // Increased vertical offset
            child: Material(
              elevation: 10.0,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 350,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.65,
                ),
                child: FilterOverlayWidget(
                  onPressed: (final request) {
                    widget.onTap(request);
                    _hideOverlay();
                  },
                  campaignFields: widget.campaignFields,
                  countries: widget.countries,
                  selectedDates: _selectedDates,
                  selectedRegion: _selectedRegion,
                  selectedCountry: _selectedCountry,
                  selectedPrimaryCampaign: _selectedPrimaryCampaign,
                  selectedTopic: _selectedTopic,
                  selectedTactic: _selectedTactic,
                  selectedTacticSubType: _selectedTacticSubType,
                  status: widget.status,
                  onFilterChanged: (
                    final dates,
                    final region,
                    final country,
                    final primaryCampaign,
                    final topic,
                    final tactic,
                    final tacticSubType,
                  ) {
                    setState(() {
                      _selectedDates = dates;
                      _selectedRegion = region;
                      _selectedCountry = country;
                      _selectedPrimaryCampaign = primaryCampaign;
                      _selectedTopic = topic;
                      _selectedTactic = tactic;
                      _selectedTacticSubType = tacticSubType;
                    });
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: SizedBox(
        height: 50,
        child: OutlinedButton(
          onPressed: _showOverlay,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color.fromRGBO(184, 184, 184, 1)),
            foregroundColor: Colors.black,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: widget.showContent
                ? Row(
                    key: const ValueKey('filterButtonContent'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        AppStrrings.filter,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 10),
                      SvgPicture.asset(AssetsPaths.filterIcon),
                    ],
                  )
                : const SizedBox(
                    key: ValueKey('filterButtonEmpty'),
                    height: 24,
                    width: 24,
                  ),
          ),
        ),
      ),
    );
  }
}

class FilterOverlayWidget extends StatefulWidget {
  const FilterOverlayWidget({
    super.key,
    required this.onPressed,
    this.selectedDates,
    this.selectedRegion,
    this.selectedCountry,
    this.selectedPrimaryCampaign,
    this.selectedTopic,
    this.status,
    this.campaignFields,
    this.selectedTactic,
    this.selectedTacticSubType,
    required this.onFilterChanged,
    required this.countries,
  });
  final Function(CampaignFiltersRequest) onPressed;
  final CampaignFields? campaignFields;
  final List<DateTime?>? selectedDates;
  final String? selectedRegion;
  final String? selectedCountry;
  final String? selectedPrimaryCampaign;
  final String? selectedTopic;
  final String? selectedTactic;
  final String? selectedTacticSubType;

  final String? status;
  final Function(
      List<DateTime?>,
      String?,
      String?,
      String?,
      String?,
      String?,
      String?,
      ) onFilterChanged;
  final List<RegionLocationModel> countries;

  @override
  State<FilterOverlayWidget> createState() => _FilterOverlayWidgetState();
}

class _FilterOverlayWidgetState extends State<FilterOverlayWidget> {
  List<DateTime?>? selectedDates;
  String? selectedRegion;
  String? selectedCountry;
  String? selectedPrimaryCampaign;
  String? selectedTopic;
  String? selectedTactic;
  String? selectedTacticSubType;

  @override
  void initState() {
    super.initState();
    selectedDates = widget.selectedDates;
    selectedRegion = widget.selectedRegion;
    selectedCountry = widget.selectedCountry;
    selectedPrimaryCampaign = widget.selectedPrimaryCampaign;
    selectedTopic = widget.selectedTopic;
    selectedTactic = widget.selectedTactic;
    selectedTacticSubType = widget.selectedTacticSubType;
    if (selectedRegion != null) {
      final regionMatch = widget.countries.firstWhere(
        (final e) => e.code == selectedRegion,
        orElse: () => RegionLocationModel(code: '', countries: []),
      );
      countries = regionMatch.countries;
    }
  }

  @override
  void didUpdateWidget(covariant final FilterOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedDates != oldWidget.selectedDates ||
        widget.selectedRegion != oldWidget.selectedRegion ||
        widget.selectedCountry != oldWidget.selectedCountry ||
        widget.selectedPrimaryCampaign != oldWidget.selectedPrimaryCampaign ||
        widget.selectedTopic != oldWidget.selectedTopic ||
        widget.selectedTactic != oldWidget.selectedTactic ||
        widget.selectedTacticSubType != oldWidget.selectedTacticSubType) {
      setState(() {
        selectedDates = widget.selectedDates;
        selectedRegion = widget.selectedRegion;
        selectedCountry = widget.selectedCountry;
        selectedPrimaryCampaign = widget.selectedPrimaryCampaign;
        selectedTopic = widget.selectedTopic;
        selectedTactic = widget.selectedTactic;
        selectedTacticSubType = widget.selectedTacticSubType;
      });
    }
  }

  void _clearFilterStorage() async {
    const storage = FlutterSecureStorage();

    await storage.delete(key: 'dashboard_start_date');
    await storage.delete(key: 'dashboard_end_date');
    await storage.delete(key: 'region_filter');
    await storage.delete(key: 'country_filter');
    await storage.delete(key: 'primary_campaign_filter');
    await storage.delete(key: 'topic_filter');
    await storage.delete(key: 'tactic_filter');
    await storage.delete(key: 'tactic_sub_type_filter');
  }

  List<String> get regions => widget.campaignFields?.region?.values ?? [];
  List<String> countries = [];
  List<String> get primaryCampaign =>
      widget.campaignFields?.campaignTopics?.values?.keys.toList() ?? [];
  List<String> campaignTopics = [];
  List<String> get tactics =>
      widget.campaignFields?.campaignTactics?.values?.keys.toList() ?? [];
  List<String> tacticSubType = [];

  @override
  Widget build(final BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            offset: Offset(0, 4),
            blurStyle: BlurStyle.outer,
            blurRadius: 24,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Theme(
                data: ThemeData(
                  dividerColor: Colors.transparent,
                  colorScheme: Theme.of(context)
                      .colorScheme
                      .copyWith(primary: Colors.black),
                ),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.calendar_month_outlined,
                    color: Color.fromRGBO(118, 118, 118, 1),
                    size: 20,
                  ),
                  title: const Text(
                    AppStrrings.startDate,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  children: [
                    datePicker(),
                  ],
                ),
              ),
              Theme(
                data: ThemeData(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: Color.fromRGBO(118, 118, 118, 1),
                    size: 20,
                  ),
                  title: const Text(
                    AppStrrings.location,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: regions,
                            hintText: AppStrrings.selectRegion,
                            value: selectedRegion,
                            onChanged: (final newValue) {
                              setState(() {
                                selectedRegion = newValue;
                                selectedCountry = null;
                                final countriesFromRegion =
                                    widget.countries.singleWhere(
                                  (final e) => e.code == selectedRegion,
                                );
                                countries = countriesFromRegion.countries;
                              });
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedRegion = null;
                                selectedCountry = null;
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: selectedRegion != null
                                ? widget.countries
                                    .singleWhere(
                                      (final e) => e.code == selectedRegion,
                                    )
                                    .countries
                                : countries,
                            hintText: AppStrrings.selectCountry,
                            value: selectedCountry,
                            onChanged: (final newValue) {
                              setState(() => selectedCountry = newValue);
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedCountry = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Theme(
                data: ThemeData(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.campaign_outlined,
                    color: Color.fromRGBO(118, 118, 118, 1),
                    size: 20,
                  ),
                  title: const Text(
                    AppStrrings.campaignAttributes,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: primaryCampaign,
                            hintText: AppStrrings.selectPrimaryCamapign,
                            value: selectedPrimaryCampaign,
                            onChanged: (final newValue) {
                              setState(() {
                                selectedPrimaryCampaign = newValue;
                                selectedTopic = null;
                                campaignTopics = widget
                                        .campaignFields
                                        ?.campaignTopics
                                        ?.values?[newValue]
                                        ?.keys
                                        .toList() ??
                                    [];
                              });
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedPrimaryCampaign = null;
                                selectedTopic = null;
                              });
                            },
                          ),
                          const SizedBox(
                            height: 12,
                          ),
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: selectedPrimaryCampaign != null
                                ? (widget
                                        .campaignFields
                                        ?.campaignTopics
                                        ?.values?[selectedPrimaryCampaign]
                                        ?.keys)!
                                    .toList()
                                : campaignTopics,
                            hintText: AppStrrings.selectTopic,
                            value: selectedTopic,
                            onChanged: (final newValue) {
                              setState(() => selectedTopic = newValue);
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedTopic = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Theme(
                data: ThemeData(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.topic_outlined,
                    color: Color.fromRGBO(118, 118, 118, 1),
                    size: 20,
                  ),
                  title: const Text(
                    AppStrrings.tacticAttributes,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: tactics,
                            hintText: AppStrrings.selectTactic,
                            value: selectedTactic,
                            onChanged: (final newValue) {
                              setState(() {
                                selectedTactic = newValue;
                                selectedTacticSubType = null;
                                tacticSubType = widget
                                        .campaignFields
                                        ?.campaignTactics
                                        ?.values?[selectedTactic]
                                        ?.keys
                                        .toList() ??
                                    [];
                              });
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedTactic = null;
                                selectedTacticSubType = null;
                              });
                            },
                          ),
                          const SizedBox(
                            height: 12,
                          ),
                          CustomDropdown(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(),
                            ),
                            items: selectedTactic != null
                                ? (widget.campaignFields?.campaignTactics
                                        ?.values?[selectedTactic]?.keys)!
                                    .toList()
                                : tacticSubType,
                            hintText: AppStrrings.selectSubtactic,
                            value: selectedTacticSubType,
                            onChanged: (final newValue) {
                              setState(() => selectedTacticSubType = newValue);
                            },
                            isShowCrossButton: true,
                            onTapCross: () {
                              setState(() {
                                selectedTacticSubType = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BuildButton(
                    text: AppStrrings.remove,
                    bgColor: Colors.white,
                    textColor: Colors.black,
                    onPressed: () {
                      setState(() {
                        selectedDates!.clear();
                        selectedRegion = null;
                        selectedCountry = null;
                        selectedPrimaryCampaign = null;
                        selectedTopic = null;
                      });
                      _clearFilterStorage();
                      // Notify parent about cleared filters
                      widget.onFilterChanged(
                        selectedDates!,
                        selectedRegion,
                        selectedCountry,
                        selectedPrimaryCampaign,
                        selectedTopic,
                        selectedTactic,
                        selectedTacticSubType,
                      );
                      // Optionally trigger callback with empty request
                      widget.onPressed(
                        CampaignFiltersRequest(status: widget.status),
                      );
                    },
                  ),
                  const Spacer(),
                  BuildButton(
                    text: AppStrrings.apply,
                    onPressed: () {
                      widget.onFilterChanged(
                        selectedDates!,
                        selectedRegion,
                        selectedCountry,
                        selectedPrimaryCampaign,
                        selectedTopic,
                        selectedTactic,
                        selectedTacticSubType,
                      );
                      final campaignFiltersRequest =
                          CampaignFiltersRequest().copyWith(
                        status: widget.status,
                        startDate: selectedDates!.isNotEmpty
                            ? selectedDates!.first
                            : null,
                        endDate: selectedDates!.length == 2
                            ? selectedDates!.last
                            : null,
                        region: selectedRegion,
                        country: selectedCountry,
                        primaryCampaign: selectedPrimaryCampaign,
                        topic: selectedTopic,
                        tactic: selectedTactic,
                        tacticSubType: selectedTacticSubType,
                      );
                      widget.onPressed(campaignFiltersRequest);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget datePicker() {
    final config = CalendarDatePicker2Config(
      calendarType: CalendarDatePicker2Type.range,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      selectedDayHighlightColor: const Color.fromRGBO(118, 118, 118, 1),
      dayTextStyle: const TextStyle(color: Colors.black),
      controlsTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color.fromRGBO(96, 96, 96, 1),
      ),
      weekdayLabels: ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"],
      weekdayLabelTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color.fromRGBO(223, 223, 223, 1),
      ),
      daySplashColor: const Color.fromRGBO(223, 223, 223, 1),
    );
    return Column(
      children: [
        const SizedBox(
          height: 8,
        ),
        Text(
          _getValueText(config.calendarType, selectedDates!),
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(
          height: 8,
        ),
        CalendarDatePicker2(
          config: config,
          value: selectedDates!,
          onValueChanged: (final dates) {
            setState(() {
              selectedDates = dates;
            });
          },
        ),
      ],
    );
  }

  String _getValueText(
    final CalendarDatePicker2Type datePickerType,
    final List<DateTime?> dateValues,
  ) {
    final List<DateTime?> values =
        dateValues.map((final e) => e != null ? DateUtils.dateOnly(e) : null).toList();
    var valueText = (values.isNotEmpty ? values[0] : null)
        .toString()
        .replaceAll('00:00:00.000', '');

    if (values.isNotEmpty) {
      final startDate = values[0].toString().replaceAll('00:00:00.000', '');
      final endDate = values.length > 1
          ? values[1].toString().replaceAll('00:00:00.000', '')
          : null;
      if (endDate != null) {
        valueText =
            '${AppStrrings.selected}: $startDate ${AppStrrings.to} $endDate';
      } else {
        valueText = "${AppStrrings.selected}: $startDate";
      }
    } else {
      return AppStrrings.selectADateOrRangeOfDates;
    }

    return valueText;
  }
}
