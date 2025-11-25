import 'package:campaign_flutter_frontend/core/models/campaign/campaign.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/core/utils/start.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/providers/campaign_request_provider.dart';
import '../../../widgets/primary_dropdown.dart';
import 'program_name_widget.dart';

class TacticInfoWidget extends StatefulWidget {
  const TacticInfoWidget({super.key, this.campaignFields});
  final CampaignFields? campaignFields;

  @override
  State<TacticInfoWidget> createState() => _TacticInfoWidgetState();
}

class _TacticInfoWidgetState extends State<TacticInfoWidget> {
  int tacticCount = 1;
  final _formKey = GlobalKey<FormState>();
  List<TacticInfo> tacticInfoList = [TacticInfo()];

  @override
  void initState() {
    updateFieldsFromProvider();
    super.initState();
  }

  void updateFieldsFromProvider() {
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    if (request != null && request.tactics != null) {
      if (request.tactics != null && request.tactics!.isNotEmpty) {
        tacticCount = request.tactics!.length;
        tacticInfoList = request.tactics ?? [TacticInfo()];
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
    final isMobile = context.screenWidth < 1000;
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
                AppStrrings.tacticInfo,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                iconAlignment: IconAlignment.end,
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Colors.black,
                ),
                label: const Text(
                  AppStrrings.addTactic,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  tacticCount++;
                  tacticInfoList.add(TacticInfo());
                  setState(() {});
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tacticInfoList.length,
            itemBuilder: (final context, final i) {
              return KeyedSubtree(
                key: ValueKey(tacticInfoList[i]),
                child: getTacticWidget(isMobile, i),
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildButton(
                width: 100,
                text: AppStrrings.back,
                bgColor: Colors.white,
                textColor: Colors.black,
                onPressed: () =>
                    {context.read<CampaignBloc>().add(InitialCampaign())},
              ),
              BuildButton(
                text: AppStrrings.next,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    getIt<CampaignRequestProvider>().updateCampaignRequest(
                      tactics: tacticInfoList,
                    );
                    context.read<CampaignBloc>().add(SaveTaticInfo());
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

  Widget getTacticWidget(final bool isMobile, final int index) {
    var isEmailGroup = false;
    final List<String> emailGroup = widget.campaignFields?.emailGroup?.values ?? [];
    if (tacticInfoList[index].tactic == 'Eloqua Email') {
      isEmailGroup = true;
      final List<String> toRemove = ['Non-Email', 'Webinar', 'Face To Face'];
      emailGroup.removeWhere(toRemove.contains);
    }
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildResponsiveWidgets2(
          isMobile,
          widgets: [
            if (widget.campaignFields?.tactic?.isInclude == true)
              PrimaryDropdown(
                label:
                    '${AppStrrings.tactic} ${star(widget.campaignFields?.tactic?.isRequired)}',
                description: widget.campaignFields?.tactic?.description ??
                    AppStrrings.thisIsAnAnnotationTooltipForTactic,
                value: tacticInfoList[index].tactic,
                items: (widget.campaignFields?.tactic?.values ?? []),
                onChanged: (final value) {
                  setState(() {
                    tacticInfoList[index].tactic = value;
                    tacticInfoList[index].subTactic =
                        null; // Reset subtype on tactic change
                  });
                },
                itemDisabledPredicate: (final itemValue) {
                  if (itemValue == null) return false;
                  int subTacticsCount = 0;
                  final List<String> oldParentSubTactics =
                      request?.parentSubTactics ?? [];
                  widget
                      .campaignFields?.campaignTactics?.values?[itemValue]?.keys
                      .forEach((final subTactic) {
                    if (oldParentSubTactics.contains(subTactic)) {
                      subTacticsCount++;
                    }
                  });
                  return widget.campaignFields?.campaignTactics
                          ?.values?[itemValue]?.keys.length ==
                      subTacticsCount;
                },
                validator: (final value) => widget
                            .campaignFields?.tactic?.isRequired ==
                        true
                    ? FormValidator.validateRequired(value, AppStrrings.tactic)
                    : null,
              ),
            if (widget.campaignFields?.tacticSubtype?.isInclude == true)
              PrimaryDropdown(
                value: tacticInfoList[index].subTactic,
                label:
                    '${AppStrrings.tacticSubtype} ${star(widget.campaignFields?.tacticSubtype?.isRequired)}',
                description:
                    widget.campaignFields?.tacticSubtype?.description ??
                        AppStrrings.thisIsAnAnnotationTooltipForTacticsSubtype,
                items: tacticInfoList[index].tactic != null
                    ? (widget.campaignFields?.campaignTactics
                            ?.values?[tacticInfoList[index].tactic]?.keys
                            .toList() ??
                        [])
                    : [],
                onChanged: (final value) {
                  setState(() {
                    tacticInfoList[index].subTactic = value;
                  });
                },
                // Disable already selected items in the dropdown
                itemDisabledPredicate: (final itemValue) {
                  if (itemValue == null) return false;
                  final List<String> oldParentTactics =
                      request?.parentSubTactics ?? [];
                  return (tacticInfoList.any(
                            (final tactic) => tactic.subTactic == itemValue,
                          ) ||
                          oldParentTactics
                              .any((final subTactic) => subTactic == itemValue)) &&
                      tacticInfoList[index].subTactic != itemValue;
                },
                validator: (final value) =>
                    widget.campaignFields?.tacticSubtype?.isRequired == true
                        ? FormValidator.validateRequired(
                            value,
                            AppStrrings.tacticSubtype,
                          )
                        : null,
              ),
          ],
        ),
        if (widget.campaignFields?.numberOfTouches?.isInclude == true)
          const SizedBox(height: 16),
        if (widget.campaignFields?.numberOfTouches?.isInclude == true)
          PrimaryTextField(
            hintText:
                '${AppStrrings.numberOfTouches} ${star(widget.campaignFields?.numberOfTouches?.isRequired)}',
            description: widget.campaignFields?.numberOfTouches?.description,
            controller: tacticInfoList[index].numberOfTouchesController,
            onChanged: (final value) {
              if (value == null || value.isEmpty) return;
              final int numberOfTouches = int.parse(value);
              tacticInfoList[index].numberOfTouches = numberOfTouches;
            },
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            validator: (final value) {
              if (widget.campaignFields?.numberOfTouches?.isRequired == false) {
                return null;
              }
              if (value == null || value.isEmpty) {
                return AppStrrings.numberOfTouchesIsRequired;
              }
              final intValue = int.tryParse(value);
              if (intValue == null || intValue < 1 || intValue > 10) {
                return AppStrrings.pleaseEnterNumberBetween1To10;
              }
              return null;
            },
          ),
        if (isEmailGroup) ...[
          if (widget.campaignFields?.emailGroup?.isInclude == true)
            const SizedBox(height: 16),
          if (widget.campaignFields?.emailGroup?.isInclude == true)
            PrimaryDropdown(
              value: emailGroup.contains(tacticInfoList[index].emailGroup ?? '')
                  ? tacticInfoList[index].emailGroup
                  : null,
              label:
                  '${AppStrrings.emailGroup} ${star(widget.campaignFields?.emailGroup?.isRequired)}',
              description: widget.campaignFields?.emailGroup?.description ??
                  AppStrrings.thisIsAnAnnotationTooltipForEmailGroup,
              items: emailGroup,
              onChanged: (final value) {
                tacticInfoList[index].emailGroup = value;
              },
              validator: (final value) =>
                  (widget.campaignFields?.emailGroup?.isRequired == true)
                      ? FormValidator.validateRequired(
                          value,
                          AppStrrings.emailGroup,
                        )
                      : null,
            ),
        ],
        const SizedBox(height: 4),
        tacticCount > 1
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
                        tacticCount--;
                        tacticInfoList[index].dispose();
                        tacticInfoList.removeAt(index);
                      });
                    },
                  ),
                ),
              )
            : const SizedBox.shrink(),
        if (index != tacticInfoList.length - 1)
          const Divider(
            color: Colors.black26,
          )
        else
          const SizedBox(height: 16),
      ],
    );
  }
}
