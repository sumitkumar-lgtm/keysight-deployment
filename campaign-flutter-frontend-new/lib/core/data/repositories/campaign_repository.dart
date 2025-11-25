import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_update_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:dartz/dartz.dart';

class CampaignRepository {
  // This class will handle the API calls related to users
  CampaignRepository(this.campaignApi);
  final CampaignApi campaignApi;

  Future<Either<ErrorResponse, CampaignFieldsResponse>> loadCampaignFields() =>
      campaignApi.loadCampaignFields();

  Future<Either<ErrorResponse, CreateCampaignResponse>> createCampaign(
    final request,
  ) =>
      campaignApi.createCampaign(request);

  Future<Either<ErrorResponse, ParentProgramTacticsResponse>>
      checkParentProgramTactics(final String parentProgram) =>
          campaignApi.checkParentProgramTactics(parentProgram);

  Future<Either<ErrorResponse, SuccessResponse>> editCampaignInfo(
    final request,
  ) =>
      campaignApi.editCampaignInfo(request);

  Future<Either<ErrorResponse, FetchReviewCampaignResponse>>
      fetchReviewCampaign(final String draftId, final String? tacticSubType) =>
          campaignApi.fetchReviewCampaign(draftId, tacticSubType);

  Future<Either<ErrorResponse, String>> saveAdditionalFieldCampaignDraftForm(
    final AdditionalCampaignFormDetailsModel formData, {
    final bool changeToInReview = false,
  }) =>
      campaignApi.saveAdditionalFieldCampaignDraftForm(
        formData,
        changeToInReview: changeToInReview,
      );

  Future<Either<ErrorResponse, String>>
      saveBulkAdditionalFieldCampaignDraftForm(
    final Map<String, List<AdditionalCampaignFormDetailsModel>> formDataMap,
  ) =>
          campaignApi.saveBulkAdditionalFieldCampaignDraftForm(formDataMap);

  Future<Either<ErrorResponse, String>> removeCampaignForm(
    final String formId,
  ) =>
      campaignApi.removeCampaignForm(formId);

  Future<Either<ErrorResponse, CampaignListResponse>> fetchCampaignsByFilter(
    final CampaignFiltersRequest campaignParams,
  ) =>
      campaignApi.fetchCampaignsByFilter(campaignParams);

  Future<Either<ErrorResponse, String>> updateCampaign(
    final CampaignUpdateRequest campaignParams,
  ) =>
      campaignApi.updateCampaign(campaignParams);

  Future<Either<ErrorResponse, String>> exportCampaign(
    final CampaignFiltersRequest campaignParams,
  ) =>
      campaignApi.exportCampaign(campaignParams);

  Future<Either<ErrorResponse, DescriptorResponse>> generateDescriptor(
    final String prompt,
    final int charLimit,
  ) =>
      campaignApi.generateDescriptor(prompt, charLimit: charLimit);

  Future<Either<ErrorResponse, String>> reviewCampaignUpdateAndSubmit(
    final Campaign formData, {
    final bool? isUpdate,
  }) =>
      campaignApi.reviewCampaignUpdateAndSubmit(formData, isUpdate: isUpdate);

  Future<Either<ErrorResponse, String>> reviewCampaignUpdateAndSubmitAll(
    final List<Campaign> formData, {
    required final String draftId,
    final bool? isUpdate,
  }) =>
      campaignApi.reviewCampaignUpdateAndSubmitAll(
        formData,
        draftId: draftId,
        isUpdate: isUpdate,
      );

  Future<Either<ErrorResponse, EloquaSyncResponse>> syncCampaign() =>
      campaignApi.syncCampaign();
  Future<Either<ErrorResponse, DuplicateCampaignsResponse>>
      fetchDuplicateCampaigns(final String campaignId) =>
          campaignApi.fetchDuplicateCampaigns(campaignId);
}
