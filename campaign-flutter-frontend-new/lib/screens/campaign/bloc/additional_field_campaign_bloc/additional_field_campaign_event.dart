part of 'additional_field_campaign_bloc.dart';

sealed class AdditionalFieldCampaignEvent extends Equatable {
  const AdditionalFieldCampaignEvent();

  @override
  List<Object?> get props => [];
}

class LoadCampaignFormEvent extends AdditionalFieldCampaignEvent {
  const LoadCampaignFormEvent({required this.campaignId});
  final String campaignId;

  @override
  List<Object?> get props => [campaignId];
}

class SaveCampaignFormEvent extends AdditionalFieldCampaignEvent {
  const SaveCampaignFormEvent(
      {required this.formData,
      this.isUpdate = false,
      this.changeToInReview = false,});
  final Map<String, AdditionalCampaignFormDetailsModel> formData;
  final bool isUpdate;
  final bool changeToInReview;

  @override
  List<Object?> get props => [formData, isUpdate];
}

class SaveBulkCampaignFormEvent extends AdditionalFieldCampaignEvent {
  const SaveBulkCampaignFormEvent({required this.formDataMap});
  final Map<String, List<AdditionalCampaignFormDetailsModel>> formDataMap;

  @override
  List<Object?> get props => [formDataMap];
}

class RemoveCampaignFormEvent extends AdditionalFieldCampaignEvent {
  const RemoveCampaignFormEvent({required this.fromKeyAndIdMap});
  final Map<String, String> fromKeyAndIdMap;

  @override
  List<Object?> get props => [fromKeyAndIdMap];
}

class CampaignErrorEvent extends AdditionalFieldCampaignEvent {
  const CampaignErrorEvent({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}
