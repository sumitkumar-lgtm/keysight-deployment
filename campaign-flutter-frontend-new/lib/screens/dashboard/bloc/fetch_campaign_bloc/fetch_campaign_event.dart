part of 'fetch_campaign_bloc.dart';

@immutable
sealed class FetchCampaignEvent {
  const FetchCampaignEvent();
}

class FetchCampaignsEvent extends FetchCampaignEvent {
  const FetchCampaignsEvent({required this.filtersRequest});
  final CampaignFiltersRequest filtersRequest;
}

class UpdateCampaignEvent extends FetchCampaignEvent {
  const UpdateCampaignEvent({required this.updateRequest});
  final CampaignUpdateRequest updateRequest;
}

class SyncWithEloqua extends FetchCampaignEvent {}