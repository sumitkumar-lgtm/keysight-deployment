import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/models/models.dart';
import '../../../../core/providers/campaign_request_provider.dart';
import '../../../../core/utils/helper_functions.dart';

class ProgramNameWidget extends StatelessWidget {
  const ProgramNameWidget({super.key, required this.campaignFields});
  final CampaignFields campaignFields;

  @override
  Widget build(final BuildContext context) {
    String? programName;
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    if (request != null && request.primaryCampaign != null) {
      final fiscalYear = getFiscalYear();
      programName = generateCampaignNames(
        formValues: [
          fiscalYear,
          campaignFields.primaryCampaign?.values?[request.primaryCampaign] ??
              '',
          campaignFields.topic?.values?[request.topic] ?? '',
          request.parentProgramDescriptor ?? '',
        ],
      );
    }
    return Column(
      children: [
        if (programName != null) ...[
          Text(
            programName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
        ],
      ],
    );
  }
}
