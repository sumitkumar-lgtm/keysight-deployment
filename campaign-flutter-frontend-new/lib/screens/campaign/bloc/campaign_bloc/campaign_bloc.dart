import 'dart:developer';

import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/core.dart';
import '../../../../core/providers/campaign_request_provider.dart';

part 'campaign_event.dart';
part 'campaign_state.dart';

class CampaignBloc extends Bloc<CampaignEvent, CampaignState> {
  CampaignBloc() : super(const CampaignInitial()) {
    on<InitialCampaign>(_onInitialCampaign);
    on<LoadCampaignFields>(_onLoadCampaignFields);
    on<SaveParentProgram>(_onSaveParentProgram);
    on<SaveTaticInfo>(_onSaveTaticInfo);
    on<SaveRegionCountry>(_onSaveRegionInfo);
    on<SaveAdditionalDetails>(_onAdditionalDetails);
    on<FetchReviewCampaign>(_onFetchReviewCampaign);
    on<RemoveFormAditionalFormEvent>(_onRemoveFormAditionalForm);
    on<GenerateDescriptor>(_onGenerateDescriptor);
    on<SubmittedFormAditionalFormEvent>(_onSubmittedFormAditionalForm);
  }

  final CampaignRepository _campaignRepository =
      getIt.get<CampaignRepository>();

  Future<void> _onInitialCampaign(
    final InitialCampaign event,
    final Emitter<CampaignState> emit,
  ) async {
    emit(state.copyWith(step: CampaignStep.step1));
  }

  Future<void> _onLoadCampaignFields(
    final LoadCampaignFields event,
    final Emitter<CampaignState> emit,
  ) async {
    try {
      emit(const CampaignLoading());
      final response = await _campaignRepository.loadCampaignFields();
      response.fold((final error) {
        emit(const ErrorCampaignState().copyWith(isLoading: false));
      }, (final res) {
        emit(
          CampaignFieldsLoaded(
            step: CampaignStep.step1,
            campaignFields: res.campaignField,
            isLoading: false,
          ),
        );
      });
    } on Exception catch (_) {
      emit(const ErrorCampaignState().copyWith(isLoading: false));
    }
  }

  Future<void> _onSaveParentProgram(
    final SaveParentProgram event,
    final Emitter<CampaignState> emit,
  ) async {
    emit(state.copyWith(step: CampaignStep.step2));
  }

  Future<void> _onSaveTaticInfo(
    final SaveTaticInfo event,
    final Emitter<CampaignState> emit,
  ) async {
    emit(state.copyWith(step: CampaignStep.step3));
  }

