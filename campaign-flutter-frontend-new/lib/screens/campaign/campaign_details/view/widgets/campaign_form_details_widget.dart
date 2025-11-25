import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/date_parser.dart';
import 'package:campaign_flutter_frontend/core/utils/dev_config.dart';
import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:campaign_flutter_frontend/screens/campaign/create_campaign/widget/additional_details_form_widget.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class CampaignFormDetailsWidget extends StatefulWidget {
  const CampaignFormDetailsWidget({
    super.key,
    required this.formDeatils,
    this.isEditable,
    required this.tacticType,
    this.padding,
    this.isAdminOrManager = false,
    this.bottomWidget,
    this.campaignsForms,
    this.onTapSave,
    this.onCancel,
    this.onEdit,
    this.isLoading = false,
    this.isAdditionalDeatilsEditing = false,
    this.isFromDuplicateCampaign = false,
  });
  final Campaign formDeatils;
  final String? tacticType;
  final bool? isEditable;
  final bool isAdminOrManager;
  final Widget? bottomWidget;
  final EdgeInsetsGeometry? padding;
  final Map<String, Map<String, List<Campaign>>>? campaignsForms;
  final Function(AdditionalCampaignFormDetailsModel)? onTapSave;
  final Function(AdditionalCampaignFormDetailsModel)? onEdit;
  final Function()? onCancel;
  final bool isLoading;
  final bool isAdditionalDeatilsEditing;
  final bool isFromDuplicateCampaign;

  @override
  State<CampaignFormDetailsWidget> createState() =>
      _CampaignFormDetailsWidgetState();
}

class _CampaignFormDetailsWidgetState extends State<CampaignFormDetailsWidget> {
  ValueNotifier<String?> campaignNameValueNotifier = ValueNotifier(null);

