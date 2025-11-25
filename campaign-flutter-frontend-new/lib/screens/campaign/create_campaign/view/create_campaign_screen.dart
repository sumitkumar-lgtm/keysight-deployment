import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/region_country_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/parent_program_widget.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/view/tactic_info_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/adaptive_plateform_loader.dart';
import 'package:campaign_flutter_frontend/screens/widgets/dotted_divider.dart';
import 'package:campaign_flutter_frontend/screens/widgets/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/providers/campaign_request_provider.dart';
import '../../bloc/additional_form_review_bloc/additional_form_review_bloc.dart';

@RoutePage()
class CreateCampaignScreen extends StatefulWidget {
  const CreateCampaignScreen({
    super.key,
    @QueryParam('draftId') this.draftId,
    @QueryParam('parentProgram') this.parentProgram,
    @QueryParam('subTactic') this.subTactic,
    @QueryParam('fromCampaignEdit') this.fromCampaignEdit = false,
  });
  final String? draftId;
  final String? parentProgram;
  final String? subTactic;
  final bool fromCampaignEdit;

  @override
  State<CreateCampaignScreen> createState() => _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends State<CreateCampaignScreen> {
  @override
  void initState() {
    getIt.get<CampaignRequestProvider>().clearCampaignRequest();
    if (widget.draftId != null && (widget.draftId ?? '').isNotEmpty) {
      context
          .read<AdditionalFormReviewBloc>()
          .add(GetAdditionalFormReviewListEvent(draftId: widget.draftId!));
    }
    context.read<CampaignBloc>().add(LoadCampaignFields());
    super.initState();
  }

  Widget stepedWidget(final CampaignState state) {
    switch (state.step) {
      case CampaignStep.step1:
        return ParentProgramWidget(
          campaignFields: state.campaignFields,
          fromReviewPage:
              widget.subTactic != null && (widget.subTactic ?? '').isNotEmpty,
          tacticSubType: widget.fromCampaignEdit ? widget.subTactic : null,
        );
      case CampaignStep.step2:
        return TacticInfoWidget(
          campaignFields: state.campaignFields,
        );
      case CampaignStep.step3:
        return RegionCountryWidget(
          campaignFields: state.campaignFields,
        );
      case CampaignStep.step4:
        return const SizedBox();
    }
  }

  TacticInfo getTacticsList(final List<Campaign> tacticCampaigns) {
    final tactic = TacticInfo(
      tactic: tacticCampaigns.first.tactic?.trim(),
      subTactic: tacticCampaigns.first.tacticSubType?.trim(),
      emailGroup: tacticCampaigns.first.tactic == 'Eloqua Email'
          ? tacticCampaigns.first.emailGroup
          : null,
      numberOfTouches: tacticCampaigns.first.numberOfTouches,
      location: [
        Location(
          region: tacticCampaigns.first.location?.region,
          country: tacticCampaigns.first.location?.country,
          isTranslationRequired: tacticCampaigns.first.isTranslationRequired,
          languageUsed: (tacticCampaigns.first.isTranslationRequired ?? false)
              ? tacticCampaigns.first.languageUsed
              : null,
        ),
      ],
    );
    for (final campaign in tacticCampaigns) {
      if (!tactic.location!
          .any((final test) => test.region == campaign.location?.region)) {
        tactic.location!.add(
          Location(
            region: campaign.location?.region,
            country: campaign.location?.country,
            isTranslationRequired: campaign.isTranslationRequired ?? false,
            languageUsed: (campaign.isTranslationRequired ?? false)
                ? campaign.languageUsed
                : null,
          ),
        );
      }
    }
    return tactic;
  }

  @override
  Widget build(final BuildContext context) {
    return BlocConsumer<CampaignBloc, CampaignState>(
      listener: (final context, final state) async {
        if (state is CampaignCreated) {
          await AutoRouter.of(context).popAndPush(
            AdditionalDetailsRoute(
              draftId: state.campaignResponse.result!.draftId!,
            ),
          );
        } else if (state is CampaignEdited) {
          getIt.get<CampaignRequestProvider>().clearCampaignRequest();
          if (widget.draftId != null) {
            await AutoRouter.of(context)
                .popAndPush(AdditionalDetailsRoute(draftId: widget.draftId!));
          }
        }
      },
      builder: (final context, final state) {
        return ResponsiveScaffold(
          title: (state.step != CampaignStep.step4)
              ? AppStrrings.addNewCampaign
              : null,
          webViewWidth: 750,
          child:
              BlocConsumer<AdditionalFormReviewBloc, AdditionalFormReviewState>(
            listener: (final context, final state2) {
              if (state2 is AdditionalFormReviewListLoaded) {
                final parentProgramKeys =
                    (state2.reviewForms ?? {}).keys.toList();
                if (widget.draftId != null &&
                    (state2.reviewForms ?? {}).isNotEmpty &&
                    parentProgramKeys.isNotEmpty) {
                  final parentProgram = state2.reviewForms!.entries.firstWhere(
                    (final parent) =>
                        parent.key ==
                        (widget.parentProgram ?? parentProgramKeys.first),
                    orElse: () => state2.reviewForms!.entries.first,
                  );
                  final List<Campaign> tacticCampaigns =
                      widget.subTactic != null
                          ? parentProgram.value.entries
                              .firstWhere(
                                (final tactic) =>
                                    tactic.key == widget.subTactic,
                              )
                              .value
                          : parentProgram.value.entries.first.value;
                  final List<String> parentSubTactics =
                      parentProgram.value.keys.toList();
                  final List<TacticInfo> tactic = widget.subTactic != null
                      ? [
                          getTacticsList(tacticCampaigns),
                        ]
                      : parentProgram.value.entries
                          .map((final e) => getTacticsList(e.value))
                          .toList();
                  getIt<CampaignRequestProvider>().updateCampaignRequest(
                    draftId: widget.draftId,
                    fiscalYear: tacticCampaigns.first.fiscalYear,
                    parentProgramDescriptor:
                        tacticCampaigns.first.parentProgramDescriptor,
                    primaryCampaign: tacticCampaigns.first.primaryCampaign,
                    topic: tacticCampaigns.first.topic,
                    programImplementation:
                        tacticCampaigns.first.programImplementation,
                    programFamily: tacticCampaigns.first.programFamily,
                    audience: tacticCampaigns.first.audience,
                    marcomLead: tacticCampaigns.first.marcomLead,
                    mimUser: tacticCampaigns.first.mimUser,
                    tactics: tactic,
                    prevTactics: widget.subTactic,
                    parentSubTactics: parentSubTactics,
                  );
                }
              }
            },
            builder: (final context, final state2) {
              if (state2 is AdditionalFormReviewListLoading) {
                return const Center(
                  child: AdaptivePlatformLoader(),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.step != CampaignStep.step4)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        StepBox(
                          step: '1',
                          title: AppStrrings.parentProgram,
                          isActive:
                              state.step.index >= CampaignStep.step1.index,
                        ),
                        const Expanded(child: DottedDivider()),
                        StepBox(
                          step: '2',
                          title: AppStrrings.tactics,
                          isActive:
                              state.step.index >= CampaignStep.step2.index,
                        ),
                        const Expanded(child: DottedDivider()),
                        StepBox(
                          step: '3',
                          title: AppStrrings.regionCountry,
                          isActive:
                              state.step.index >= CampaignStep.step3.index,
                        ),
                      ],
                    ),
                  if (state.step != CampaignStep.step4)
                    const SizedBox(height: 32),
                  state is CampaignLoading
                      ? const Center(
                          child: AdaptivePlatformLoader(),
                        )
                      : Expanded(
                          child: SingleChildScrollView(
                            padding:
                                const EdgeInsets.only(right: 10, bottom: 20),
                            child: stepedWidget(state),
                          ),
                        ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class StepBox extends StatelessWidget {
  const StepBox({
    super.key,
    required this.step,
    required this.title,
    this.isActive = false,
  });

  final String step;
  final String title;
  final bool isActive;

  @override
  Widget build(final BuildContext context) {
    final isWeb = context.screenWidth > 950;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      constraints: isWeb ? const BoxConstraints(minWidth: 200) : null,
      decoration: BoxDecoration(
        color: isActive ? Colors.grey[800] : Colors.transparent,
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade400,
                width: 2,
              ),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: isActive ? Colors.white : Colors.grey[800],
              child: Text(
                step,
                style: TextStyle(
                  fontSize: 18,
                  color: isActive ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrrings.step} $step',
                style: TextStyle(
                  fontSize: 10,
                  color: isActive ? Colors.white : Colors.black,
                ),
              ),
              isWeb
                  ? Text(
                      title,
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.black,
                      ),
                    )
                  : const SizedBox.shrink(),
            ],
          ),
        ],
      ),
    );
  }
}
