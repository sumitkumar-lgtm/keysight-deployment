import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart'
    show CampaignFields;
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/form_validator.dart';
import 'package:campaign_flutter_frontend/core/utils/start.dart';
import 'package:campaign_flutter_frontend/core/utils/utils.dart';
import 'package:campaign_flutter_frontend/screens/widgets/common_widgets.dart';
import 'package:campaign_flutter_frontend/screens/widgets/date_time_text_field.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_dropdown.dart';
import 'package:campaign_flutter_frontend/screens/widgets/primary_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AdditionalDetailsForm extends StatefulWidget {
  const AdditionalDetailsForm({
    super.key,
    required this.isLoading,
    this.readOnly = false,
    this.campaignName,
    this.tactic,
    this.emailGroup,
    this.previousFormData,
    required this.campaignFields,
    required this.filledCampaignForms,
    required this.filledDetail,
    required this.onChnageOfferType,
    required this.onChnageOfferSubType,
    required this.onChnageRoutingInstructions,
    required this.onChnageProductType,
    required this.onChnageProductSubtype,
    required this.onChnageProduct,
    required this.onChnageCampaignSoftware,
    required this.onChnageCampaignServices,
    required this.onChnagePrimarySalesChannel,
    required this.onChnageFunnelType,
    required this.onChnagePlannedStartDate,
    required this.onChnageCustomerviewableCampName,
    required this.onChnageCampaignSummary,
    required this.onChnageWebsiteLink,
    required this.onChnageEventLocation,
    required this.onChnageEventStartDate,
    required this.onChnageEventEndDate,
    required this.onChangeCampaignEndDate,
    required this.onChnageAdditionalCampaignDescriptor,
    this.campaignsForms,
    required this.onTapSave,
    this.saveButtonText,
  });

  final String? campaignName;
  final String? tactic;
  final String? emailGroup;
  final CampaignFields? campaignFields;
  final AdditionalCampaignFormDetailsModel filledDetail;
  final AdditionalCampaignFormDetailsModel? previousFormData;
  final Map<String, List<AdditionalCampaignFormDetailsModel>>
      filledCampaignForms;
  final Map<String, Map<String, List<Campaign>>>? campaignsForms;
  final bool isLoading;
  final bool readOnly;
  final Function(String, String) onChnageOfferType;
  final Function(String) onChnageOfferSubType;
  final Function(String) onChnageRoutingInstructions;
  final Function(String) onChnageProductType;
  final Function(String) onChnageProductSubtype;
  final Function(String) onChnageProduct;
  final Function(String) onChnageCampaignSoftware;
  final Function(String) onChnageCampaignServices;
  final Function(String) onChnagePrimarySalesChannel;
  final Function(String) onChnageFunnelType;
  final Function(String) onChnagePlannedStartDate;
  final Function(String) onChnageCustomerviewableCampName;
  final Function(String) onChnageCampaignSummary;
  final Function(String) onChnageWebsiteLink;
  final Function(String) onChnageEventLocation;
  final Function(String) onChnageEventStartDate;
  final Function(String) onChnageEventEndDate;
  final Function(String) onChnageAdditionalCampaignDescriptor;
  final Function(String) onChangeCampaignEndDate;
  final Function() onTapSave;
  final String? saveButtonText;

  @override
  State<AdditionalDetailsForm> createState() => _AdditionalDetailsFormState();
}