  @override
  void initState() {
    campaignNameValueNotifier.value = widget.formDeatils.campaignName;
    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;

    final bool hideDataValidation = componentHideValidation(
      campaignTactic: widget.tacticType,
      emailGroup: widget.formDeatils.emailGroup,
    );

    return Container(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          // Campaign Name and Program Name

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: campaignNameValueNotifier,
                  builder:
                      (final context, final updateCampaignName, final child) {
                    return Text(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      _stringCheck(updateCampaignName),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff282828),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          if (widget.formDeatils.isDuplicateCampaignName == true &&
              !widget.isFromDuplicateCampaign) ...[
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.yellow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Flexible(
                    child: Text(
                      AppStrrings.duplicateCampaignNameAlert,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final String campaignId = widget.formDeatils.id;
                      String baseUrl = DevConfig.redirectUri;
                      if (baseUrl.endsWith('/')) {
                        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
                      }

                      await openUrls(
                        Uri.parse(
                          '$baseUrl/#/duplicate-campaigns-route?campaignId=$campaignId',
                        ),
                      );
                    },
                    child: const Text(
                      AppStrrings.clickHere,
                      style: TextStyle(
                        height: 1.5,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.blueAccent,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                child: Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  AppStrrings.parentProgram,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff282828),
                  ),
                ),
              ),
            ],
          ),

          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.primaryCampaign,
              description: _stringCheck(widget.formDeatils.primaryCampaign),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.topic,
              description: _stringCheck(widget.formDeatils.topic),
            ),
          ),
          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.programImplementation,
              description:
                  _stringCheck(widget.formDeatils.programImplementation),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.programFamily,
              description: _stringCheck(widget.formDeatils.programFamily),
            ),
          ),
          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.parentProgramDescriptor,
              description:
                  _stringCheck(widget.formDeatils.parentProgramDescriptor),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.audience,
              description: _stringCheck(widget.formDeatils.audience),
            ),
          ),

          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.marcomImplementationLead,
              description: _stringCheck(widget.formDeatils.marcomLead),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.mimUser,
              description: _stringCheck(widget.formDeatils.mimUser),
            ),
          ),

          const SizedBox(height: 10),
          const Divider(
            color: Color(0xffDFDFDF),
          ),

          // Tactics

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                child: Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  AppStrrings.tactics,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff282828),
                  ),
                ),
              ),
            ],
          ),

          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.tactic,
              description: _stringCheck(widget.tacticType),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.tacticSubtype,
              description: _stringCheck(widget.formDeatils.tacticSubType),
            ),
          ),

          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.emailGroup,
              description: _stringCheck(widget.formDeatils.emailGroup),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.numberOfTouches,
              description:
                  _stringCheck(widget.formDeatils.numberOfTouches.toString()),
            ),
          ),

          const SizedBox(height: 8),
          if (!((widget.tacticType ?? "").contains("Eloqua Email")))
            _AddionalFormItemWidget(
              title: AppStrrings.canvasType,
              description: _stringCheck(widget.formDeatils.canvasType),
            ),

          const Divider(
            color: Color(0xffDFDFDF),
          ),

          // Region & Country Info

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                child: Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  AppStrrings.regionCountryInfo,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff282828),
                  ),
                ),
              ),
            ],
          ),

          buildResponsiveWidgets(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            _AddionalFormItemWidget(
              title: AppStrrings.region,
              description: _stringCheck(widget.formDeatils.location?.region),
            ),
            _AddionalFormItemWidget(
              title: AppStrrings.country,
              description: _stringCheck(widget.formDeatils.location?.country),
            ),
          ),

          buildResponsiveWidgets2(
            crossAxisAlignment: CrossAxisAlignment.start,
            isMobile,
            widgets: [
              _AddionalFormItemWidget(
                title: AppStrrings.translationRequired,
                description: widget.formDeatils.isTranslationRequired == true
                    ? AppStrrings.yes
                    : AppStrrings.no,
              ),
              if (widget.formDeatils.isTranslationRequired == true)
                _AddionalFormItemWidget(
                  title: AppStrrings.languagesUsedInCampaign,
                  description: _stringCheck(widget.formDeatils.languageUsed),
                ),
            ],
          ),

          const Divider(
            color: Color(0xffDFDFDF),
          ),

          const SizedBox(height: 10),

          // Additional Page
          AdditionalCampaignDetailsViewAndEditWidget(
            isAdditionalDeatilsEditing: widget.isAdditionalDeatilsEditing,
            isLoading: widget.isLoading,
            campaignsForms: widget.campaignsForms,
            formDeatils: widget.formDeatils,
            isEditable: widget.isEditable ?? false,
            additionalFormHideDataValidation: hideDataValidation,
            onChange: (final updateFrom) {
              campaignNameValueNotifier.value = null;
              campaignNameValueNotifier.value = updateFrom.campaignName;
              if (widget.onEdit != null) {
                widget.onEdit!(updateFrom).call();
              }
            },
            onCancelUpdate: () {
              campaignNameValueNotifier.value = null;
              campaignNameValueNotifier.value = widget.formDeatils.campaignName;
              if (widget.onCancel != null) {
                widget.onCancel!().call();
              }
            },
            onTapSave: (final updatedFormData) {
              if (widget.onTapSave != null) {
                widget.onTapSave!(updatedFormData).call();
              }
            },
          ),

          const SizedBox(height: 8),

          if (widget.bottomWidget != null) widget.bottomWidget!,
        ],
      ),
    );
  }
}

class AdditionalCampaignDetailsViewAndEditWidget extends StatefulWidget {
  const AdditionalCampaignDetailsViewAndEditWidget({
    super.key,
    required this.formDeatils,
    required this.isEditable,
    this.additionalFormHideDataValidation = false,
    this.onChange,
    this.onCancelUpdate,
    this.campaignsForms,
    this.onTapSave,
    this.isAdditionalDeatilsEditing = false,
    this.isLoading = false,
  });
  final Campaign formDeatils;
  final bool isEditable;
  final bool additionalFormHideDataValidation;
  final Function(AdditionalCampaignFormDetailsModel)? onChange;
  final Function()? onCancelUpdate;
  final Map<String, Map<String, List<Campaign>>>? campaignsForms;
  final Function(AdditionalCampaignFormDetailsModel)? onTapSave;
  final bool isLoading;
  final bool isAdditionalDeatilsEditing;

