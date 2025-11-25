import 'package:campaign_flutter_frontend/core/models/campaign/campaign_fields_response.dart';
import 'package:flutter/material.dart';

class AdditionalCampaignFormDetailsModel {
  AdditionalCampaignFormDetailsModel({
    this.campaignId,
    this.campaignName,
    this.campaignNameWithAsterisk,
    this.offerType,
    this.offerTypeAsteriskValue,
    this.offerSubtype,
    this.routingInstructions,
    this.productType,
    this.productSubtype,
    this.product,
    this.campaignSoftware = "Not Applicable",
    this.campaignService = "Not Applicable",
    this.primarySalesChannel,
    this.funnelType,
    this.plannedStartDate,
    this.customerViewableCampName,
    this.campaignSummary,
    this.websiteLink,
    this.eventLocation,
    this.eventStartDate,
    this.eventEndDate,
    this.additionalCampaignDescriptor,
    this.additionalCampaignDescriptorAsteriskValue,
    this.additionalCampaignDescriptorLimitValue,
    this.emailGroup,
    this.campaignEndDate,
    this.isAdditionalFieldAdded,
    this.campaignPreview,
  });

  String? campaignId;
  String? campaignName;
  String? campaignNameWithAsterisk;
  String? offerType;
  String? offerTypeAsteriskValue;
  String? offerSubtype;
  String? routingInstructions;
  String? productType;
  String? productSubtype;
  String? product;
  String? campaignSoftware;
  String? campaignService;
  String? primarySalesChannel;
  String? funnelType;
  String? plannedStartDate;
  String? customerViewableCampName;
  String? campaignSummary;
  String? websiteLink;
  String? eventLocation;
  String? eventStartDate;
  String? eventEndDate;
  String? additionalCampaignDescriptor;
  String? additionalCampaignDescriptorAsteriskValue;
  int? additionalCampaignDescriptorLimitValue;
  String? emailGroup;
  String? campaignEndDate;
  bool? isAdditionalFieldAdded;
  String? campaignPreview;

  void updateWithNonNulls(final AdditionalCampaignFormDetailsModel other) {
    if (other.campaignId != null) campaignId = other.campaignId;
    if (other.campaignNameWithAsterisk != null) {
      campaignNameWithAsterisk = other.campaignNameWithAsterisk;
    }

    if (other.campaignName != null) campaignName = other.campaignName;
    if (other.offerType != null) offerType = other.offerType;

    offerSubtype = other.offerSubtype;
    if (other.routingInstructions != null) {
      routingInstructions = other.routingInstructions;
    }
    if (other.offerTypeAsteriskValue != null) {
      offerTypeAsteriskValue = other.offerTypeAsteriskValue;
    }
    if (other.productType != null) productType = other.productType;
    if (other.productSubtype != null) productSubtype = other.productSubtype;
    if (other.product != null) product = other.product;
    if (other.campaignSoftware != null) {
      campaignSoftware = other.campaignSoftware;
    }
    if (other.campaignService != null) campaignService = other.campaignService;
    if (other.primarySalesChannel != null) {
      primarySalesChannel = other.primarySalesChannel;
    }
    if (other.funnelType != null) funnelType = other.funnelType;
    if (other.plannedStartDate != null) {
      plannedStartDate = other.plannedStartDate;
    }
    if (other.customerViewableCampName != null) {
      customerViewableCampName = other.customerViewableCampName;
    }
    if (other.campaignSummary != null) campaignSummary = other.campaignSummary;
    if (other.websiteLink != null) websiteLink = other.websiteLink;
    if (other.eventLocation != null) eventLocation = other.eventLocation;
    if (other.eventStartDate != null) eventStartDate = other.eventStartDate;
    if (other.eventEndDate != null) eventEndDate = other.eventEndDate;
    if (other.additionalCampaignDescriptor != null) {
      additionalCampaignDescriptor = other.additionalCampaignDescriptor;
    }
    if (other.additionalCampaignDescriptorAsteriskValue != null) {
      additionalCampaignDescriptorAsteriskValue =
          other.additionalCampaignDescriptorAsteriskValue;
    }

    if (other.emailGroup != null) emailGroup = other.emailGroup;
    if (other.campaignEndDate != null) campaignEndDate = other.campaignEndDate;

    additionalCampaignDescriptorLimitValue =
        other.additionalCampaignDescriptorLimitValue;
    if (other.isAdditionalFieldAdded != null) {
      isAdditionalFieldAdded = other.isAdditionalFieldAdded;
    }
    if (other.campaignPreview != null) {
      campaignPreview = other.campaignPreview;
    }
  }

