import 'package:flutter/material.dart';
import '../models/campaign/campaign_request.dart';

class CampaignRequestProvider extends ChangeNotifier {
  CampaignRequest? _campaignRequest;

  /// Get current campaign request
  CampaignRequest? get campaignRequest => _campaignRequest;

  /// Set new campaign request
  void setCampaignRequest(final CampaignRequest request) {
    _campaignRequest = request;
    notifyListeners();
  }

  /// Update existing campaign request using copyWith
  void updateCampaignRequest({
    final String? draftId,
    final String? fiscalYear,
    final List<TacticInfo>? tactics,
    final String? topic,
    final String? primaryCampaign,
    final String? parentProgramDescriptor,
    final String? programFamily,
    final String? programImplementation,
    final String? audience,
    final String? marcomLead,
    final String? mimUser,
    final String? prevTactics,
    final List<String>? parentSubTactics,
  }) {
    _campaignRequest ??= CampaignRequest();

    _campaignRequest = _campaignRequest!.copyWith(
      draftId: draftId,
      fiscalYear: fiscalYear,
      tactics: tactics,
      topic: topic,
      primaryCampaign: primaryCampaign,
      parentProgramDescriptor: parentProgramDescriptor,
      programFamily: programFamily,
      programImplementation: programImplementation,
      audience: audience,
      marcomLead: marcomLead,
      mimUser: mimUser,
      prevTactics: prevTactics,
      parentSubTactics: parentSubTactics,
    );

    notifyListeners();
  }

  /// Clear campaign request
  void clearCampaignRequest() {
    _campaignRequest?.tactics?.forEach((final tactic) => tactic.dispose());
    _campaignRequest = null;
    notifyListeners();
  }
}
