import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/data/api/campaign_template/campaign_template_api.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/delete_campaign_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campagin_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campaign_template_response.dart';
import 'package:dartz/dartz.dart';

class CampaignTemplateRepository {
  CampaignTemplateRepository({required this.campaignTemplateApi});
  final CampaignTemplateApi campaignTemplateApi;

  Future<Either<ErrorResponse, CampaignTemplateResponse>>
      loadCampaignTemplate() => campaignTemplateApi.loadCampaignTemplate();

  Future<Either<ErrorResponse, UpdateCampaignTemplateResponse>>
      updateCampaignTemplate(
    final UpdateCampaginTemplateRequest updateCampaignTemplateRequest,
  ) =>
          campaignTemplateApi
              .updateCampaignTemplate(updateCampaignTemplateRequest);

  Future<Either<ErrorResponse, DeleteCampaignTemplateResponse>>
      deleteCampaignTemplate(final String campaignId) =>
          campaignTemplateApi.deleteCampaignTemplate(campaignId);

  Future<Either<ErrorResponse, AddCampaignTemplateResponse>>
      addCampaignTemplate(
    final AddCampaignTemplateRequest addCampaignTemplateRequest,
  ) =>
          campaignTemplateApi.addCampaignTemplate(addCampaignTemplateRequest);
}
