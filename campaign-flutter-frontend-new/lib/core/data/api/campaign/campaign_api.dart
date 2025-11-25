import 'dart:typed_data';
// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import "dart:html" as html;
import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_update_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/providers/user_provider.dart';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core.dart';

class CampaignApi {
  CampaignApi();

  final _dio = getIt.get<DioClient>();

  // Load Campaign Fields
  Future<Either<ErrorResponse, CampaignFieldsResponse>>
      loadCampaignFields() async {
    try {
      final response = await _dio.get(
        Endpoints.getCampaignFieldKey,
      );
      final fields = CampaignFieldsResponse.fromJson(response.data ?? {});
      return Right(fields);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // Create Campaign
  Future<Either<ErrorResponse, CreateCampaignResponse>> createCampaign(
    final CampaignRequest request,
  ) async {
    try {
      final response = await _dio.post(
        Endpoints.create,
        data: request.toJson(),
      );
      final result = CreateCampaignResponse.fromJson(response.data ?? {});
      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // Check parent program tacitcs validation
  Future<Either<ErrorResponse, ParentProgramTacticsResponse>>
      checkParentProgramTactics(final String parentProgram) async {
    try {
      final response = await _dio.get(
        Endpoints.fetchParentProgram,
        queryParameters: {"parentProgram": parentProgram},
      );
      final result = ParentProgramTacticsResponse.fromJson(response.data ?? {});
      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // Edit Campaign Info
  Future<Either<ErrorResponse, SuccessResponse>> editCampaignInfo(
    final CampaignRequest request,
  ) async {
    try {
      final response = await _dio.put(
        Endpoints.editCampaign,
        data: request.toJson(),
      );
      final result = SuccessResponse.fromJson(response.data ?? {});
      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // Create Campaign
  Future<Either<ErrorResponse, FetchReviewCampaignResponse>>
      fetchReviewCampaign(
    final String draftId,
    final String? tacticSubType,
  ) async {
    try {
      final queryParam = {
        'draftId': draftId,
        if (tacticSubType != null) "tacticSubType": tacticSubType,
      };
      final response = await _dio.get(
        Endpoints.fetchReviewCampaign,
        queryParameters: queryParam,
      );
      final result = FetchReviewCampaignResponse.fromJson(response.data ?? {});
      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> saveAdditionalFieldCampaignDraftForm(
    final AdditionalCampaignFormDetailsModel formData, {
    final bool changeToInReview = false,
  }) async {
    try {
      final response = await _dio.patch(
        // "isReview":
        queryParameters: {if (changeToInReview) "isReview": changeToInReview},
        "${Endpoints.addAdditionalField}/${formData.campaignId}",
        data: formData.toPayloadJson(idAllowed: false),
      );

      if (response.data!["success"]) {
        return const Right("true");
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>>
      saveBulkAdditionalFieldCampaignDraftForm(
    final Map<String, List<AdditionalCampaignFormDetailsModel>> formDataMap,
  ) async {
    try {
      final List<Map<String, dynamic>> flattenedList = formDataMap.values
          .expand((final list) => list)
          .map((final form) => form.toPayloadJson())
          .toList();
      final response = await _dio.patch(
        Endpoints.bulkAdditionalField,
        data: {"campaignsInfo": flattenedList},
      );

      if (response.data!["success"]) {
        return const Right("true");
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> removeCampaignForm(
    final String formId,
  ) async {
    try {
      final response = await _dio.delete(
        Endpoints.removeCampaign,
        queryParameters: {"campaignId": formId},
      );

      if (response.data!["success"]) {
        return Right("${response.data!["message"]}");
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // Fetch Campaigns by Filter
  Future<Either<ErrorResponse, CampaignListResponse>> fetchCampaignsByFilter(
    final CampaignFiltersRequest request,
  ) async {
    String endPoint = Endpoints.fetchCampaignsByFilter;

    try {
      if (getIt<UserProvider>().user?.role == "admin") {
        endPoint = Endpoints.fetchAdminCampaignsByFilter;
      }

      if (getIt<UserProvider>().user?.role == "manager") {
        endPoint = Endpoints.fetchManagerCampaignsByFilter;
      }

      final response = await _dio.get(
        endPoint,
        queryParameters: request.toMap(),
      );

      final result = CampaignListResponse.fromJson(response.data);

      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> updateCampaign(
    final CampaignUpdateRequest request,
  ) async {
    try {
      final response = await _dio.put(
        Endpoints.updateCampaign,
        data: request.toMap(),
      );

      return Right(response.data!["message"]);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> exportCampaign(
    final CampaignFiltersRequest request,
  ) async {
    String endPoint = Endpoints.exportCsv;
    try {
      if (getIt<UserProvider>().user?.role == "admin") {
        endPoint = Endpoints.exportCsvByAdmin;
      }

      if (getIt<UserProvider>().user?.role == "manager") {
        endPoint = Endpoints.exportCsvByManager;
      }

      final response = await _dio.getWithOption(
        endPoint,
        queryParameters: request.toMap(),
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );
      final byteData = response.data as Uint8List;
      final blob = html.Blob([byteData.buffer.asUint8List()]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      // ignore: unused_local_variable
      final anchor = html.AnchorElement(href: url)
        ..setAttribute(
          "download",
          "campaign_data_${url.substring(url.length - 5, url.length)}.xlsx",
        )
        ..click();
      html.Url.revokeObjectUrl(url);

      return const Right("Download successful");
      // return Right(response.data!["message"]);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, DescriptorResponse>> generateDescriptor(
    final String prompt, {
    final int charLimit = 28,
  }) async {
    try {
      final data = {
        "prompt": prompt,
        "charLimit": charLimit,
      };
      final response = await _dio.post(
        Endpoints.generateDescriptor,
        data: data,
      );
      return Right(DescriptorResponse.fromJson(response.data ?? {}));
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> reviewCampaignUpdateAndSubmit(
    final Campaign formData, {
    final bool? isUpdate,
  }) async {
    try {
      final response = await _dio.put(
        Endpoints.reviewCampaign,
        data: {
          "isCampaignUpdated": isUpdate ?? false,
          "campaign": isUpdate == false ? [] : formData.toJsonPayload(),
        },
      );

      if (response.data!["success"]) {
        return Right("${response.data!["message"]}");
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, String>> reviewCampaignUpdateAndSubmitAll(
    final List<Campaign> formData, {
    required final String draftId,
    final bool? isUpdate,
  }) async {
    try {
      final response = await _dio.put(
        Endpoints.bulkCampaignReview,
        queryParameters: {
          "draftId": draftId,
        },
      );

      if (response.data!["success"]) {
        return Right("${response.data!["message"]}");
      } else {
        return Left(ErrorResponse(message: "${response.data!["message"]}"));
      }
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  Future<Either<ErrorResponse, EloquaSyncResponse>> syncCampaign() async {
    try {
      final response = await _dio.get(Endpoints.syncCampaigns);
      final syncedData = EloquaSyncResponse.fromJson(response.data ?? {});
      return Right(syncedData);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }

  // fetch duplicate campaigns list.
  Future<Either<ErrorResponse, DuplicateCampaignsResponse>>
      fetchDuplicateCampaigns(final String campaignId) async {
    try {
      final response = await _dio.get(
        Endpoints.fetchDuplicateCampaigns,
        queryParameters: {"campaignId": campaignId},
      );
      final result = DuplicateCampaignsResponse.fromJson(response.data ?? {});
      return Right(result);
    } on DioException catch (e) {
      return Left(handleError(e));
    }
  }
}
