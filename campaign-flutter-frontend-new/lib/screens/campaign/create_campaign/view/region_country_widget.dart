import 'dart:developer';

import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/core/utils/start.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/providers/campaign_request_provider.dart';
import '../../../widgets/dropdown_header_widget.dart';
import '../../../widgets/multi_select_dropdown.dart';
import '../../../widgets/primary_dropdown.dart';
import 'program_name_widget.dart';

class RegionCountryWidget extends StatefulWidget {
  const RegionCountryWidget({
    super.key,
    this.campaignFields,
  });
  final CampaignFields? campaignFields;

  @override
  State<RegionCountryWidget> createState() => _RegionCountryWidgetState();
}

class _RegionCountryWidgetState extends State<RegionCountryWidget> {
  List<String?> selectedRegion = [null];
  List<String?> selectedCountry = [null];
  int regionCount = 1;
  List<TacticInfo> tacticInfoList = [];
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    updateFieldsFromProvider();
    super.initState();
  }

  void updateFieldsFromProvider() {
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;

    if (request != null && request.tactics != null) {
      if (request.tactics != null && request.tactics!.isNotEmpty) {
        tacticInfoList = request.tactics ?? [];
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateFieldsFromProvider();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProgramNameWidget(campaignFields: widget.campaignFields!),
          Row(
            children: [
              Container(
                width: 10,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                AppStrrings.regionCountryInfo,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tacticInfoList.isEmpty || tacticInfoList[0].tactic == null)
            const Text(
              AppStrrings.noTacticsAddedYetPleaseAddTacticToProceed,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            )
          else
            for (int i = 0; i < tacticInfoList.length; i++) _buildRegionTile(i),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildButton(
                width: 100,
                text: AppStrrings.back,
                bgColor: Colors.white,
                textColor: Colors.black,
                onPressed: () {
                  getIt<CampaignRequestProvider>().updateCampaignRequest(
                    tactics: tacticInfoList,
                  );
                  log(
                    getIt<CampaignRequestProvider>()
                        .campaignRequest!
                        .toJson()
                        .toString(),
                  );
                  String? programName;
                  final request =
                      getIt.get<CampaignRequestProvider>().campaignRequest;
                  if (request != null && request.primaryCampaign != null) {
                    final fiscalYear = getFiscalYear();
                    programName = generateCampaignNames(
                      formValues: [
                        fiscalYear,
                        widget.campaignFields?.primaryCampaign
                                ?.values?[request.primaryCampaign] ??
                            '',
                        widget.campaignFields?.topic?.values?[request.topic] ??
                            '',
                        request.parentProgramDescriptor ?? '',
                      ],
                    );
                  }
                  context.read<CampaignBloc>().add(
                        SaveParentProgram(parentProgram: programName ?? ''),
                      );
                },
              ),
              BuildButton(
                text: AppStrrings.next,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    getIt<CampaignRequestProvider>().updateCampaignRequest(
                      tactics: tacticInfoList,
                    );
                    bool isAllDetailsFilled = true;
                    for (final tacticInfo in tacticInfoList) {
                      tacticInfo.location?.forEach((final location) {
                        if (location.region == null ||
                            (location.region ?? '').isEmpty ||
                            location.country == null ||
                            (location.country ?? '').isEmpty) {
                          showToast(
                            msg:
                                "${AppStrrings.pleaseSelectRegionAndCountryFor} ${tacticInfo.subTactic}",
                            webBgColor:
                                "linear-gradient(to right, #ff0000, #ff0000)",
                          );
                          isAllDetailsFilled = false;
                          return;
                        }
                      });
                    }
                    if (!isAllDetailsFilled) {
                      return;
                    }
                    context.read<CampaignBloc>().add(SaveRegionCountry());
                  }
                },
                width: 100,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRegionTile(final int index) {
    if (tacticInfoList[index].location == null ||
        tacticInfoList[index].location!.isEmpty) {
      tacticInfoList[index].location = [Location()];
    }
    final tacticInfo = tacticInfoList[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: DropdownHeader(
        isExpanded: true,
        backgroundColor: Colors.white,
        borderRadius: BorderRadius.circular(8),
        title: tacticInfo.subTactic ?? "",
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: TextButton.icon(
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: Colors.black,
                  ),
                  label: const Text(
                    AppStrrings.addRegion,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      tacticInfoList[index].location!.add(Location());
                    });
                  },
                ),
              ),
            ),
            for (int i = 0; i < tacticInfo.location!.length; i++)
              getRegionWidget(tacticInfo.location![i], tacticInfo, i),
          ],
        ),
      ),
    );
  }

  Widget getRegionWidget(
    final Location location,
    final TacticInfo tacticInfo,
    final int index,
  ) {
    final isMobile = context.screenWidth < 1000;
    final int tacticIndex = tacticInfoList.indexOf(tacticInfo);
    final bool translationRequired = location.isTranslationRequired ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildResponsiveWidgets2(
          isMobile,
          widgets: [
            if (widget.campaignFields?.region?.isInclude == true)
              PrimaryDropdown(
                value: location.region,
                label:
                    '${AppStrrings.region} ${star(widget.campaignFields?.region?.isRequired)}',
                description: widget.campaignFields?.region?.description ??
                    AppStrrings.thisIsAnAnnotationTooltipForRegion,
                items: widget.campaignFields?.region?.values ?? [],
                onChanged: (final value) {
                  setState(() {
                    final availableCountries = widget.campaignFields
                            ?.campaignRegion?.values?[value]?.keys
                            .toList() ??
                        [];
                    tacticInfoList[tacticIndex].location![index] =
                        location.copyWith(
                      region: value,
                      country: availableCountries.isNotEmpty
                          ? availableCountries.first
                          : null,
                    );
                  });
                },
                itemDisabledPredicate: (final itemValue) {
                  if (itemValue == null) return false;
                  return tacticInfo.location!.any(
                        (final location) => location.region == itemValue,
                      ) &&
                      location.region != itemValue;
                },
                validator: (final value) => (widget
                            .campaignFields?.region?.isRequired ==
                        true)
                    ? FormValidator.validateRequired(value, AppStrrings.reason)
                    : null,
              ),
            if (widget.campaignFields?.country?.isInclude == true)
              PrimaryDropdown(
                value:
                    (location.country ?? '').isEmpty ? null : location.country,
                label:
                    '${AppStrrings.country} ${star(widget.campaignFields?.country?.isRequired)}',
                description: widget.campaignFields?.country?.description ??
                    AppStrrings.thisIsAnAnnotationTooltipForCountry,
                items: location.region != null
                    ? (widget.campaignFields?.campaignRegion
                            ?.values?[location.region]?.keys
                            .toList() ??
                        [])
                    : [],
                onChanged: (final value) {
                  setState(() {
                    tacticInfoList[tacticIndex].location![index] =
                        location.copyWith(
                      country: value,
                    );
                  });
                },
                validator: (final value) => (widget
                            .campaignFields?.country?.isRequired ==
                        true)
                    ? FormValidator.validateRequired(value, AppStrrings.country)
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrrings.translationRequired,
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Checkbox(
                  value: translationRequired,
                  onChanged: (final value) {
                    setState(() {
                      tacticInfoList[tacticIndex].location![index] =
                          location.copyWith(
                        isTranslationRequired: !translationRequired,
                      );
                    });
                  },
                ),
                const Text(AppStrrings.yes),
                const SizedBox(width: 16),
                Checkbox(
                  value: !translationRequired,
                  onChanged: (final value) {
                    setState(() {
                      tacticInfoList[tacticIndex].location![index] =
                          location.copyWith(
                        isTranslationRequired: !translationRequired,
                      );
                    });
                  },
                ),
                const Text(AppStrrings.no),
              ],
            ),
          ],
        ),
        if (translationRequired) ...[
          const SizedBox(height: 16),
          MultiSelectDropdown(
            autoValidateMode: AutovalidateMode.onUserInteraction,
            selectedItems: location.languageUsed != null
                ? location.languageUsed!.split(',').toList()
                : [],
            label: AppStrrings.languagesUsed,
            items: widget.campaignFields?.languageUsedInCampaign?.values ?? [],
            onChanged: (final value) {
              if (value == null || value.isEmpty) {
                return;
              }
              setState(() {
                tacticInfoList[tacticIndex].location![index] =
                    location.copyWith(languageUsed: value);
              });
            },
            validator: (final value) =>
                FormValidator.validateRequired(value, AppStrrings.languageUsed),
          ),
        ],
        const SizedBox(height: 4),
        tacticInfo.location!.length > 1
            ? Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 30,
                  child: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 16,
                    ),
                    onPressed: () {
                      setState(() {
                        tacticInfoList[tacticIndex].location!.remove(location);
                      });
                    },
                  ),
                ),
              )
            : const SizedBox.shrink(),
        if (tacticInfo.location!.indexOf(location) !=
            tacticInfo.location!.length - 1)
          const Divider(
            color: Colors.black26,
          )
        else
          const SizedBox(height: 16),
      ],
    );
  }
}
