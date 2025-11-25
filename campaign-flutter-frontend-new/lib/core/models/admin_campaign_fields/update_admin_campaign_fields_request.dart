

import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/admin_campaign_fields_response.dart';

class UpdateAdminCampaignFieldsRequest {
  UpdateAdminCampaignFieldsRequest({this.data});

  final List<CampaignField>? data;

  List toMap() {
    return data == null ? [] : data!.map((final e) => e.toMap()).toList();
  }
}