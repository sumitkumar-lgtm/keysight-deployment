part of 'admin_campaign_fields_bloc.dart';

class AdminCampaignFieldsState extends Equatable {
  const AdminCampaignFieldsState({this.adminCampaignFieldsResponse});
  final AdminCampaignFieldsResponse? adminCampaignFieldsResponse;

  @override
  List<Object?> get props => [adminCampaignFieldsResponse];
}

class FieldsInitial extends AdminCampaignFieldsState {
  const FieldsInitial();
}

class FieldsLoading extends AdminCampaignFieldsState {
  const FieldsLoading();
}

class FieldsLoaded extends AdminCampaignFieldsState {
  const FieldsLoaded({final AdminCampaignFieldsResponse? response})
      : super(adminCampaignFieldsResponse: response);

  @override
  List<Object?> get props => [adminCampaignFieldsResponse];
}

class FieldsError extends AdminCampaignFieldsState {
  const FieldsError(this.errorMessage);
  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class FieldsUpdated extends AdminCampaignFieldsState {
  const FieldsUpdated({this.updateResponse});
  final UpdateAdminCampaignFieldsResponse? updateResponse;

  @override
  List<Object?> get props => [updateResponse];
}

class CampaignUpdateFieldDescriptionSuccess extends AdminCampaignFieldsState {
  const CampaignUpdateFieldDescriptionSuccess({
    this.updateFieldDescriptionResponse,
  });
  final UpdateFieldDescriptionResponse? updateFieldDescriptionResponse;

  @override
  List<Object?> get props => [updateFieldDescriptionResponse];
}
