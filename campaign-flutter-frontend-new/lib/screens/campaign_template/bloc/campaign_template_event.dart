import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campagin_template_request.dart';

sealed class CampaignTemplateEvent {
  const CampaignTemplateEvent();
}

class LoadCampaignTemplate extends CampaignTemplateEvent {}

class UpdateCampaignTemplate extends CampaignTemplateEvent {
  const UpdateCampaignTemplate(this.updateCampaignTemplateRequest);
  final UpdateCampaginTemplateRequest updateCampaignTemplateRequest;
}

class DeleteCampaignTemplate extends CampaignTemplateEvent {
  const DeleteCampaignTemplate(this.campaignId);
  final String campaignId;
}

class AddCampaignTemplate extends CampaignTemplateEvent {
  const AddCampaignTemplate(this.addCampaignTemplateRequest);
  final AddCampaignTemplateRequest addCampaignTemplateRequest;
}


