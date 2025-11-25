part of 'admin_campaign_fields_bloc.dart';

@immutable
sealed class AdminCampaignFieldsEvent {
  const AdminCampaignFieldsEvent();
}

class LoadFields extends AdminCampaignFieldsEvent {}

class UpdateFields extends AdminCampaignFieldsEvent {
  const UpdateFields(this.updateAdminCampaignFieldsRequest);
  final UpdateAdminCampaignFieldsRequest updateAdminCampaignFieldsRequest;
}

class UpdateFieldDescription extends AdminCampaignFieldsEvent {
  const UpdateFieldDescription(this.updateAdminCampaignFieldsRequest);
  final UpdateAdminCampaignFieldsRequest updateAdminCampaignFieldsRequest;
}

final class CampaignFieldsDescriptionEvent extends AdminCampaignFieldsEvent {
  const CampaignFieldsDescriptionEvent({required this.request});
  final UpdateFieldDescriptionRequest request;
}
