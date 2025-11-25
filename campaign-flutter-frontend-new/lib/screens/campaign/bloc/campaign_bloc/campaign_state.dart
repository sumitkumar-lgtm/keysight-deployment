part of 'campaign_bloc.dart';

enum CampaignStep {
  step1,
  step2,
  step3,
  step4,
}

@immutable
class CampaignState extends Equatable {
  const CampaignState({
    this.step = CampaignStep.step1,
    this.campaignFields,
    this.isLoading = false,
  });

  final CampaignStep step;
  final CampaignFields? campaignFields;
  final bool isLoading;

  @override
  List<Object?> get props => [step, campaignFields, isLoading];

  CampaignState copyWith({
    final CampaignStep? step,
    final CampaignFields? campaignFields,
    final bool? isLoading,
  }) {
    return CampaignState(
      step: step ?? this.step,
      campaignFields: campaignFields ?? this.campaignFields,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class CampaignInitial extends CampaignState {
  const CampaignInitial({
    super.step,
    super.campaignFields,
    super.isLoading,
  });
}

class CampaignLoading extends CampaignState {
  const CampaignLoading({
    super.step,
    super.campaignFields,
    super.isLoading = true,
  });
}

class CampaignFieldsLoaded extends CampaignState {
  const CampaignFieldsLoaded({
    super.step,
    super.campaignFields,
    super.isLoading,
  });
}

class ParentTacticsLoaded extends CampaignState {
  const ParentTacticsLoaded({
    super.step,
    super.campaignFields,
    super.isLoading,
    required this.parentResponse,
  });
  final ParentProgramTacticsResponse parentResponse;
}

class CampaignCreated extends CampaignState {
  const CampaignCreated({
    super.step,
    super.campaignFields,
    super.isLoading,
    required this.campaignResponse,
  });
  final CreateCampaignResponse campaignResponse;
}

class CampaignEdited extends CampaignState {
  const CampaignEdited({
    super.step,
    super.campaignFields,
    super.isLoading,
    required this.successResponse,
  });
  final SuccessResponse successResponse;
}

class ReviewDraftLoaded extends CampaignState {
  const ReviewDraftLoaded({
    super.step,
    super.campaignFields,
    super.isLoading,
    required this.result,
    this.submitedFormsCount,
    this.formsCount,
  });

  final ReviewResult result;
  final int? submitedFormsCount;
  final int? formsCount;
}

class ErrorCampaignState extends CampaignState {
  const ErrorCampaignState({
    super.step,
    super.campaignFields,
    super.isLoading,
  });
}

class GeneratingDescriptor extends CampaignState {
  const GeneratingDescriptor({
    super.step,
    super.campaignFields,
    super.isLoading = false,
  });
}

class GeneratedDescriptor extends CampaignState {
  const GeneratedDescriptor({
    super.step,
    super.campaignFields,
    super.isLoading,
    this.generatedDescriptor,
  });
  final String? generatedDescriptor;
}