class _AdditionalDetailsFormState extends State<AdditionalDetailsForm> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(final BuildContext context) {
    final isMobile = context.screenWidth < 1000;
    final bool hideValidation = componentHideValidation(
      campaignTactic: widget.tactic,
      emailGroup: widget.emailGroup,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.campaignName != null) const SizedBox(height: 10),
          if (widget.campaignName != null)
            const Text(
              AppStrrings.campaignName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w300,
                color: Color(0xff767676),
              ),
            ),
          if (widget.campaignName != null) const SizedBox(width: 8),
          if (widget.campaignName != null)
            Text(
              widget.campaignName!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xff282828),
              ),
            ),

          if (widget.campaignName != null) const SizedBox(height: 20),
          if (widget.campaignName != null)
            Row(
              children: [
                Container(
                  width: 10,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xff606060),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  AppStrrings.additionalCampaignDetails,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff606060),
                  ),
                ),
              ],
            ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.offerType?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.offerType?.isRequired == false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAOfferType;
                    }
                    return null;
                  },
                  value: widget.filledDetail.offerType,
                  label:
                      '${AppStrrings.offerType} ${star(widget.campaignFields?.offerType?.isRequired)} ',
                  description: widget.campaignFields?.offerType?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForOfferType,
                  items:
                      widget.campaignFields?.offerType?.values?.keys.toList() ??
                          [],
                  onChanged: (final key) {
                    if (key != null) {
                      final value =
                          "${widget.campaignFields?.offerType?.values?[key]}";

                      widget.onChnageOfferType(key, value);
                    }
                  },
                ),
              if (widget.campaignFields?.offerSubType?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.offerSubType?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAOfferSubtype;
                    }
                    return null;
                  },
                  value: widget.filledDetail.offerSubtype,
                  label:
                      '${AppStrrings.offerSubtype} ${star(widget.campaignFields?.offerSubType?.isRequired)} ',
                  description:
                      widget.campaignFields?.offerSubtype?.description ??
                          AppStrrings.thisIsAnAnnotationTooltipForOfferSubtype,
                  items: widget.campaignFields?.offerTypeToSubTypes != null &&
                          widget.campaignFields!.offerTypeToSubTypes!.values!
                              .containsKey("${widget.filledDetail.offerType}")
                      ? widget.campaignFields!.offerTypeToSubTypes!
                          .values!["${widget.filledDetail.offerType}"]!
                          .toList()
                      : [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageOfferSubType(value);
                    }
                  },
                ),
            ],
          ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.routingInstructions?.isInclude == true)
                PrimaryTextField2(
                  readOnly: widget.readOnly,
                  initialValue: widget.filledDetail.routingInstructions,
                  hintText:
                      "${AppStrrings.routingInstructions} ${star(widget.campaignFields?.routingInstructions?.isRequired)} ",
                  description:
                      widget.campaignFields?.routingInstructions?.description,
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageRoutingInstructions(value);
                    }
                  },
                  validator: (final value) {
                    if (widget
                            .campaignFields!.routingInstructions?.isRequired ==
                        false) {
                      return null;
                    }
                    if (value == null || value.trim().isEmpty) {
                      return AppStrrings.pleaseEnterARoutingInstructions;
                    }

                    return null;
                  },
                ),
              if (widget.campaignFields?.campaignProduct?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.campaignProduct?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAProductType;
                    }
                    return null;
                  },
                  value: widget.filledDetail.productType,
                  label:
                      '${AppStrrings.productType} ${star(widget.campaignFields?.campaignProduct?.isRequired)} ',
                  description:
                      widget.campaignFields?.campaignProduct?.description ??
                          AppStrrings.thisIsAnAnnotationTooltipForProductType,
                  items: widget.campaignFields?.campaignProducts?.values?.keys
                          .toList() ??
                      [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageProductType(value);
                    }
                  },
                ),
            ],
          ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.campaignProductSubtype?.isInclude ==
                  true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.campaignProductSubtype
                            ?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAProductSubtype;
                    }
                    return null;
                  },
                  value: widget.filledDetail.productSubtype,
                  label:
                      '${AppStrrings.productSubtype} ${star(widget.campaignFields?.campaignProductSubtype?.isRequired)} ',
                  description: widget.campaignFields?.campaignProductSubtype
                          ?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForProductSubtype,
                  items: widget.campaignFields?.campaignProducts?.values
                              ?.containsKey(
                            widget.filledDetail.productType,
                          ) ==
                          true
                      ? (widget.campaignFields?.campaignProducts
                              ?.values?[widget.filledDetail.productType] ??
                          [])
                      : [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageProductSubtype(value);
                    }
                  },
                ),
              if (widget.campaignFields?.product?.isInclude == true)
                PrimaryTextField2(
                  readOnly: widget.readOnly,
                  initialValue: widget.filledDetail.product,
                  hintText:
                      "${AppStrrings.product} ${star(widget.campaignFields?.product?.isRequired)} ",
                  description: widget.campaignFields?.product?.description,
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageProduct(value);
                    }
                  },
                  validator: (final value) {
                    if (widget.campaignFields?.product?.isRequired == false) {
                      return null;
                    }
                    if (value == null || value.trim().isEmpty) {
                      return AppStrrings.pleaseEnterAProduct;
                    }

                    return null;
                  },
                ),
            ],
          ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.campaignSoftware?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.campaignSoftware?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectACampaignSoftware;
                    }
                    return null;
                  },
                  value: widget.filledDetail.campaignSoftware,
                  label:
                      '${AppStrrings.campaignSoftware} ${star(widget.campaignFields?.campaignSoftware?.isRequired)} ',
                  description: widget
                          .campaignFields?.campaignSoftware?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForCampaignSoftware,
                  items: widget.campaignFields?.campaignSoftware?.values
                          ?.toList() ??
                      [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageCampaignSoftware(value);
                    }
                  },
                ),
              if (widget.campaignFields?.campaignServices?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.campaignServices?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectACampaignServices;
                    }
                    return null;
                  },
                  value: widget.filledDetail.campaignService,
                  label:
                      '${AppStrrings.campaignServices} ${star(widget.campaignFields?.campaignServices?.isRequired)} ',
                  description: widget
                          .campaignFields?.campaignServices?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForCampaignServices,
                  items: widget.campaignFields?.campaignServices?.values
                          ?.toList() ??
                      [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageCampaignServices(value);
                    }
                  },
                ),
            ],
          ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.primarySalesChannel?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget
                            .campaignFields?.primarySalesChannel?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAPrimarySalesChannel;
                    }
                    return null;
                  },
                  value: widget.filledDetail.primarySalesChannel,
                  label:
                      '${AppStrrings.primarySalesChannel} ${star(widget.campaignFields?.primarySalesChannel?.isRequired)} ',
                  description:
                      widget.campaignFields?.primarySalesChannel?.description ??
                          AppStrrings
                              .thisIsAnAnnotationTooltipForPrimarySalesChannel,
                  items: widget.campaignFields?.primarySalesChannel?.values
                          ?.toList() ??
                      [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnagePrimarySalesChannel(value);
                    }
                  },
                ),
              if (widget.campaignFields?.funnelType?.isInclude == true)
                PrimaryDropdown(
                  disabled: widget.readOnly,
                  validator: (final val) {
                    if (widget.campaignFields?.funnelType?.isRequired ==
                        false) {
                      return null;
                    }
                    if (val == null || val.isEmpty) {
                      return AppStrrings.pleaseSelectAFunnelType;
                    }
                    return null;
                  },
                  value: widget.filledDetail.funnelType,
                  label:
                      '${AppStrrings.funnelType} ${star(widget.campaignFields?.funnelType?.isRequired)} ',
                  description: widget.campaignFields?.funnelType?.description ??
                      AppStrrings.thisIsAnAnnotationTooltipForFunnelType,
                  items:
                      widget.campaignFields?.funnelType?.values?.toList() ?? [],
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageFunnelType(value);
                    }
                  },
                ),
            ],
          ),

          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              if (widget.campaignFields?.plannedStartDate?.isInclude == true)
                DateTimeTextField(
                  disabled: widget.readOnly,
                  initialDate:
                      _customDateParser(widget.filledDetail.plannedStartDate),
                  firstDate: widget.previousFormData == null
                      ? null
                      : _customDateParser(
                          widget.previousFormData?.plannedStartDate,
                        ),
                  label:
                      '${AppStrrings.plannedStartDate} ${star(widget.campaignFields?.plannedStartDate?.isRequired)} ',
                  description:
                      widget.campaignFields?.plannedStartDate?.description,
                  type: DateTimeType.date,
                  onChnage: (final value) {
                    widget.onChnagePlannedStartDate(value);
                  },
                  validator: (final v) {
                    if (widget.campaignFields?.plannedStartDate?.isRequired ==
                        false) {
                      return null;
                    }
                    if (v == null || v.isEmpty) {
                      return AppStrrings.pleaseChooseAStartDate;
                    }
                    return null;
                  },
                ),
              if (widget.campaignFields?.customerViewableCampName?.isInclude ==
                  true)
                PrimaryTextField2(
                  readOnly: widget.readOnly,
                  initialValue: widget.filledDetail.customerViewableCampName,
                  hintText:
                      '${AppStrrings.customerViewableCampaignName} ${star(widget.campaignFields?.customerViewableCampName?.isRequired)} ',
                  description: widget
                      .campaignFields?.customerViewableCampName?.description,
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageCustomerviewableCampName(value);
                    }
                  },
                  validator: (final value) {
                    if (widget.campaignFields?.customerViewableCampName
                            ?.isRequired ==
                        false) {
                      return null;
                    }
                    if (value == null || value.trim().isEmpty) {
                      return AppStrrings
                          .pleaseEnterACustomerViewableCampaignName;
                    }

                    return null;
                  },
                ),
            ],
          ),
          if (widget.campaignFields?.campaignSummary?.isInclude == true)
            const SizedBox(height: 16),
          if (widget.campaignFields?.campaignSummary?.isInclude == true)
            PrimaryTextField2(
              readOnly: widget.readOnly,
              initialValue: widget.filledDetail.campaignSummary,
              hintText:
                  '${AppStrrings.campaignSummary} ${star(widget.campaignFields?.campaignSummary?.isRequired)} ',
              description: widget.campaignFields?.campaignSummary?.description,
              onChanged: (final value) {
                if (value != null) {
                  widget.onChnageCampaignSummary(value);
                }
              },
              validator: (final value) {
                if (widget.campaignFields?.campaignSummary?.isRequired ==
                    false) {
                  return null;
                }
                if (value == null || value.trim().isEmpty) {
                  return AppStrrings.pleaseEnterACampaignSummary;
                }

                return null;
              },
            ),

          if (widget.campaignFields?.eventLocationCityState?.isInclude == true)
            const SizedBox(height: 16),

          if (widget.campaignFields?.eventLocationCityState?.isInclude == true)
            if (hideValidation)
              PrimaryTextField2(
                readOnly: widget.readOnly,
                initialValue: widget.filledDetail.eventLocation,
                hintText:
                    '${AppStrrings.eventLocationCityState} ${star(widget.campaignFields?.eventLocationCityState?.isRequired)} ',
                description:
                    widget.campaignFields?.eventLocationCityState?.description,
                onChanged: (final value) {
                  if (value != null) {
                    widget.onChnageEventLocation(value);
                  }
                },
                validator: (final value) {
                  if (widget
                          .campaignFields?.eventLocationCityState?.isRequired ==
                      false) {
                    return null;
                  }
                  if (value == null || value.trim().isEmpty) {
                    return AppStrrings.pleaseEnterAEventLocationCityState;
                  }

                  return null;
                },
              ),
          // Event Start Date & End Date

          if (widget.campaignFields?.eventStartDate?.isInclude == true)
            if (hideValidation)
              buildResponsiveWidgets2(
                isMobile,
                margin: const EdgeInsets.only(top: 16),
                widgets: [
                  if (widget.campaignFields?.eventStartDate?.isInclude == true)
                    DateTimeTextField(
                      disabled: widget.readOnly,
                      initialDate: _customDateParser(
                        widget.filledDetail.eventStartDate,
                      ),
                      label:
                          '${AppStrrings.eventStartDate} ${star(widget.campaignFields?.eventStartDate?.isRequired)} ',
                      description:
                          widget.campaignFields?.eventStartDate?.description,
                      firstDate: _customDateParser(
                            widget.filledDetail.plannedStartDate,
                          ) ??
                          DateTime.now(),
                      type: DateTimeType.date,
                      validator: (final v) {
                        final plannedStartStr =
                            widget.filledDetail.plannedStartDate;

                        if (v != null && v.isNotEmpty) {
                          final selectedStartDate = DateTime.tryParse(v);
                          final plannedStartDate = plannedStartStr != null
                              ? DateTime.tryParse(plannedStartStr)
                              : null;

                          if (selectedStartDate == null) {
                            return AppStrrings.invalidStartDateFormat;
                          }

                          if (plannedStartDate != null &&
                              selectedStartDate.isBefore(plannedStartDate)) {
                            return AppStrrings
                                .startDateCannotBeBeforePlannedStartDate;
                          }
                        }

                        if (widget.campaignFields?.eventStartDate?.isRequired ==
                            false) {
                          return null;
                        }

                        if (v == null || v.isEmpty) {
                          return AppStrrings.pleaseChooseAStartDate;
                        }

                        final selectedStartDate = DateTime.tryParse(v);
                        final plannedStartDate = plannedStartStr != null
                            ? DateTime.tryParse(plannedStartStr)
                            : null;

                        if (selectedStartDate == null) {
                          return AppStrrings.invalidStartDateFormat;
                        }

                        if (plannedStartDate != null &&
                            selectedStartDate.isBefore(plannedStartDate)) {
                          return AppStrrings
                              .startDateCannotBeBeforePlannedStartDate;
                        }

                        return null;
                      },
                      onChnage: (final value) {
                        widget.onChnageEventStartDate(value);
                      },
                    ),

                  // EndDate
                  if (widget.campaignFields?.eventEndDate?.isInclude == true)
                    DateTimeTextField(
                      disabled: widget.readOnly,
                      initialDate:
                          _customDateParser(widget.filledDetail.eventEndDate),
                      label:
                          '${AppStrrings.eventEndDate} ${star(widget.campaignFields?.eventEndDate?.isRequired)} ',
                      description:
                          widget.campaignFields?.eventEndDate?.description,
                      type: DateTimeType.date,
                      firstDate: _customDateParser(
                            widget.filledDetail.eventStartDate,
                          ) ??
                          DateTime.now(),
                      validator: (final v) {
                        final startDateStr = widget.filledDetail.eventStartDate;
                        final plannedStartStr =
                            widget.filledDetail.plannedStartDate;
                        if (v != null && v.isNotEmpty) {
                          final startDate =
                              DateTime.tryParse(startDateStr ?? "");
                          final endDate = DateTime.tryParse(v);
                          final plannedStartDate =
                              _customDateParser(plannedStartStr);

                          if (startDate == null || endDate == null) {
                            return AppStrrings.invalidDateFormat;
                          }

                          if (endDate.isBefore(startDate)) {
                            return AppStrrings.endDateCannotBeBeforeStartDate;
                          }

                          if (plannedStartDate != null &&
                              (startDate.isBefore(plannedStartDate) ||
                                  endDate.isBefore(plannedStartDate))) {
                            return AppStrrings
                                .eventDatesCannotBeBeforeThePlannedStartDate;
                          }
                        }
                        if (widget.campaignFields?.eventEndDate?.isRequired ==
                            false) {
                          return null;
                        }

                        if (startDateStr == null || startDateStr.isEmpty) {
                          return AppStrrings.pleaseChooseAStartDateFirst;
                        }

                        if (v == null || v.isEmpty) {
                          return AppStrrings.pleaseChooseAnEndDate;
                        }

                        final startDate = DateTime.tryParse(startDateStr);
                        final endDate = DateTime.tryParse(v);
                        final plannedStartDate =
                            _customDateParser(plannedStartStr);

                        if (startDate == null || endDate == null) {
                          return AppStrrings.invalidDateFormat;
                        }

                        if (endDate.isBefore(startDate)) {
                          return AppStrrings.endDateCannotBeBeforeStartDate;
                        }

                        if (plannedStartDate != null &&
                            (startDate.isBefore(plannedStartDate) ||
                                endDate.isBefore(plannedStartDate))) {
                          return AppStrrings
                              .eventDatesCannotBeBeforeThePlannedStartDate;
                        }

                        return null;
                      },
                      onChnage: (final value) {
                        widget.onChnageEventEndDate(value);
                      },
                    ),
                ],
              ),

          // Camp end date and descriptor
          buildResponsiveWidgets2(
            isMobile,
            margin: const EdgeInsets.only(top: 16),
            widgets: [
              // Campaign End Date

              if (widget.campaignFields?.campaignEndDate?.isInclude == true)
                DateTimeTextField(
                  disabled: widget.readOnly,
                  initialDate:
                      _customDateParser(widget.filledDetail.campaignEndDate),
                  label:
                      '${AppStrrings.campaignEndDate} ${star(widget.campaignFields?.campaignEndDate?.isRequired)} ',
                  description:
                      widget.campaignFields?.campaignEndDate?.description,
                  type: DateTimeType.date,
                  firstDate:
                      _customDateParser(widget.filledDetail.eventStartDate) ??
                          _customDateParser(
                            widget.filledDetail.plannedStartDate,
                          ) ??
                          DateTime.now(),
                  validator: (final v) {
                    if (v != null && v.isNotEmpty) {
                      final campEndDate = DateTime.tryParse(v);

                      final plannedStartDate =
                          widget.filledDetail.plannedStartDate != null
                              ? DateTime.tryParse(
                                  widget.filledDetail.plannedStartDate!,
                                )
                              : null;
                      final eventStartDate =
                          widget.filledDetail.eventStartDate != null
                              ? DateTime.tryParse(
                                  widget.filledDetail.eventStartDate!,
                                )
                              : null;

                      // ✅ Always validate if campaignEndDate is before plannedStart or eventEnd
                      if (plannedStartDate != null &&
                          campEndDate!.isBefore(plannedStartDate)) {
                        return AppStrrings
                            .campaignEndDateCannotBeBeforePlannedStartDate;
                      }

                      if (eventStartDate != null &&
                          campEndDate!.isBefore(eventStartDate)) {
                        return AppStrrings
                            .campaignEndDateCannotBeBeforeEventEndDate;
                      }
                    }

                    // Required check
                    if (widget.campaignFields?.campaignEndDate?.isRequired ==
                        false) {
                      return null;
                    }
                    final value = v?.trim();

                    if (value == null || value.isEmpty) {
                      return AppStrrings.pleaseChooseACampaignEndDate;
                    }

                    final plannedStartDate =
                        widget.filledDetail.plannedStartDate != null
                            ? DateTime.tryParse(
                                widget.filledDetail.plannedStartDate!,
                              )
                            : null;
                    final eventEndDate = widget.filledDetail.eventEndDate !=
                            null
                        ? DateTime.tryParse(widget.filledDetail.eventEndDate!)
                        : null;

                    // hideValidation path
                    if (hideValidation == false) {
                      if (plannedStartDate == null) {
                        return AppStrrings.pleaseChooseAPlannedStartDateFirst;
                      }
                    } else {
                      if (eventEndDate == null) {
                        return AppStrrings.pleaseChooseAnEndDateFirst;
                      }
                    }

                    return null;
                  },
                  onChnage: (final value) {
                    widget.onChangeCampaignEndDate(value);
                  },
                ),
              if (widget.campaignFields?.websiteLink?.isInclude == true)
                PrimaryTextField2(
                  readOnly: widget.readOnly,
                  initialValue: widget.filledDetail.websiteLink,
                  hintText:
                      '${AppStrrings.websiteLink} ${star(widget.campaignFields?.websiteLink?.isRequired)} ',
                  description: widget.campaignFields?.websiteLink?.description,
                  onChanged: (final value) {
                    if (value != null) {
                      widget.onChnageWebsiteLink(value);
                    }
                  },
                  validator: (final value) {
                    if (widget.campaignFields?.websiteLink?.isRequired ==
                        false) {
                      return null;
                    }
                    if ((value != null && value.trim().isNotEmpty) &&
                        !FormValidator.isValidUrl(value.trim())) {
                      return AppStrrings.pleaseEnterAValidUrlHttpOrHttps;
                    }

                    return null;
                  },
                ),
            ],
          ),
          if (widget.campaignFields?.additionalCampaignDescriptor?.isInclude ==
              true)
            const SizedBox(height: 16),
          if (widget.campaignFields?.additionalCampaignDescriptor?.isInclude ==
              true)
            PrimaryTextField3(
              readOnly: widget.readOnly,
              disabled: ((widget.filledDetail
                                      .additionalCampaignDescriptorLimitValue ??
                                  0) >
                              0
                          ? widget.filledDetail
                              .additionalCampaignDescriptorLimitValue
                          : 0) ==
                      0
                  ? true
                  : false,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  (widget.filledDetail.additionalCampaignDescriptorLimitValue ??
                              0) >
                          0
                      ? widget
                          .filledDetail.additionalCampaignDescriptorLimitValue
                      : 1,
                ),
              ],
              initialValue: widget.filledDetail.additionalCampaignDescriptor,
              hintText:
                  '${AppStrrings.additionalCampaignDescriptor} ${(widget.campaignFields?.additionalCampaignDescriptor?.isRequired == true) ? '*' : ''} ',
              description: widget
                  .campaignFields?.additionalCampaignDescriptor?.description,
              // for future use of ai.
              // action: TextButton.icon(
              //   onPressed: () {
              //     widget.onChnageAdditionalCampaignDescriptor(
              //       generateShortName(
              //         widget.filledDetail.customerViewableCampName ?? 'camp',
              //         widget.filledDetail.campaignSummary ?? 'summary',
              //         maxLength: 5,
              //       ),
              //     );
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
              onChanged: (final value) {
                if (value != null) {
                  widget.onChnageAdditionalCampaignDescriptor(value);
                }
              },
              validator: (final value) {
                if (widget.campaignFields?.additionalCampaignDescriptor
                        ?.isRequired ==
                    false) {
                  return null;
                }
                if ((widget.filledDetail.campaignName ?? '').length > 80) {
                  return AppStrrings.campaignNameMustBe80CharactersOrFewer;
                } else if (value == null || value.trim().isEmpty) {
                  return AppStrrings.pleaseEnterAAdditionalCampaignDescriptor;
                }

                return null;
              },
            ),

          // Save and continue button

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  if (widget.readOnly == true) {
                    return;
                  }
                  if (widget.isLoading == false &&
                      _formKey.currentState?.validate() != false) {
                    widget.onTapSave();
                  }
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Text(
                    widget.isLoading
                        ? AppStrrings.loading3Dot
                        : widget.saveButtonText ?? AppStrrings.saveContinue,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ZeroInputBlocker extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    final TextEditingValue oldValue,
    final TextEditingValue newValue,
  ) {
    // Disallow any input (keeps old value)
    return oldValue;
  }
}

// ignore: body_might_complete_normally_nullable
DateTime? _customDateParser(final dynamic dateTime) {
  try {
    return (dateTime != null && dateTime != "")
        ? DateTime.tryParse(dateTime)
        : null;
  } on Exception catch (_) {
    return null;
  }
}

bool componentHideValidation({
  required final String? campaignTactic,
  required final String? emailGroup,
}) {
  // Hide Event Start Date - End Date, Location

  if (campaignTactic != null) {
    final String tactic = campaignTactic.toLowerCase().trim();

    if (tactic.contains("keysight event") ||
        tactic.contains("partner event") ||
        tactic.contains("third party event")) {
      return true;
    }
  }

  if (emailGroup != null && emailGroup.toLowerCase().trim() == "webinar") {
    return true;
  }
  return false;
}
