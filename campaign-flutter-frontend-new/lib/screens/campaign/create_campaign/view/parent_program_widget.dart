import 'dart:convert';

import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart';
import 'package:campaign_flutter_frontend/core/providers/campaign_request_provider.dart';
import 'package:campaign_flutter_frontend/core/providers/providers.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/core/utils/start.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/navigation.dart';
import '../../../widgets/primary_dropdown.dart';
import '../../../widgets/primary_text_field.dart';

class ParentProgramWidget extends StatefulWidget {
  const ParentProgramWidget({
    super.key,
    this.campaignFields,
    this.fromReviewPage = false,
    this.tacticSubType,
  });
  final CampaignFields? campaignFields;
  final bool fromReviewPage;
  final String? tacticSubType;

  @override
  State<ParentProgramWidget> createState() => _ParentProgramWidgetState();
}

class _ParentProgramWidgetState extends State<ParentProgramWidget> {
  TextEditingController parentProgramController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? draftId;
  String? selectedPrimaryCampaign;
  List<String> campaignTopics = [];
  String? selectedTopic;
  String? selectedProgramImplementation;
  String? selectedProgramFamily;
  String? selectedSegmentUsed;
  String? selectedMarcomUser;
  String? selectedMIMUser;
  String? fiscalYear;

  @override
  void initState() {
    final user = getIt.get<UserProvider>().user;

    final String selectedMarcomUserGet =
        '${user?.firstName ?? ''} ${user?.lastName ?? ''}';

    selectedMarcomUser =
        (widget.campaignFields?.marcomImplementationLead?.values ?? [])
                .contains(selectedMarcomUserGet)
            ? selectedMarcomUserGet
            : AppStrrings.notApplicable;

    updateFieldsFromProvider();
    super.initState();
  }

  void updateFieldsFromProvider() {
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    if (request != null) {
      draftId = request.draftId;
      parentProgramController.text = request.parentProgramDescriptor ?? '';
      selectedPrimaryCampaign = request.primaryCampaign;
      selectedTopic = request.topic;
      selectedProgramImplementation = request.programImplementation;
      selectedProgramFamily = request.programFamily;
      selectedSegmentUsed = request.audience;
      final user = getIt.get<UserProvider>().user;

      final String selectedMarcomUserGet = request.marcomLead ??
          '${user?.firstName ?? ''} ${user?.lastName ?? ''}';

      selectedMarcomUser =
          (widget.campaignFields?.marcomImplementationLead?.values ?? [])
                  .contains(selectedMarcomUserGet)
              ? selectedMarcomUserGet
              : AppStrrings.notApplicable;

      selectedMIMUser = request.mimUser;
      campaignTopics = widget.campaignFields?.campaignTopics
              ?.values?[selectedPrimaryCampaign]?.keys
              .toList() ??
          [];
    }
    fiscalYear = request?.fiscalYear ?? getFiscalYear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateFieldsFromProvider();
  }

