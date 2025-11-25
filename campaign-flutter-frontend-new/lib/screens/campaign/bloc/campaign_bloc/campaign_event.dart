part of 'campaign_bloc.dart';

@immutable
sealed class CampaignEvent {}

final class InitialCampaign extends CampaignEvent {}

final class LoadCampaignFields extends CampaignEvent {}

final class SaveParentProgram extends CampaignEvent {
  SaveParentProgram({required this.parentProgram});
  final String parentProgram;
}

final class SaveTaticInfo extends CampaignEvent {}

final class SaveRegionCountry extends CampaignEvent {}

final class SaveAdditionalDetails extends CampaignEvent {}

final class FetchReviewCampaign extends CampaignEvent {
  FetchReviewCampaign({required this.draftId, this.runLoader = true});
  final bool runLoader;
  final String draftId;
}

final class RemoveFormAditionalFormEvent extends CampaignEvent {
  RemoveFormAditionalFormEvent({
    this.additionalFromDataMap,
    this.singleFormKeyAndId,
    required this.parentProgranKey,
  });
  final Map<String, List<AdditionalCampaignFormDetailsModel>>?
      additionalFromDataMap;
  final Map<String, String>? singleFormKeyAndId;
  final String parentProgranKey;
}

final class SubmittedFormAditionalFormEvent extends CampaignEvent {
  SubmittedFormAditionalFormEvent({
    this.additionalFromDataMap,
    this.singleFormKeyAndId,
    required this.parentProgranKey,
  });
  final Map<String, List<AdditionalCampaignFormDetailsModel>>?
      additionalFromDataMap;
  final Map<String, String>? singleFormKeyAndId;
  final String parentProgranKey;
}

final class GenerateDescriptor extends CampaignEvent {
  GenerateDescriptor({required this.prompt, this.charLimit = 28});
  final String prompt;
  final int charLimit;
}
