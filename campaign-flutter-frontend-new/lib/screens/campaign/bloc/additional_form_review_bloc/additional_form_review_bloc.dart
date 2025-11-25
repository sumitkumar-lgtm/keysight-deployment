import 'package:campaign_flutter_frontend/core/data/repositories/campaign_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

part 'additional_form_review_event.dart';
part 'additional_form_review_state.dart';

class AdditionalFormReviewBloc
    extends Bloc<AdditionalFormReviewEvent, AdditionalFormReviewState> {
  AdditionalFormReviewBloc() : super(AdditionalFormReviewInitial()) {
    on<GetAdditionalFormReviewListEvent>(_getAdditionalFormReviewList);
    on<SubmitSingleAdditionalReviewFormEvent>(
      _submitSingleAdditionalReviewForm,
    );
    on<SubmitAllAdditionalReviewFormEvent>(_submitAllAdditionalReviewForm);

    on<DeleteAdditionalReviewFormEvent>(_deleteAdditionalReviewForm);
  }

  final CampaignRepository _campaignRepository =
      getIt.get<CampaignRepository>();

  Future<void> _getAdditionalFormReviewList(
    final GetAdditionalFormReviewListEvent event,
    final Emitter<AdditionalFormReviewState> emit,
  ) async {
    if (event.isLoadingRun) {
      emit(const AdditionalFormReviewListLoading());
    }

    final result = await _campaignRepository.fetchReviewCampaign(
      event.draftId,
      event.tacticSubType,
    );

    result.fold(
      (final error) {
        emit(
          AdditionalFormReviewListFailed(
            errorMessage: error.message ?? AppStrrings.failedToLoadReviewForms,
          ),
        );
      },
      (final response) {
        final reviewForms = response.reviewResult.draftTactics ?? {};

        emit(AdditionalFormReviewListLoaded(reviewForms: reviewForms));
      },
    );
  }

  Future<void> _submitSingleAdditionalReviewForm(
    final SubmitSingleAdditionalReviewFormEvent event,
    final Emitter<AdditionalFormReviewState> emit,
  ) async {
    emit(
      SubmitAdditionalReviewFormLoading(
        reviewForms: state.reviewForms,
        formTacticAndId: {
          event.tactic: event.campaign.id,
        },
      ),
    );

    final result = await _campaignRepository.reviewCampaignUpdateAndSubmit(
      event.campaign,
      isUpdate: event.isUpdate,
    );

    result.fold(
      (final error) {
        emit(
          SubmitAdditionalReviewFormFailed(
            reviewForms: state.reviewForms,
            errorMessage: error.message ?? AppStrrings.failedToSubmitReviewForm,
          ),
        );
        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: error.message ?? AppStrrings.failedToSubmitReviewForm,
          webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
          textColor: Colors.white,
        );
      },
      (final response) {
        // Clone old reviewForms
        final updatedForms = Map<String, Map<String, List<Campaign>>>.from(
          state.reviewForms ?? {},
        );

        if (updatedForms.containsKey(event.tactic)) {
          for (int i = 0; i < updatedForms[event.tactic]!.length; i++) {
            if (updatedForms[event.parentProgramKey]![event.tactic]![i].id ==
                event.campaign.id) {
              updatedForms[event.parentProgramKey]![event.tactic]!.removeAt(i);

              if (updatedForms[event.tactic]!.isEmpty) {
                updatedForms.remove(event.tactic);
              }
              break;
            }
          }
        }

        emit(
          SubmitAdditionalReviewFormSuccess(
            reviewForms: updatedForms,
            formTacticAndId: {
              event.tactic: event.campaign.id,
            },
          ),
        );
        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: AppStrrings.campaignIsSubmittedSuccessfully,
        );
      },
    );
  }

  Future<void> _submitAllAdditionalReviewForm(
    final SubmitAllAdditionalReviewFormEvent event,
    final Emitter<AdditionalFormReviewState> emit,
  ) async {
    emit(
      SubmitAdditionalReviewFormBulkLoading(
        reviewForms: state.reviewForms,
      ),
    );

    final result = await _campaignRepository.reviewCampaignUpdateAndSubmitAll(
      event.froms,
      draftId: event.draftId,
      isUpdate: event.isUpdate,
    );

    result.fold(
      (final error) {
        emit(
          SubmitAdditionalReviewFormFailed(
            reviewForms: state.reviewForms,
            errorMessage:
                error.message ?? AppStrrings.failedToSubmitReviewForms,
          ),
        );
        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: error.message ?? AppStrrings.failedToSubmitReviewForm,
          webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
          textColor: Colors.white,
        );
      },
      (final response) {
        emit(
          SubmitAllAdditionalReviewFormSuccess(
            reviewForms: Map<String, Map<String, List<Campaign>>>.from({}),
          ),
        );

        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: AppStrrings.campaignsAreSubmittedSuccessfully,
        );
      },
    );
  }

  Future<void> _deleteAdditionalReviewForm(
    final DeleteAdditionalReviewFormEvent event,
    final Emitter<AdditionalFormReviewState> emit,
  ) async {
    final String tactic = event.tacticAndId.keys.first;
    final String fromId = event.tacticAndId.values.first;

    emit(
      DeleteAdditionalReviewFormLoading(
        tacticAndId: event.tacticAndId,
        reviewForms: state.reviewForms,
      ),
    );

    final result = await _campaignRepository
        .removeCampaignForm(event.tacticAndId.values.first);

    result.fold(
      (final error) {
        emit(
          DeleteAdditionalReviewFormFailed(
            tacticAndId: event.tacticAndId,
            reviewForms: state.reviewForms,
            errorMessage: error.message ?? AppStrrings.failedToDeleteReviewForm,
          ),
        );
        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: error.message ?? AppStrrings.failedToDeleteReviewForm,
          webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
          textColor: Colors.white,
        );
      },
      (final response) {
        // Clone old reviewForms
        final updatedForms = Map<String, Map<String, List<Campaign>>>.from(
          state.reviewForms ?? {},
        );

        if (updatedForms[event.parentProgramKey]!.containsKey(tactic)) {
          for (int i = 0;
              i < updatedForms[event.parentProgramKey]![tactic]!.length;
              i++) {
            if (updatedForms[event.parentProgramKey]![tactic]![i].id ==
                fromId) {
              updatedForms[event.parentProgramKey]![tactic]!.removeAt(i);

              if (updatedForms[event.parentProgramKey]![tactic]!.isEmpty) {
                updatedForms[event.parentProgramKey]!.remove(tactic);
              }

              break;
            }
          }
        }

        if (updatedForms[event.parentProgramKey] != null &&
            updatedForms[event.parentProgramKey]!.isEmpty) {
          updatedForms.remove(event.parentProgramKey);
        }

        emit(
          DeleteAdditionalReviewFormSuccess(
            tacticAndId: event.tacticAndId,
            reviewForms: updatedForms,
            message: response,
          ),
        );
        showToast(
          toastLength: Toast.LENGTH_LONG,
          msg: AppStrrings.campaignDeletedSuccessfully,
        );
      },
    );
  }
}
