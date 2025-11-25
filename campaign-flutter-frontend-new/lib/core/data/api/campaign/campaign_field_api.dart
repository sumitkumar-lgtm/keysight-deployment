import 'package:campaign_flutter_frontend/core/data/network/dio_client.dart';
import 'package:campaign_flutter_frontend/core/data/network/endpoints.dart';
import 'package:campaign_flutter_frontend/core/data/network/error_handler.dart';
import 'package:campaign_flutter_frontend/core/data/network/error_response.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_field_response_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class CampaignFieldApi {
  final _dio = getIt.get<DioClient>();

  Future<Either<ErrorResponse, CampaignFieldResponse>> getFields({
    required final String fieldName,
  }) async {
    try {
      final response = await _dio.get(
        queryParameters: {"fieldName": fieldName},
        Endpoints.fetchCampaignFields,
      );
      if (response.data!["success"]) {
        final fields = CampaignFieldResponse.fromJson(response.data ?? {});
        return Right(fields);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, List<String>>> getEmailGroups() async {
    try {
      final response = await _dio.get(
        queryParameters: {"fieldName": "Email Group"},
        Endpoints.fetchCampaignFields,
      );
      if (response.data!["success"]) {
        final List<String> emailGroups =
            List<String>.from(response.data!['data']);

        return Right(emailGroups);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> addField({
    required final String fieldName,
    required final String value,
    required final String displayValue,
    final String? backendValue,
    final String? dependentField,
    final List<CanvasItem>? canvasData,
  }) async {
    try {
      final response = await _dio.post(
        queryParameters: {"fieldName": fieldName},
        Endpoints.addNewCampaignField,
        data: {
          if (displayValue.isNotEmpty) "displayName": displayValue,
          "fieldValue": value,
          if (backendValue != null && backendValue.isNotEmpty)
            "backendValue": backendValue,
          if (dependentField != null && dependentField.isNotEmpty)
            "dependentField": dependentField,
          if (canvasData != null)
            "canvasObj": canvasData.map((final e) => e.toJson()).toList(),
        },
      );
      if (response.data!["success"]) {
        return Right(response.data!["message"]);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> updateField({
    required final String fieldName,
    required final String oldValue,
    required final String value,
    final String? displayValue,
    final String? backendValue,
    final String? dependentField,
    final List<CanvasItem>? canvasData,
  }) async {
    try {
      final payload = {
        "oldFieldValue": oldValue,
        "newFieldValue": value,
        if (displayValue != null && displayValue.isNotEmpty)
          "displayName": displayValue,
        if (backendValue != null && backendValue.isNotEmpty)
          "backendValue": backendValue,
        if (dependentField != null && dependentField.isNotEmpty)
          "dependentField": dependentField,
        if (canvasData != null) "canvasObj": canvasData,
      };

      final response = await _dio.put(
        queryParameters: {"fieldName": fieldName},
        Endpoints.updateCampaignField,
        data: payload,
      );
      if (response.data!["success"]) {
        return Right(response.data!["message"]);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> deleteField({
    required final String fieldName,
    required final String value,
    final String? dependentField,
    final bool? isCanvasDelete,
    final String? canvasType,
    final List<CanvasItem>? canvasData,
  }) async {
    try {
      final response = await _dio.delete(
        queryParameters: {"fieldName": fieldName},
        Endpoints.deleteCampaignField,
        data: {
          "fieldValue": value,
          if (dependentField != null && dependentField.isNotEmpty)
            "dependentField": dependentField,
          if (canvasType != null && canvasType.isNotEmpty)
            "canvasType": canvasType,
          if (isCanvasDelete == true) "isCanvasOnlyDeleted": true,
        },
      );
      if (response.data!["success"]) {
        return Right(response.data!["message"]);
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }
}