  Future<void> _onSaveRegionInfo(
    final SaveRegionCountry event,
    final Emitter<CampaignState> emit,
  ) async {
    final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    if (request == null) {
      emit(const ErrorCampaignState().copyWith(isLoading: false));
      return;
    }
    emit(
      CampaignLoading(
        step: CampaignStep.step4,
        campaignFields: state.campaignFields,
        isLoading: false,
      ),
    );
    if (request.draftId != null) {
      final response = await _campaignRepository.editCampaignInfo(request);
      response.fold((final error) {
        showToast(
          msg: error.message ?? AppStrrings.somethingWentWrong,
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(
          ErrorCampaignState(
            step: CampaignStep.step3,
            campaignFields: state.campaignFields,
            isLoading: false,
          ),
        );
      }, (final res) {
        emit(
          CampaignEdited(
            step: CampaignStep.step3,
            campaignFields: state.campaignFields,
            isLoading: false,
            successResponse: res,
          ),
        );
      });
    } else {
      final response = await _campaignRepository.createCampaign(request);
      response.fold((final error) {
        showToast(
          msg: error.message ?? AppStrrings.somethingWentWrong,
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(
          ErrorCampaignState(
            step: CampaignStep.step3,
            campaignFields: state.campaignFields,
            isLoading: false,
          ),
        );
      }, (final res) {
        emit(
          CampaignCreated(
            step: CampaignStep.step3,
            campaignFields: state.campaignFields,
            isLoading: false,
            campaignResponse: res,
          ),
        );
      });
    }
  }

  Future<void> _onAdditionalDetails(
    final SaveAdditionalDetails event,
    final Emitter<CampaignState> emit,
  ) async {
    // final request = getIt.get<CampaignRequestProvider>().campaignRequest;
    // if (request == null) {
    //   emit(ErrorCampaignState().copyWith(isLoading: false));
    //   return;
    // }
    // final response = await _campaignRepository.createCampaign(request);
    // response.fold((error) {
    //   showToast(msg: error.message ?? "Something went wrong.");
    //   emit(ErrorCampaignState(
    //     step: CampaignStep.step3,
    //     campaignFields: state.campaignFields,
    //     isLoading: false,
    //   ));
    // }, (res) {
    //   getIt.get<CampaignRequestProvider>().clearCampaignRequest();
    //   emit(CampaignCreated(
    //     step: CampaignStep.step3,
    //     campaignFields: state.campaignFields,
    //     isLoading: false,
    //     campaignResponse: res,
    //   ));
    // });
  }

  Future<void> _onSubmittedFormAditionalForm(
    final SubmittedFormAditionalFormEvent event,
    final Emitter emit,
  ) async {
    if (state is! ReviewDraftLoaded) return;

    try {
      final currentState = state as ReviewDraftLoaded;

      final Map<String, Map<String, List<Campaign>>> updatedDraftTactics =
          Map.of(currentState.result.draftTactics ?? {});

      if (!updatedDraftTactics.containsKey(event.parentProgranKey)) {
        return;
      }

      // single form submit

      if (event.singleFormKeyAndId != null) {
        final String key = event.singleFormKeyAndId!.keys.first;
        final String formId = event.singleFormKeyAndId!.values.first;

        for (final loadedDataEntity
            in updatedDraftTactics[event.parentProgranKey]!.entries) {
          if (loadedDataEntity.key == key) {
            for (var loadedDataKeyItemIndex = 0;
                loadedDataKeyItemIndex < loadedDataEntity.value.length;
                loadedDataKeyItemIndex++) {
              if (loadedDataEntity.value[loadedDataKeyItemIndex].id == formId) {
                final newCampaignData = updatedDraftTactics[
                        event.parentProgranKey]![key]![loadedDataKeyItemIndex]
                    .copyWith(isAdditionalFieldAdded: true);
                updatedDraftTactics[event.parentProgranKey]![key]![
                    loadedDataKeyItemIndex] = newCampaignData;
              }
            }
          }
        }
      }

      // mutipule form submit

      if (event.additionalFromDataMap != null) {
        for (final eventDataEntry in event.additionalFromDataMap!.entries) {
          for (final loadedDataEntity
              in updatedDraftTactics[event.parentProgranKey]!.entries) {
            if (eventDataEntry.key == loadedDataEntity.key) {
              for (final eventDataKeyItem in eventDataEntry.value) {
                for (var loadedDataKeyItemIndex = 0;
                    loadedDataKeyItemIndex < loadedDataEntity.value.length;
                    loadedDataKeyItemIndex++) {
                  if (eventDataKeyItem.campaignId ==
                      loadedDataEntity.value[loadedDataKeyItemIndex].id) {
                    final newCampaignData =
                        updatedDraftTactics[event.parentProgranKey]![
                                eventDataEntry.key]![loadedDataKeyItemIndex]
                            .copyWith(isAdditionalFieldAdded: true);
                    updatedDraftTactics[event.parentProgranKey]![eventDataEntry
                        .key]![loadedDataKeyItemIndex] = newCampaignData;
                  }
                }
              }
            }
          }
        }
      }

      final List<Campaign> submittedCampaigns =
          updatedDraftTactics[event.parentProgranKey]!
              .values
              .expand((final list) => list)
              .where(
                (final campaign) => (campaign.isAdditionalFieldAdded == false ||
                    campaign.isAdditionalFieldAdded == null),
              )
              .toList();

      final List<Campaign> formsCount =
          updatedDraftTactics[event.parentProgranKey]!
              .values
              .expand((final list) => list)
              .toList();

      emit(
        CampaignLoading(
          step: CampaignStep.step4,
          campaignFields: state.campaignFields,
          isLoading: false,
        ),
      );

      emit(
        ReviewDraftLoaded(
          step: CampaignStep.step4,
          campaignFields: currentState.campaignFields,
          isLoading: false,
          submitedFormsCount: submittedCampaigns.length,
          formsCount: formsCount.length,
          result: ReviewResult(draftTactics: updatedDraftTactics),
        ),
      );
    } on Exception catch (e) {
      log("_onRemoveFormAditionalForm Error $e");
    }
  }

  Future<void> _onRemoveFormAditionalForm(
    final RemoveFormAditionalFormEvent event,
    final Emitter emit,
  ) async {
    if (state is! ReviewDraftLoaded) return;

    try {
      final currentState = state as ReviewDraftLoaded;

      final Map<String, Map<String, List<Campaign>>> updatedDraftTactics =
          Map.of(currentState.result.draftTactics ?? {});

      if (!updatedDraftTactics.containsKey(event.parentProgranKey)) {
        return;
      }

      // single form remove

      final List<String> keysEmptyList = [];

      if (event.singleFormKeyAndId != null) {
        final String key = event.singleFormKeyAndId!.keys.first;
        final String formId = event.singleFormKeyAndId!.values.first;

        for (final loadedDataEntity
            in updatedDraftTactics[event.parentProgranKey]!.entries) {
          if (loadedDataEntity.key == key) {
            for (var loadedDataKeyItemIndex = 0;
                loadedDataKeyItemIndex < loadedDataEntity.value.length;
                loadedDataKeyItemIndex++) {
              if (loadedDataEntity.value[loadedDataKeyItemIndex].id == formId) {
                updatedDraftTactics[event.parentProgranKey]![key]
                    ?.removeAt(loadedDataKeyItemIndex);
                // Remove element keys
                if (updatedDraftTactics[event.parentProgranKey]![key]!
                    .isEmpty) {
                  keysEmptyList.add(key);
                }
              }
            }
          }
        }

        // remove empty list

        for (final key in keysEmptyList) {
          updatedDraftTactics[event.parentProgranKey]!.remove(key);
        }
      }

      // mutipule form remove

      if (event.additionalFromDataMap != null) {
        for (final eventDataEntry in event.additionalFromDataMap!.entries) {
          for (final loadedDataEntity
              in updatedDraftTactics[event.parentProgranKey]!.entries) {
            if (eventDataEntry.key == loadedDataEntity.key) {
              for (final eventDataKeyItem in eventDataEntry.value) {
                for (var loadedDataKeyItemIndex = 0;
                    loadedDataKeyItemIndex < loadedDataEntity.value.length;
                    loadedDataKeyItemIndex++) {
                  if (eventDataKeyItem.campaignId ==
                      loadedDataEntity.value[loadedDataKeyItemIndex].id) {
                    updatedDraftTactics[event.parentProgranKey]![
                            eventDataEntry.key]
                        ?.removeAt(loadedDataKeyItemIndex);
                  }
                }
              }
            }
          }
        }
      }

      // Remove tactic which is empty

      final List<String> keysToRemove = [];

      for (final tacticAndFroms in updatedDraftTactics.entries) {
        if (tacticAndFroms.value.isEmpty) {
          keysToRemove.add(tacticAndFroms.key);
        }
      }

      for (final key in keysToRemove) {
        updatedDraftTactics.remove(key);
      }

      List<Campaign> allCampaigns;

      if (updatedDraftTactics.containsKey(event.parentProgranKey)) {
        allCampaigns = updatedDraftTactics[event.parentProgranKey]!
            .values
            .expand((final list) => list)
            .toList();
      } else {
        allCampaigns = [];
      }

      emit(
        CampaignLoading(
          step: CampaignStep.step4,
          campaignFields: state.campaignFields,
          isLoading: false,
        ),
      );

      emit(
        ReviewDraftLoaded(
          step: CampaignStep.step4,
          campaignFields: currentState.campaignFields,
          isLoading: false,
          formsCount: allCampaigns.length,
          result: ReviewResult(draftTactics: updatedDraftTactics),
        ),
      );
    } on Exception catch (e) {
      log("_onRemoveFormAditionalForm Error $e");
    }
  }

  Future<void> _onFetchReviewCampaign(
    final FetchReviewCampaign event,
    final Emitter<CampaignState> emit,
  ) async {
    if (event.runLoader) {
      emit(
        CampaignLoading(
          step: CampaignStep.step4,
          campaignFields: state.campaignFields,
          isLoading: false,
        ),
      );
    }

    final response =
        await _campaignRepository.fetchReviewCampaign(event.draftId, null);

    response.fold((final error) {
      // showToast(msg: error.message ?? "Something went wrong.");
      emit(
        ErrorCampaignState(
          step: CampaignStep.step3,
          campaignFields: state.campaignFields,
          isLoading: false,
        ),
      );
    }, (final res) {
      emit(
        ReviewDraftLoaded(
          step: CampaignStep.step4,
          campaignFields: state.campaignFields,
          isLoading: false,
          result: res.reviewResult,
        ),
      );
    });
  }

  Future<void> _onGenerateDescriptor(
    final GenerateDescriptor event,
    final Emitter<CampaignState> emit,
  ) async {
    emit(
      GeneratingDescriptor(
        step: state.step,
        campaignFields: state.campaignFields,
        isLoading: false,
      ),
    );
    final response = await _campaignRepository.generateDescriptor(
      event.prompt,
      event.charLimit,
    );
    response.fold((final error) {
      emit(
        ErrorCampaignState(
          step: state.step,
          campaignFields: state.campaignFields,
          isLoading: false,
        ),
      );
    }, (final res) {
      emit(
        GeneratedDescriptor(
          step: state.step,
          campaignFields: state.campaignFields,
          isLoading: false,
          generatedDescriptor: res.result.generatedDescriptor,
        ),
      );
    });
  }
}
