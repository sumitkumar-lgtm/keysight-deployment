import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/add_campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/campaign_template_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/delete_campaign_response.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campagin_template_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_template/update_campaign_template_response.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../core.dart';

class CampaignTemplateApi {
  CampaignTemplateApi();

  final _dio = getIt.get<DioClient>();

  Future<Either<ErrorResponse, CampaignTemplateResponse>>
      loadCampaignTemplate() async {
    try {
      final response = await _dio.get(Endpoints.fetchCampaignTemplate);
      final fields = CampaignTemplateResponse.fromJson(response.data ?? {});

      return Right(fields);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, DeleteCampaignTemplateResponse>>
      deleteCampaignTemplate(final String campaignId) async {
    try {
      final response = await _dio.delete(
        Endpoints.deleteCampaignTemplate,
        queryParameters: {"templateId": campaignId},
      );
      final deleteCampaignResponse =
          DeleteCampaignTemplateResponse.fromMap(response.data ?? {});
      return Right(deleteCampaignResponse);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, AddCampaignTemplateResponse>>
      addCampaignTemplate(
    final AddCampaignTemplateRequest addCampaignTemplateRequest,
  ) async {
    try {
      final response = await _dio.post(
        Endpoints.addCampaignTemplate,
        data: addCampaignTemplateRequest.toJson(),
      );
      final addCampaignResponse =
          AddCampaignTemplateResponse.fromMap(response.data ?? {});
      return Right(addCampaignResponse);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, UpdateCampaignTemplateResponse>>
      updateCampaignTemplate(
    final UpdateCampaginTemplateRequest updateCampaignTemplateRequest,
  ) async {
    try {
      final response = await _dio.patch(
        Endpoints.updateCampaignTemplate,
        data: updateCampaignTemplateRequest.toJson(),
      );
      final updateCampaignTemplateResponse =
          UpdateCampaignTemplateResponse.fromMap(response.data ?? {});
      return Right(updateCampaignTemplateResponse);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }
}
