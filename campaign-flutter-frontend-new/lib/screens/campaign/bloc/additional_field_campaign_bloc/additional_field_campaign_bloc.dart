import 'package:campaign_flutter_frontend/core/data/repositories/campaign_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/additional_details_form_model.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
part 'additional_field_campaign_event.dart';
part 'additional_field_campaign_state.dart';

class AdditionalFieldCampaignBloc
    extends Bloc<AdditionalFieldCampaignEvent, AdditionalFieldCampaignState> {
  AdditionalFieldCampaignBloc()
      : super(const InitialAdditionalFieldCampaignState()) {
    on<SaveCampaignFormEvent>(_onSaveCampaignForm);
    on<SaveBulkCampaignFormEvent>(_onSaveBulkCampaignForm);
    on<RemoveCampaignFormEvent>(_onRemoveCampaignForm);
  }

  final CampaignRepository _campaignRepository =
      getIt.get<CampaignRepository>();

  void _onSaveCampaignForm(
    final SaveCampaignFormEvent event,
    final Emitter<AdditionalFieldCampaignState> emit,
  ) async {
    final firstKey = event.formData.keys.first;
    final AdditionalCampaignFormDetailsModel formData =
        event.formData[firstKey]!;
    final Map<String, String> tacticAndCampaignId = {
      firstKey: "${formData.campaignId}",
    };
    emit(
      LoadingAdditionalFieldCampaign(
        tacticAndCampaignId: tacticAndCampaignId,
      ),
    );

    final res = await _campaignRepository.saveAdditionalFieldCampaignDraftForm(
      formData,
      changeToInReview: event.changeToInReview,
    );

    res.fold((final error) {
      emit(ErrorAdditionalFieldCampaign(errorMessage: "${error.message}"));
      showToast(
        toastLength: Toast.LENGTH_LONG,
        msg: "${error.message}",
        webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
        textColor: Colors.white,
      );
    }, (final res) {
      showToast(msg: AppStrrings.campaignIsSavedSuccessfully);

      emit(
        SaveAdditionalFieldCampaign(
          tacticAndCampaignId: tacticAndCampaignId,
        ),
      );
    });
  }

  void _onSaveBulkCampaignForm(
    final SaveBulkCampaignFormEvent event,
    final Emitter<AdditionalFieldCampaignState> emit,
  ) async {
    emit(const LoadingAdditionalFieldCampaign());

    final res = await _campaignRepository
        .saveBulkAdditionalFieldCampaignDraftForm(event.formDataMap);

    res.fold((final error) {
      emit(ErrorAdditionalFieldCampaign(errorMessage: "${error.message}"));
      showToast(
        toastLength: Toast.LENGTH_LONG,
        msg: "${error.message}",
        webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
        textColor: Colors.white,
      );
    }, (final res) {
      showToast(msg: AppStrrings.campaignsAreSavedSuccessfully);
      emit(const SaveAdditionalFieldBulkCampaign());
    });
  }

  void _onRemoveCampaignForm(
    final RemoveCampaignFormEvent event,
    final Emitter<AdditionalFieldCampaignState> emit,
  ) async {
    final String formId = event.fromKeyAndIdMap.values.first;
    emit(LoadingRmoveFormCampaignState(formId: formId));
    final res = await _campaignRepository.removeCampaignForm(formId);
    res.fold((final error) {
      emit(ErrorRmoveFormCampaignState(errorMessage: "${error.message}"));
      showToast(
        toastLength: Toast.LENGTH_LONG,
        msg: "${error.message}",
        webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
        textColor: Colors.white,
      );
    }, (final res) {
      emit(
        SuccessRmoveFormCampaignState(
          fromKeyAndIdMap: event.fromKeyAndIdMap,
        ),
      );
      showToast(msg: AppStrrings.campaignDeletedSuccessfully);
    });
  }
}