  @override
  void dispose() {
    parentProgramController.dispose();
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
                AppStrrings.parentProgram,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.primaryCampaign?.isInclude == true)
                PrimaryDropdown(
                  label:
                      '${AppStrrings.primaryCampaign} ${star(widget.campaignFields?.primaryCampaign?.isRequired)}',
                  description: widget
                          .campaignFields?.primaryCampaign?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForPrimaryCampaign,
                  value: selectedPrimaryCampaign,
                  items: widget.campaignFields?.primaryCampaign?.values?.keys
                          .toList() ??
                      [],
                  onChanged: (final value) {
                    setState(() {
                      selectedPrimaryCampaign = value;
                      selectedTopic = null;
                      campaignTopics = widget.campaignFields?.campaignTopics
                              ?.values?[value]?.keys
                              .toList() ??
                          [];
                    });
                  },
                  validator: (final value) {
                    if (widget.campaignFields?.primaryCampaign?.isRequired ==
                        true) {
                      return FormValidator.validateRequired(
                        value,
                        AppStrrings.primaryCampaign,
                      );
                    } else {
                      return null;
                    }
                  },
                ),
              if (widget.campaignFields?.topic?.isInclude == true)
                PrimaryDropdown(
                  label:
                      '${AppStrrings.topic} ${star(widget.campaignFields?.topic?.isRequired)}',
                  value: selectedTopic,
                  items: campaignTopics,
                  description: widget.campaignFields?.topic?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForTopic,
                  onChanged: (final value) {
                    setState(() {
                      selectedTopic = value;
                    });
                  },
                  validator: (final value) {
                    if (widget.campaignFields?.topic?.isRequired == true) {
                      return FormValidator.validateRequired(
                        value,
                        AppStrrings.topic,
                      );
                    } else {
                      return null;
                    }
                  },
                ),
            ],
          ),
          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.programImplementation?.isInclude ==
                  true)
                PrimaryDropdown(
                  value: selectedProgramImplementation,
                  label:
                      '${AppStrrings.programImplementation} ${star(widget.campaignFields?.programImplementation?.isRequired)}',
                  items: widget.campaignFields?.programImplementation?.values ??
                      [],
                  description: widget
                          .campaignFields?.programImplementation?.description ??
                      AppStrrings
                          .thisIsAnAnnotationTooltipForProgramImplementation,
                  onChanged: (final value) {
                    setState(() {
                      selectedProgramImplementation = value;
                    });
                  },
                  validator: (final value) => widget.campaignFields
                              ?.programImplementation?.isRequired ==
                          true
                      ? FormValidator.validateRequired(
                          value,
                          AppStrrings.programImplementation,
                        )
                      : null,
                ),
              if (widget.campaignFields?.programFamily?.isInclude == true)
                PrimaryDropdown(
                  value: selectedProgramFamily,
                  label:
                      '${AppStrrings.programFamily} ${star(widget.campaignFields?.programFamily?.isRequired)}',
                  description:
                      widget.campaignFields?.programFamily?.description ??
                          AppStrrings.thisIsAnAnnotationTooltipForProgramFamily,
                  items: widget.campaignFields?.programFamily?.values ?? [],
                  onChanged: (final value) {
                    setState(() {
                      selectedProgramFamily = value;
                    });
                  },
                  validator: (final value) =>
                      widget.campaignFields?.programFamily?.isRequired == true
                          ? FormValidator.validateRequired(
                              value,
                              AppStrrings.programFamily,
                            )
                          : null,
                ),
            ],
          ),
          if (widget.campaignFields?.parentProgramDescriptor?.isInclude == true)
            const SizedBox(height: 16),
          if (widget.campaignFields?.parentProgramDescriptor?.isInclude == true)
            BlocListener<CampaignBloc, CampaignState>(
              listener: (final context, final state) {
                if (state is GeneratedDescriptor) {
                  parentProgramController.text =
                      state.generatedDescriptor ?? '';
                }
              },
              child: PrimaryTextField(
                hintText:
                    "${AppStrrings.parentProgramDescriptor} ${star(widget.campaignFields?.parentProgramDescriptor?.isRequired)}",
                description:
                    widget.campaignFields?.parentProgramDescriptor?.description,
                controller: parentProgramController,
                onTap: () {},
                inputFormatters: [LengthLimitingTextInputFormatter(15)],
                // for future use of ai.
                // action: TextButton.icon(
                //   onPressed: () {
                //     context.read<CampaignBloc>().add(
                //           GenerateDescriptor(
                //             prompt: parentProgramController.text,
                //             charLimit: 15,
                //           ),
                //         );
                //   },
                //   label: Text(
                //     "Generate with AI",
                //     style: TextStyle(
                //       fontSize: 12,
                //       color: Colors.black,
                //     ),
                //   ),
                //   icon: Transform.scale(
                //       scale: 1, child: SvgPicture.asset(AssetsPaths.aiIcon)),
                // ),
                validator: (final value) => widget.campaignFields
                            ?.parentProgramDescriptor?.isRequired ==
                        true
                    ? FormValidator.validateProgramDescriptor(
                        value,
                        AppStrrings.parentProgramDescriptor,
                      )
                    : null,
              ),
            ),
          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.audience?.isInclude == true)
                PrimaryDropdown(
                  value: selectedSegmentUsed,
                  label:
                      '${AppStrrings.audience} ${star(widget.campaignFields?.audience?.isRequired)}',
                  description: widget.campaignFields?.audience?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForAudience,
                  items: widget.campaignFields?.audience?.values ?? [],
                  onChanged: (final value) {
                    setState(() {
                      selectedSegmentUsed = value;
                    });
                  },
                  validator: (final value) =>
                      widget.campaignFields?.audience?.isRequired == true
                          ? FormValidator.validateRequired(
                              value,
                              AppStrrings.audience,
                            )
                          : null,
                ),
              if (widget.campaignFields?.marcomImplementationLead?.isInclude ==
                  true)
                PrimaryDropdown(
                  value: selectedMarcomUser,
                  label:
                      "${AppStrrings.marcomImplementationLead} ${star(widget.campaignFields?.marcomImplementationLead?.isRequired)}",
                  description: widget.campaignFields?.marcomImplementationLead
                          ?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForMarcom,
                  items:
                      widget.campaignFields?.marcomImplementationLead?.values ??
                          [],
                  onChanged: (final value) {
                    setState(() {
                      selectedMarcomUser = value;
                    });
                  },
                  validator: (final value) =>
                      widget.campaignFields?.audience?.isRequired == true
                          ? FormValidator.validateRequired(
                              value,
                              AppStrrings.audience,
                            )
                          : null,
                ),
            ],
          ),
          if (widget.campaignFields?.mIMUser?.isInclude == true)
            const SizedBox(height: 16),
          if (widget.campaignFields?.mIMUser?.isInclude == true)
            PrimaryDropdown(
              value: selectedMIMUser,
              label:
                  '${AppStrrings.mimUser} ${star(widget.campaignFields?.mIMUser?.isRequired)}',
              description: widget.campaignFields?.mIMUser?.description ??
                  AppStrrings.thisIsAnAnnotationTooltipForMimUser,
              items: widget.campaignFields?.mIMUser?.values ?? [],
              onChanged: (final value) {
                setState(() {
                  selectedMIMUser = value;
                });
              },
              validator: (final value) => widget
                          .campaignFields?.mIMUser?.isRequired ==
                      true
                  ? FormValidator.validateRequired(value, AppStrrings.mimUser)
                  : null,
            ),
          const SizedBox(
            height: 16,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BuildButton(
                width: 100,
                text: AppStrrings.back,
                bgColor: Colors.white,
                textColor: Colors.black,
                onPressed: () => showExitConfirmationDialog(
                  context,
                  () async {
                    getIt<CampaignRequestProvider>().clearCampaignRequest();
                    if (draftId != null && widget.fromReviewPage) {
                      final encodedDraftId = base64UrlEncode(utf8.encode(jsonEncode(draftId)));
                      final encodedTacticSubType = base64UrlEncode(utf8.encode(jsonEncode(widget.tacticSubType)));
                      await AutoRouter.of(context).replace(
                        AdditionalFormReviewRoute(
                          draftId: encodedDraftId,
                          tacticSubType: encodedTacticSubType,
                        ),
                      );
                      return;
                    }
                    await AutoRouter.of(context)
                        .popAndPush(const DashboardRoute());
                  },
                  () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              BuildButton(
                width: 100,
                text: AppStrrings.next,
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    getIt<CampaignRequestProvider>().updateCampaignRequest(
                      fiscalYear: fiscalYear,
                      parentProgramDescriptor: parentProgramController.text,
                      primaryCampaign: selectedPrimaryCampaign,
                      topic: selectedTopic,
                      programImplementation: selectedProgramImplementation,
                      programFamily: selectedProgramFamily,
                      audience: selectedSegmentUsed,
                      marcomLead: selectedMarcomUser,
                      mimUser: selectedMIMUser,
                    );
                    final programName = generateCampaignNames(
                      formValues: [
                        fiscalYear ?? '',
                        widget.campaignFields?.primaryCampaign
                                ?.values?[selectedPrimaryCampaign] ??
                            '',
                        widget.campaignFields?.topic?.values?[selectedTopic] ??
                            '',
                        parentProgramController.text,
                      ],
                    );
                    context
                        .read<CampaignBloc>()
                        .add(SaveParentProgram(parentProgram: programName));
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
