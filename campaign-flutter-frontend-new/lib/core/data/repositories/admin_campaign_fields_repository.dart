import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description.dart';
import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description_response.dart';
import 'package:dartz/dartz.dart';

class AdminCampaignFieldsRepository {
  AdminCampaignFieldsRepository({required this.adminCampaignFieldsApi});
  final AdminCampaignFieldsApi adminCampaignFieldsApi;

  Future<Either<ErrorResponse, AdminCampaignFieldsResponse>>
      loadAdminCampaignFields() =>
          adminCampaignFieldsApi.loadAdminCampaignFields();

  Future<Either<ErrorResponse, UpdateAdminCampaignFieldsResponse>>
      updateAdminCampaignFields(
    final UpdateAdminCampaignFieldsRequest updateAdminCampaignFieldsRequest,
  ) =>
          adminCampaignFieldsApi
              .updateAdminCampaignFields(updateAdminCampaignFieldsRequest);

  Future<Either<ErrorResponse, UpdateFieldDescriptionResponse>>
      updateAdminCampaignDescriptionFields(
    final UpdateFieldDescriptionRequest updateAdminCampaignFieldsRequest,
  ) =>
          adminCampaignFieldsApi.updateFieldDescripton(
            updateFieldDescriptionRequest: updateAdminCampaignFieldsRequest,
          );
}
