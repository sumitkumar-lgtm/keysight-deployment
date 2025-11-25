part of 'additional_form_review_bloc.dart';

sealed class AdditionalFormReviewEvent extends Equatable {
  const AdditionalFormReviewEvent();

  @override
  List<Object> get props => [];
}

class GetAdditionalFormReviewListEvent extends AdditionalFormReviewEvent {
  const GetAdditionalFormReviewListEvent({
    required this.draftId,
    this.tacticSubType,
    this.isLoadingRun = true,
  });

  final String draftId;
  final String? tacticSubType;
  final bool isLoadingRun;

  @override
  List<Object> get props => [draftId, isLoadingRun];
}

class SubmitSingleAdditionalReviewFormEvent extends AdditionalFormReviewEvent {
  const SubmitSingleAdditionalReviewFormEvent({
    required this.tactic,
    required this.isUpdate,
    required this.campaign,
    required this.parentProgramKey,
  });

  final bool isUpdate;
  final String tactic;
  final Campaign campaign;
  final String parentProgramKey;

  @override
  List<Object> get props => [tactic, isUpdate, campaign, parentProgramKey];
}

class SubmitAllAdditionalReviewFormEvent extends AdditionalFormReviewEvent {
  const SubmitAllAdditionalReviewFormEvent({
    required this.isUpdate,
    required this.draftId,
    required this.froms,
  });

  final bool isUpdate;
  final String draftId;
  final List<Campaign> froms;

  @override
  List<Object> get props => [isUpdate, draftId, froms];
}

class DeleteAdditionalReviewFormEvent extends AdditionalFormReviewEvent {
  const DeleteAdditionalReviewFormEvent({
    required this.tacticAndId,
    required this.parentProgramKey,
  });

  final Map<String, String> tacticAndId;
  final String parentProgramKey;

  @override
  List<Object> get props => [tacticAndId, parentProgramKey];
}