  AdditionalCampaignFormDetailsModel clone({
    final bool forCopyAdditionalCampaignDescriptor = true,
    final bool forCopyAdditionalCampaignDescriptorLimit = true,
    final bool forCopyEventLocation = true,
    final bool forCopyEventStartDate = true,
    final bool forCopyEventEndDate = true,
  }) {
    return AdditionalCampaignFormDetailsModel(
      offerType: offerType,
      offerSubtype: offerSubtype,
      offerTypeAsteriskValue: offerTypeAsteriskValue,
      additionalCampaignDescriptorAsteriskValue:
          additionalCampaignDescriptorAsteriskValue,
      routingInstructions: routingInstructions,
      productType: productType,
      productSubtype: productSubtype,
      product: product,
      campaignSoftware: campaignSoftware,
      campaignService: campaignService,
      primarySalesChannel: primarySalesChannel,
      funnelType: funnelType,
      plannedStartDate: plannedStartDate,
      customerViewableCampName: customerViewableCampName,
      campaignSummary: campaignSummary,
      websiteLink: websiteLink,
      eventLocation: forCopyEventLocation ? eventLocation : null,
      eventStartDate: forCopyEventStartDate ? eventStartDate : null,
      eventEndDate: forCopyEventEndDate ? eventEndDate : null,
      additionalCampaignDescriptor: forCopyAdditionalCampaignDescriptor
          ? additionalCampaignDescriptor
          : null,
      campaignEndDate: campaignEndDate,
      additionalCampaignDescriptorLimitValue:
          forCopyAdditionalCampaignDescriptorLimit
              ? additionalCampaignDescriptorLimitValue
              : null,
    );
  }

  Map<String, dynamic> toPayloadJson({final bool idAllowed = true}) {
    final validationPattern = ["null", "-"];
    return {
      if (idAllowed) '_id': campaignId ?? '',
      if (isAllowedValue(campaignName, validationPattern))
        'campaignName': campaignName ?? '',
      if (isAllowedValue(product, validationPattern)) 'product': product ?? '',
      if (isAllowedValue(offerType, validationPattern))
        'offerType': offerType ?? '',
      if (isAllowedValue(productType, validationPattern))
        'campaignProduct': productType ?? '',
      if (isAllowedValue(offerSubtype, validationPattern))
        'offerSubType': offerSubtype ?? '',
      if (isAllowedValue(productSubtype, validationPattern))
        'campaignProductSubtype': productSubtype ?? '',
      if (isAllowedValue(primarySalesChannel, validationPattern))
        'primarySalesChannel': primarySalesChannel ?? '',
      if (isAllowedValue(emailGroup, validationPattern))
        'emailGroup': emailGroup ?? '',
      if (isAllowedValue(funnelType, validationPattern))
        'funnelType': funnelType ?? '',
      if (isAllowedValue(campaignService, validationPattern))
        'campaignServices': campaignService ?? '',
      if (isAllowedValue(campaignSoftware, validationPattern))
        'campaignSoftware': campaignSoftware ?? '',
      if (isAllowedValue(campaignSummary, validationPattern))
        'campaignSummary': campaignSummary ?? '',
      if (isAllowedValue(routingInstructions, validationPattern))
        'routingInstructions': routingInstructions ?? '',
      if (isAllowedValue(plannedStartDate, validationPattern))
        'plannedStartDate': plannedStartDate ?? '',
      if (isAllowedValue(customerViewableCampName, validationPattern))
        'customerViewableCampName': customerViewableCampName ?? '',
      if (isAllowedValue(websiteLink, ["null", "-", "https://"]))
        'webSiteLink': websiteLink ?? '',
      if (isAllowedValue(eventLocation, validationPattern))
        'eventLocation': eventLocation ?? '',
      if (isAllowedValue(eventStartDate, validationPattern))
        'eventStartDate': eventStartDate ?? '',
      if (isAllowedValue(eventEndDate, validationPattern))
        'eventEndDate': eventEndDate ?? '',
      if (isAllowedValue(additionalCampaignDescriptor, validationPattern))
        'additionalCampaignDescriptor': additionalCampaignDescriptor ?? '',
      if (isAllowedValue(campaignEndDate, validationPattern))
        'campaignEndDate': campaignEndDate,
    };
  }

