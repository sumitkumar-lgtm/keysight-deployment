part of 'additional_field_campaign_bloc.dart';

sealed class AdditionalFieldCampaignState extends Equatable {
  const AdditionalFieldCampaignState();

  @override
  List<Object?> get props => [];
}

class InitialAdditionalFieldCampaignState extends AdditionalFieldCampaignState {
  const InitialAdditionalFieldCampaignState();
}

class SaveAdditionalFieldCampaign extends AdditionalFieldCampaignState {
  const SaveAdditionalFieldCampaign({this.tacticAndCampaignId});
  final Map<String, String>? tacticAndCampaignId;

  @override
  List<Object?> get props => [tacticAndCampaignId!];
}

class UpdateAdditionalFieldCampaign extends AdditionalFieldCampaignState {
  const UpdateAdditionalFieldCampaign({this.tacticAndCampaignId});
  final Map<String, String>? tacticAndCampaignId;

  @override
  List<Object?> get props => [tacticAndCampaignId!];
}

class SaveAdditionalFieldBulkCampaign extends AdditionalFieldCampaignState {
  const SaveAdditionalFieldBulkCampaign({
    this.formData,
  });

  final Map<String, AdditionalCampaignFormDetailsModel>? formData;

  @override
  List<Object?> get props => [
        formData!,
      ];
}

class SaveBulkAdditionalFieldCampaign extends AdditionalFieldCampaignState {
  const SaveBulkAdditionalFieldCampaign({required this.formDataMap});
  final Map<String, List<AdditionalCampaignFormDetailsModel>> formDataMap;

  @override
  List<Object?> get props => [formDataMap];
}

class LoadingAdditionalFieldCampaign extends AdditionalFieldCampaignState {
  const LoadingAdditionalFieldCampaign({this.tacticAndCampaignId});
  final Map<String, String>? tacticAndCampaignId;

  @override
  List<Object?> get props => [tacticAndCampaignId!];
}

class ErrorAdditionalFieldCampaign extends AdditionalFieldCampaignState {
  const ErrorAdditionalFieldCampaign({required this.errorMessage});
  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class LoadingRmoveFormCampaignState extends AdditionalFieldCampaignState {
  const LoadingRmoveFormCampaignState({this.formId});
  final String? formId;

  @override
  List<Object?> get props => [formId!];
}

class SuccessRmoveFormCampaignState extends AdditionalFieldCampaignState {
  const SuccessRmoveFormCampaignState({this.fromKeyAndIdMap});
  final Map<String, String>? fromKeyAndIdMap;

  @override
  List<Object?> get props => [fromKeyAndIdMap!];
}

class ErrorRmoveFormCampaignState extends AdditionalFieldCampaignState {
  const ErrorRmoveFormCampaignState({this.errorMessage});
  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage!];
}
