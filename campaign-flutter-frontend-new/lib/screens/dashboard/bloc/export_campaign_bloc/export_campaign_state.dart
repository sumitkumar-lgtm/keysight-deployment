part of 'export_campaign_bloc.dart';

@immutable
sealed class ExportCampaignState {
  const ExportCampaignState();
}

final class ExportCampaignStateInitial extends ExportCampaignState {}

final class ExportCampaignLoading extends ExportCampaignState {}

final class ExportCampaignSuccess extends ExportCampaignState {
  const ExportCampaignSuccess();
}

final class ExportCampaignFail extends ExportCampaignState {
  const ExportCampaignFail(this.error);
  final String error;
}
