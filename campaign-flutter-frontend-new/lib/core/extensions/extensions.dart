import 'package:campaign_flutter_frontend/screens/campaign/bloc/campaign_bloc/campaign_bloc.dart';
import 'package:flutter/widgets.dart';

extension ContextExtensions on BuildContext {
  void pop([final dynamic data]) => Navigator.of(this).pop(data);

  double get screenHeight => MediaQuery.of(this).size.height;

  double get screenWidth => MediaQuery.of(this).size.width;

  EdgeInsets get screenPadding => MediaQuery.of(this).padding;
}

extension CampaignStepExtension on CampaignStep {
  int get index {
    switch (this) {
      case CampaignStep.step1:
        return 1;
      case CampaignStep.step2:
        return 2;
      case CampaignStep.step3:
        return 3;
      case CampaignStep.step4:
        return 4;
    }
  }
}
