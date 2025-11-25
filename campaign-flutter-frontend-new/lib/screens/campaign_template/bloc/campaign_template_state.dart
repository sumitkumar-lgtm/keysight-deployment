import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_admin_campaign_fields_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/delete_campaign_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campaign_template_response.dart';
import 'package:equatable/equatable.dart';

class CampaignTemplateState extends Equatable {
  const CampaignTemplateState({this.campaignTemplateResponse});
  final CampaignTemplateResponse? campaignTemplateResponse;

  @override
  List<Object?> get props => [campaignTemplateResponse];
}

class CampaignTemplateInitial extends CampaignTemplateState {
  const CampaignTemplateInitial();
}

class CampaignTemplateLoading extends CampaignTemplateState {
  const CampaignTemplateLoading();
}

class CampaignTemplateLoaded extends CampaignTemplateState {
  const CampaignTemplateLoaded({final CampaignTemplateResponse? response})
      : super(campaignTemplateResponse: response);

  @override
  List<Object?> get props => [campaignTemplateResponse];
}

class CampaignTemplateDeleted extends CampaignTemplateState {
  const CampaignTemplateDeleted(this.deleteCampaignTemplateResponse);
  final DeleteCampaignTemplateResponse deleteCampaignTemplateResponse;

  @override
  List<Object?> get props => [deleteCampaignTemplateResponse];
}

class CampaiginTemplateError extends CampaignTemplateState {
  const CampaiginTemplateError(this.errorMessage);
  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class CampaiginTemplateFetchError extends CampaignTemplateState {
  const CampaiginTemplateFetchError(this.errorMessage);

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class FieldsUpdated extends CampaignTemplateState {
  const FieldsUpdated({this.updateResponse});
  final UpdateAdminCampaignFieldsResponse? updateResponse;

  @override
  List<Object?> get props => [updateResponse];
}

class AddCampaignTemplateState extends CampaignTemplateState {
  const AddCampaignTemplateState(this.addCampaignTemplateResponse);
  final AddCampaignTemplateResponse? addCampaignTemplateResponse;

  @override
  List<Object?> get props => [addCampaignTemplateResponse];
}

class UpdateCampaignTemplateState extends CampaignTemplateState {
  const UpdateCampaignTemplateState(this.updateCampaignTemplateResponse);
  final UpdateCampaignTemplateResponse? updateCampaignTemplateResponse;

  @override
  List<Object?> get props => [updateCampaignTemplateResponse];
}
