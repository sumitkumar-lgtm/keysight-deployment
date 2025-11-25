part of 'additional_form_review_bloc.dart';

sealed class AdditionalFormReviewState extends Equatable {
  const AdditionalFormReviewState({this.reviewForms});
  final Map<String, Map<String, List<Campaign>>>? reviewForms;

  @override
  List<Object?> get props => [reviewForms];
}

final class AdditionalFormReviewInitial extends AdditionalFormReviewState {}

final class AdditionalFormReviewListLoaded extends AdditionalFormReviewState {
  const AdditionalFormReviewListLoaded({
    super.reviewForms,
  });
}

final class AdditionalFormReviewListLoading extends AdditionalFormReviewState {
  const AdditionalFormReviewListLoading();

  @override
  List<Object?> get props => [];
}

final class AdditionalFormReviewListFailed extends AdditionalFormReviewState {
  const AdditionalFormReviewListFailed({required this.errorMessage});
  final String errorMessage;

  @override
  List<Object> get props => [errorMessage];
}

final class SubmitAdditionalReviewFormLoading
    extends AdditionalFormReviewState {
  const SubmitAdditionalReviewFormLoading({
    super.reviewForms,
    required this.formTacticAndId,
  });

  final Map<String, String> formTacticAndId;

  @override
  List<Object> get props => [
        formTacticAndId,
      ];
}

final class SubmitAdditionalReviewFormBulkLoading
    extends AdditionalFormReviewState {
  const SubmitAdditionalReviewFormBulkLoading({
    super.reviewForms,
  });

  @override
  List<Object> get props => [];
}

final class SubmitAdditionalReviewFormSuccess
    extends AdditionalFormReviewState {
  const SubmitAdditionalReviewFormSuccess({
    super.reviewForms,
    this.formTacticAndId,
  });

  final Map<String, String>? formTacticAndId;

  @override
  List<Object?> get props => [formTacticAndId!];
}

final class SubmitAllAdditionalReviewFormSuccess
    extends AdditionalFormReviewState {
  const SubmitAllAdditionalReviewFormSuccess({
    super.reviewForms,
  });

  @override
  List<Object?> get props => [];
}

final class SubmitAdditionalReviewFormFailed extends AdditionalFormReviewState {
  const SubmitAdditionalReviewFormFailed({
    super.reviewForms,
    required this.errorMessage,
  });

  final String errorMessage;

  @override
  List<Object> get props => [
        errorMessage,
      ];
}

final class DeleteAdditionalReviewFormLoading
    extends AdditionalFormReviewState {
  const DeleteAdditionalReviewFormLoading({
    super.reviewForms,
    required this.tacticAndId,
  });

  final Map<String, String> tacticAndId;

  @override
  List<Object?> get props => [tacticAndId];
}

final class DeleteAdditionalReviewFormSuccess
    extends AdditionalFormReviewState {
  const DeleteAdditionalReviewFormSuccess({
    super.reviewForms,
    required this.tacticAndId,
    required this.message,
  });

  final String message;
  final Map<String, String> tacticAndId;

  @override
  List<Object?> get props => [tacticAndId, message];
}

final class DeleteAdditionalReviewFormFailed extends AdditionalFormReviewState {
  const DeleteAdditionalReviewFormFailed({
    super.reviewForms,
    required this.tacticAndId,
    required this.errorMessage,
  });

  final Map<String, String> tacticAndId;
  final String errorMessage;

  @override
  List<Object?> get props => [tacticAndId, errorMessage];
}