  bool isAllowedValue(final dynamic data, final List<String> validations) {
    if (validations.isEmpty) return false;

    // If data matches ANY invalid value, return false
    for (final invalid in validations) {
      if ("$data" == invalid) {
        return false;
      }
    }

    return true; // data did not match any invalid values
  }

  bool validateIsNotEmpty({required final CampaignFields? campaignFields}) {
    final validationPattern = ["null", "", "-"];

    if (campaignFields == null) return true; // nothing to validate

    // Collect all validations
    final validations = <bool>[
      // 1
      if (campaignFields.offerType?.isInclude == true &&
          campaignFields.offerType?.isRequired == true)
        isAllowedValue(offerType, validationPattern),
      // 2
      if (campaignFields.offerSubtype?.isInclude == true &&
          campaignFields.offerSubtype?.isRequired == true)
        isAllowedValue(offerSubtype, validationPattern),
      // 3
      if (campaignFields.routingInstructions?.isInclude == true &&
          campaignFields.routingInstructions?.isRequired == true)
        isAllowedValue(routingInstructions, validationPattern),
      // 4
      if (campaignFields.campaignProduct?.isInclude == true &&
          campaignFields.campaignProduct?.isRequired == true)
        isAllowedValue(productType, validationPattern),
      //5
      if (campaignFields.campaignProductSubtype?.isInclude == true &&
          campaignFields.campaignProductSubtype?.isRequired == true)
        isAllowedValue(productSubtype, validationPattern),
      // 6
      if (campaignFields.product?.isInclude == true &&
          campaignFields.product?.isRequired == true)
        isAllowedValue(product, validationPattern),
      // 7
      if (campaignFields.campaignSoftware?.isInclude == true &&
          campaignFields.campaignSoftware?.isRequired == true)
        isAllowedValue(campaignSoftware, validationPattern),
      //8
      if (campaignFields.campaignServices?.isInclude == true &&
          campaignFields.campaignServices?.isRequired == true)
        isAllowedValue(campaignService, validationPattern),
      //9
      if (campaignFields.primarySalesChannel?.isInclude == true &&
          campaignFields.primarySalesChannel?.isRequired == true)
        isAllowedValue(primarySalesChannel, validationPattern),
      //10
      if (campaignFields.funnelType?.isInclude == true &&
          campaignFields.funnelType?.isRequired == true)
        isAllowedValue(funnelType, validationPattern),
      // 11
      if (campaignFields.plannedStartDate?.isInclude == true &&
          campaignFields.plannedStartDate?.isRequired == true)
        isAllowedValue(plannedStartDate, validationPattern),
      //12
      if (campaignFields.customerViewableCampName?.isInclude == true &&
          campaignFields.customerViewableCampName?.isRequired == true)
        isAllowedValue(customerViewableCampName, validationPattern),

      //13
      if (campaignFields.campaignSummary?.isInclude == true &&
          campaignFields.campaignSummary?.isRequired == true)
        isAllowedValue(campaignSummary, validationPattern),
      //14
      if (campaignFields.eventLocationCityState?.isInclude == true &&
          campaignFields.eventLocationCityState?.isRequired == true)
        isAllowedValue(eventLocation, validationPattern),
      //15
      if (campaignFields.eventStartDate?.isInclude == true &&
          campaignFields.eventStartDate?.isRequired == true)
        isAllowedValue(eventStartDate, validationPattern),
      //16
      if (campaignFields.eventEndDate?.isInclude == true &&
          campaignFields.eventEndDate?.isRequired == true)
        isAllowedValue(eventEndDate, validationPattern),
      //17
      if (campaignFields.campaignEndDate?.isInclude == true &&
          campaignFields.campaignEndDate?.isRequired == true)
        isAllowedValue(campaignEndDate, validationPattern),
      //18
      if (campaignFields.websiteLink?.isInclude == true &&
          campaignFields.websiteLink?.isRequired == true)
        isAllowedValue(websiteLink, validationPattern),
      //19
      if (campaignFields.additionalCampaignDescriptor?.isInclude == true &&
          campaignFields.additionalCampaignDescriptor?.isRequired == true)
        isAllowedValue(additionalCampaignDescriptor, validationPattern),
    ];

    // Return true only if all validations pass
    return validations.every((final v) => v == true);
  }

