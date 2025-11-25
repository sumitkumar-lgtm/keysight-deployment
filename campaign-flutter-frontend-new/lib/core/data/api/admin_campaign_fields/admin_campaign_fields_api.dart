import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description.dart';
import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description_response.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../core.dart';

class AdminCampaignFieldsApi {
  AdminCampaignFieldsApi();

  final _dio = getIt.get<DioClient>();

  Future<Either<ErrorResponse, AdminCampaignFieldsResponse>>
      loadAdminCampaignFields() async {
    try {
      final response = await _dio.get(Endpoints.getAdminCampaignFields);
      final fields = AdminCampaignFieldsResponse.fromJson(response.data ?? {});

      return Right(fields);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, UpdateAdminCampaignFieldsResponse>>
      updateAdminCampaignFields(
    final UpdateAdminCampaignFieldsRequest updateAdminCampaignFieldsRequest,
  ) async {
    try {
      final response = await _dio.patch(
        Endpoints.updateAdminCampaignFields,
        data: updateAdminCampaignFieldsRequest.toMap(),
      );
      final updatedFields =
          UpdateAdminCampaignFieldsResponse.fromMap(response.data ?? {});
      return Right(updatedFields);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, UpdateFieldDescriptionResponse>>
      updateFieldDescripton({
    required final UpdateFieldDescriptionRequest updateFieldDescriptionRequest,
  }) async {
    try {
      final response = await _dio.put(
        queryParameters: updateFieldDescriptionRequest.toMap(),
        Endpoints.updateFieldDescription,
      );
      if (response.data!["success"]) {
        final updatefieldsDescription =
            UpdateFieldDescriptionResponse.fromJson(response.data ?? {});
        return Right(updatefieldsDescription);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }
}
