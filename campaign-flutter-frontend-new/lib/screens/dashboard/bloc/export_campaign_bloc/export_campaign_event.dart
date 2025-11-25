part of 'export_campaign_bloc.dart';

@immutable
sealed class ExportCampaignEvent {
  const ExportCampaignEvent();
}

class ExportCampaignsEvent extends ExportCampaignEvent {
  const ExportCampaignsEvent({required this.filtersRequest});
  final CampaignFiltersRequest filtersRequest;
}