  AdditionalCampaignFormDetailsModel makeNull({
    final bool? eventLocationRemove,
    final bool? eventStartDateRemove,
    final bool? eventEndDateRemove,
  }) {
    return AdditionalCampaignFormDetailsModel(
      campaignId: campaignId,
      campaignName: campaignName,
      campaignNameWithAsterisk: campaignNameWithAsterisk,
      offerType: offerType,
      offerTypeAsteriskValue: offerTypeAsteriskValue,
      offerSubtype: offerSubtype,
      routingInstructions: routingInstructions,
      productType: productType,
      productSubtype: productSubtype,
      product: product,
      campaignSoftware: campaignSoftware,
      campaignService: campaignService,
      primarySalesChannel: primarySalesChannel,
      funnelType: funnelType,
      plannedStartDate: plannedStartDate,
      customerViewableCampName: customerViewableCampName,
      campaignSummary: campaignSummary,
      websiteLink: websiteLink,

      // These will be explicitly null
      eventLocation: eventLocationRemove == true ? null : eventLocation,
      eventStartDate: eventStartDateRemove == true ? null : eventStartDate,
      eventEndDate: eventEndDateRemove == true ? null : eventEndDate,
      additionalCampaignDescriptor: additionalCampaignDescriptor,
      additionalCampaignDescriptorAsteriskValue:
          additionalCampaignDescriptorAsteriskValue,
      additionalCampaignDescriptorLimitValue:
          additionalCampaignDescriptorLimitValue,
      emailGroup: emailGroup,
      campaignEndDate: campaignEndDate,
      isAdditionalFieldAdded: isAdditionalFieldAdded,
      campaignPreview: campaignPreview,
    );
  }