  @override
  State<AdditionalCampaignDetailsViewAndEditWidget> createState() =>
      _AdditionalCampaignDetailsViewAndEditWidgetState();
}

class _AdditionalCampaignDetailsViewAndEditWidgetState
    extends State<AdditionalCampaignDetailsViewAndEditWidget> {
  ValueNotifier<bool> isEditModeValueNotifier = ValueNotifier(false);

  ValueNotifier<AdditionalCampaignFormDetailsModel?>
      additionalFormValueNotifier = ValueNotifier(null);

  void formDataUpdateOnUi(final AdditionalCampaignFormDetailsModel data) {
    additionalFormValueNotifier.value = null;
    additionalFormValueNotifier.value = data;
    if (widget.onChange != null) {
      widget.onChange!(additionalFormValueNotifier.value!).call();
    }
  }

  @override
  void initState() {
    additionalFormValueNotifier.value =
        widget.formDeatils.toAdditionalCampaignFormDetailsModel();
    // Campaign name len set
    final int length =
        (80 - (additionalFormValueNotifier.value!.campaignName!.length));
    additionalFormValueNotifier.value!.additionalCampaignDescriptorLimitValue =
        length;
    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(
              child: Text(
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                AppStrrings.additionalCampaignDetails,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff282828),
                ),
              ),
            ),
            widget.isEditable
                ? InkWell(
                    onTap: () {
                      if (widget.isAdditionalDeatilsEditing) {
                        if (widget.onCancelUpdate != null) {
                          widget.onCancelUpdate!().call();
                        }
                        // isEditModeValueNotifier.value = false;
                      } else {
                        if (widget.onChange != null) {
                          widget.onChange!(additionalFormValueNotifier.value!)
                              .call();
                        }
                        // isEditModeValueNotifier.value = true;
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      child: widget.isAdditionalDeatilsEditing
                          ? const Icon(Icons.close)
                          : SvgPicture.asset(
                              AssetsPaths.editPenIconSvg,
                              width: 20,
                              height: 20,
                            ),
                    ),
                  )
                : const SizedBox(),
          ],
        ),
        // Editable Form
        ValueListenableBuilder(
          valueListenable: isEditModeValueNotifier,
          builder: (final context, final isEditModeValueData1, final _) {
            return widget.isAdditionalDeatilsEditing
                ? BlocBuilder<CampaignBloc, CampaignState>(
                    builder: (final context, final campaignState) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder(
                            valueListenable: additionalFormValueNotifier,
                            builder: (
                              final context,
                              final additionalFormData,
                              final _,
                            ) {
                              return AdditionalDetailsForm(
                                isLoading: widget.isLoading,
                                campaignFields: campaignState.campaignFields,
                                previousFormData: widget.formDeatils
                                    .toAdditionalCampaignFormDetailsModel(),
                                tactic: widget.formDeatils.tacticSubType,
                                emailGroup: additionalFormData?.emailGroup,
                                filledCampaignForms: const {},
                                campaignsForms: widget.campaignsForms,
                                filledDetail: additionalFormData!,
                                onChnageOfferType:
                                    (final offerType, final starValue) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;

                                  var updatedOfferTypeStarValue = replaceNth(
                                    oldFormData?.campaignPreview ??
                                        oldFormData?.campaignName ??
                                        '',
                                    "*",
                                    starValue,
                                    2,
                                  );
                                  if (updatedOfferTypeStarValue.length > 80) {
                                    showToast(
                                      msg: AppStrrings.limitNameUpdateOfferType,
                                      webBgColor:
                                          "linear-gradient(to right, #FF0000, #FF0000)",
                                      textColor: Colors.white,
                                    );
                                    return;
                                  }
                                  int trimLen = oldFormData
                                          ?.additionalCampaignDescriptor
                                          ?.length ??
                                      0;
                                  if ((updatedOfferTypeStarValue.length +
                                          trimLen) >
                                      80) {
                                    trimLen =
                                        (80 - updatedOfferTypeStarValue.length);
                                  }
                                  oldFormData?.additionalCampaignDescriptor =
                                      oldFormData.additionalCampaignDescriptor
                                              ?.substring(0, trimLen) ??
                                          "";
                                  updatedOfferTypeStarValue =
                                      updatedOfferTypeStarValue.replaceFirst(
                                    '*',
                                    oldFormData?.additionalCampaignDescriptor
                                            ?.replaceAll(' ', '-')
                                            .toUpperCase()
                                            .substring(0, trimLen) ??
                                        "",
                                  );
                                  oldFormData?.offerType = offerType;
                                  oldFormData?.offerSubtype = null;

                                  // Campaign name update with 80 char
                                  oldFormData?.campaignName =
                                      updatedOfferTypeStarValue;

                                  // Set limit for additional descriptor
                                  final length = (80 -
                                      (oldFormData!.campaignName!.length - 1));
                                  oldFormData
                                          .additionalCampaignDescriptorLimitValue =
                                      length;
                                  formDataUpdateOnUi(oldFormData);
                                },
                                onChnageOfferSubType: (final offerSubType) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.offerSubtype = offerSubType;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageRoutingInstructions: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.routingInstructions = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageProductType: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.productType = value;
                                  oldFormData?.productSubtype = null;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageProductSubtype: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.productSubtype = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageProduct: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.product = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageCampaignSoftware: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.campaignSoftware = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageCampaignServices: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.campaignService = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnagePrimarySalesChannel: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.primarySalesChannel = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageFunnelType: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.funnelType = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnagePlannedStartDate: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.plannedStartDate = value;
                                  oldFormData?.campaignEndDate = null;
                                  oldFormData!.eventEndDate = null;
                                  oldFormData.eventStartDate = null;
                                  formDataUpdateOnUi(oldFormData);
                                },
                                onChnageCustomerviewableCampName:
                                    (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.customerViewableCampName = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageCampaignSummary: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.campaignSummary = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageWebsiteLink: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.websiteLink = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageEventLocation: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.eventLocation = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageEventStartDate: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.eventStartDate = value;
                                  oldFormData?.eventEndDate = null;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageEventEndDate: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.eventEndDate = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChangeCampaignEndDate: (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.campaignEndDate = value;
                                  formDataUpdateOnUi(oldFormData!);
                                },
                                onChnageAdditionalCampaignDescriptor:
                                    (final value) {
                                  final oldFormData =
                                      additionalFormValueNotifier.value;
                                  oldFormData?.additionalCampaignDescriptor =
                                      value;

                                  String? offerTypeStarValue;

                                  if (campaignState
                                      .campaignFields!.offerType!.values!
                                      .containsKey(
                                    oldFormData?.offerType,
                                  )) {
                                    offerTypeStarValue = campaignState
                                        .campaignFields!
                                        .offerType!
                                        .values![oldFormData?.offerType];
                                  }

                                  final String descriptorStarValueUpdated =
                                      (oldFormData?.campaignPreview ?? '')
                                          .replaceFirst(
                                    '*',
                                    value.toUpperCase(),
                                  );

                                  final String offerTypeStarValueUpdated =
                                      descriptorStarValueUpdated.replaceFirst(
                                    '*',
                                    offerTypeStarValue ?? "*",
                                  );
                                  oldFormData?.campaignName =
                                      offerTypeStarValueUpdated
                                          .toUpperCase()
                                          .replaceAll(RegExp(r'\s+'), "-");

                                  final int limit = (80 -
                                      (oldFormData?.campaignName?.length ?? 0));

                                  oldFormData
                                          ?.additionalCampaignDescriptorLimitValue =
                                      (limit +
                                          oldFormData
                                              .additionalCampaignDescriptor!
                                              .length -
                                          1);

                                  formDataUpdateOnUi(oldFormData!);
                                },
                                saveButtonText: " ${AppStrrings.save} ",
                                onTapSave: () {
                                  if (widget.onTapSave != null) {
                                    widget.onTapSave!(
                                      additionalFormValueNotifier.value!,
                                    )
                                        .call();
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      );
                    },
                  )
                // Non-Editable Form
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.offerType,
                          description:
                              _stringCheck(widget.formDeatils.offerType),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.offerSubtype,
                          description:
                              _stringCheck(widget.formDeatils.offerSubType),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.routingInstructions,
                          description: _stringCheck(
                            widget.formDeatils.routingInstructions,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.productType,
                          description: _stringCheck(
                            widget.formDeatils.campaignProduct,
                          ),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.productSubtype,
                          description: _stringCheck(
                            widget.formDeatils.campaignProductSubtype,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.product,
                          description: _stringCheck(widget.formDeatils.product),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.campaignSoftware,
                          description: _stringCheck(
                            widget.formDeatils.campaignSoftware,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.campaignServices,
                          description: _stringCheck(
                            widget.formDeatils.campaignServices,
                          ),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.primarySalesChannel,
                          description: _stringCheck(
                            widget.formDeatils.primarySalesChannel,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.funnelType,
                          description:
                              _stringCheck(widget.formDeatils.funnelType),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.plannedStartDate,
                          description: _stringCheck(
                            widget.formDeatils.plannedStartDate,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.customerViewableCampName,
                          description: _stringCheck(
                            widget.formDeatils.customerViewableCampName,
                          ),
                        ),
                      ),
                      buildResponsiveWidgets(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        _AddionalFormItemWidget(
                          title: AppStrrings.campaignSummary,
                          description: _stringCheck(
                            widget.formDeatils.campaignSummary,
                          ),
                        ),
                        _AddionalFormItemWidget(
                          title: AppStrrings.websiteLink,
                          description:
                              _stringCheck(widget.formDeatils.webSiteLink),
                        ),
                      ),
                      if (widget.additionalFormHideDataValidation)
                        buildResponsiveWidgets(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          isMobile,
                          _AddionalFormItemWidget(
                            title: AppStrrings.eventLocationCityState,
                            description: _stringCheck(
                              widget.formDeatils.eventLocation,
                            ),
                          ),
                          _AddionalFormItemWidget(
                            title: AppStrrings.eventStartDate,
                            description: _stringCheck(
                              widget.formDeatils.eventStartDate,
                            ),
                          ),
                        ),
                      buildResponsiveWidgets2(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        isMobile,
                        widgets: [
                          if (widget.additionalFormHideDataValidation)
                            _AddionalFormItemWidget(
                              title: AppStrrings.eventEndDate,
                              description: _stringCheck(
                                widget.formDeatils.eventEndDate,
                              ),
                            ),
                          _AddionalFormItemWidget(
                            title: AppStrrings.campaignEndDate,
                            description: extractDate(
                              widget.formDeatils.campaignEndDate,
                            ),
                          ),
                        ],
                      ),
                      _AddionalFormItemWidget(
                        title: AppStrrings.additionalCampaignDescriptor,
                        description: _stringCheck(
                          widget.formDeatils.additionalCampaignDescriptor,
                        ),
                      ),
                    ],
                  );
          },
        ),
      ],
    );
  }
}

class _AddionalFormItemWidget extends StatelessWidget {
  const _AddionalFormItemWidget({
    required this.title,
    required this.description,
    // ignore: unused_element_parameter
    this.padding,
  });
  final String title;
  final String description;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.only(left: 0, top: 12, bottom: 12, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Color(0xff767676),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xff212121),
            ),
          ),
        ],
      ),
    );
  }
}

String _stringCheck(final String? value) {
  if (value == null || value == 'null' || value.isEmpty) {
    return '-';
  } else {
    return value;
  }
}