  AdditionalCampaignFormDetailsModel copyWith({
    final String? campaignId,
    final String? campaignName,
    final String? campaignNameWithAsterisk,
    final String? offerType,
    final String? offerTypeAsteriskValue,
    final String? offerSubtype,
    final String? routingInstructions,
    final String? productType,
    final String? productSubtype,
    final String? product,
    final String? campaignSoftware,
    final String? campaignService,
    final String? primarySalesChannel,
    final String? funnelType,
    final String? plannedStartDate,
    final String? customerViewableCampName,
    final String? campaignSummary,
    final String? websiteLink,
    final String? eventLocation,
    final String? eventStartDate,
    final String? eventEndDate,
    final String? additionalCampaignDescriptor,
    final String? additionalCampaignDescriptorAsteriskValue,
    final int? additionalCampaignDescriptorLimitValue,
    final String? emailGroup,
    final String? campaignEndDate,
    final bool? isAdditionalFieldAdded,
    final String? campaignPreview,
    final TextEditingController? additionalCampaignDescriptorController,
  }) {
    return AdditionalCampaignFormDetailsModel(
      campaignId: campaignId ?? this.campaignId,
      campaignName: campaignName ?? this.campaignName,
      campaignNameWithAsterisk:
          campaignNameWithAsterisk ?? this.campaignNameWithAsterisk,
      offerType: offerType ?? this.offerType,
      offerTypeAsteriskValue:
          offerTypeAsteriskValue ?? this.offerTypeAsteriskValue,
      offerSubtype: offerSubtype ?? this.offerSubtype,
      routingInstructions: routingInstructions ?? this.routingInstructions,
      productType: productType ?? this.productType,
      productSubtype: productSubtype ?? this.productSubtype,
      product: product ?? this.product,
      campaignSoftware: campaignSoftware ?? this.campaignSoftware,
      campaignService: campaignService ?? this.campaignService,
      primarySalesChannel: primarySalesChannel ?? this.primarySalesChannel,
      funnelType: funnelType ?? this.funnelType,
      plannedStartDate: plannedStartDate ?? this.plannedStartDate,
      customerViewableCampName:
          customerViewableCampName ?? this.customerViewableCampName,
      campaignSummary: campaignSummary ?? this.campaignSummary,
      websiteLink: websiteLink ?? this.websiteLink,
      eventLocation: eventLocation ?? this.eventLocation,
      eventStartDate: eventStartDate ?? this.eventStartDate,
      eventEndDate: eventEndDate ?? this.eventEndDate,
      additionalCampaignDescriptor:
          additionalCampaignDescriptor ?? this.additionalCampaignDescriptor,
      additionalCampaignDescriptorAsteriskValue:
          additionalCampaignDescriptorAsteriskValue ??
              this.additionalCampaignDescriptorAsteriskValue,
      additionalCampaignDescriptorLimitValue:
          additionalCampaignDescriptorLimitValue ??
              this.additionalCampaignDescriptorLimitValue,
      emailGroup: emailGroup ?? this.emailGroup,
      campaignEndDate: campaignEndDate ?? this.campaignEndDate,
      isAdditionalFieldAdded:
          isAdditionalFieldAdded ?? this.isAdditionalFieldAdded,
      campaignPreview: campaignPreview ?? this.campaignPreview,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'campaignId': campaignId,
      'campaignName': campaignName,
      'campaignNameWithAsterisk': campaignNameWithAsterisk,
      'offerType': offerType,
      'offerTypeAsteriskValue': offerTypeAsteriskValue,
      'offerSubtype': offerSubtype,
      'routingInstructions': routingInstructions,
      'productType': productType,
      'productSubtype': productSubtype,
      'product': product,
      'campaignSoftware': campaignSoftware,
      'campaignService': campaignService,
      'primarySalesChannel': primarySalesChannel,
      'funnelType': funnelType,
      'plannedStartDate': plannedStartDate,
      'customerViewableCampName': customerViewableCampName,
      'campaignSummary': campaignSummary,
      'websiteLink': websiteLink,
      'eventLocation': eventLocation,
      'eventStartDate': eventStartDate,
      'eventEndDate': eventEndDate,
      'additionalCampaignDescriptor': additionalCampaignDescriptor,
      'additionalCampaignDescriptorAsteriskValue':
          additionalCampaignDescriptorAsteriskValue,
      'additionalCampaignDescriptorLimitValue':
          additionalCampaignDescriptorLimitValue,
      'emailGroup': emailGroup,
      'campaignEndDate': campaignEndDate,
      'isAdditionalFieldAdded': isAdditionalFieldAdded,
      'campaignPreview': campaignPreview,
    };
  }
}
