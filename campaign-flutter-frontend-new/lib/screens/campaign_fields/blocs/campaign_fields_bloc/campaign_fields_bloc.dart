import 'package:campaign_flutter_frontend/core/data/api/campaign/campaign_field_api.dart';
import 'package:campaign_flutter_frontend/core/models/campaign_field_response_model.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';
part 'campaign_fields_event.dart';
part 'campaign_fields_state.dart';

class CampaignFieldsBloc
    extends Bloc<CampaignFieldsEvent, CampaignFieldsState> {
  CampaignFieldsBloc() : super(CampaignFieldsInitial()) {
    on<GetCampaignFieldsEvent>(_getCampaignField);
    on<AddCampaignFieldEvent>(_addCampaignField);
    on<DeleteCampaignFieldEvent>(_deleteCampaignField);
    on<UpdateCampaignFieldEvent>(_updateCampaignField);
    on<GetEmailGroupsEvent>(_getEmailGroups);
  }
  var campaignFieldApi = CampaignFieldApi();

  Future<void> _getCampaignField(
    final GetCampaignFieldsEvent event,
    final Emitter<CampaignFieldsState> emit,
  ) async {
    if (event.isLoaderRun) {
      emit(CampaignFieldsLoading(emailGroups: state.emailGroups));
    }

    try {
      final res = await campaignFieldApi.getFields(fieldName: event.fieldName);

      res.fold(
        (final error) => emit(
          CampaignFieldsError(
            message: "${error.message}",
            emailGroups: state.emailGroups,
          ),
        ),
        (final data) => emit(
          CampaignFieldsLoaded(
            campaignFieldResponse: data,
            emailGroups: state.emailGroups,
          ),
        ),
      );
    } on Exception catch (e) {
      emit(
        CampaignFieldsError(
          message: e.toString(),
          emailGroups: state.emailGroups,
        ),
      );
    }
  }

  Future<void> _getEmailGroups(
    final GetEmailGroupsEvent event,
    final Emitter<CampaignFieldsState> emit,
  ) async {
    emit(
      CampaignEmailGroupLoading(
        campaignFieldResponse: state.campaignFieldResponse!,
      ),
    );
    try {
      final res = await campaignFieldApi.getEmailGroups();

      res.fold(
        (final error) =>
            emit(CampaignEmailGroupError(message: "${error.message}")),
        (final data) => emit(
          CampaignEmailGroupLoaded(
            campaignFieldResponse: state.campaignFieldResponse!,
            emailGroups: data,
          ),
        ),
      );
    } on Exception catch (e) {
      emit(
        CampaignEmailGroupError(
          campaignFieldResponse: state.campaignFieldResponse!,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _addCampaignField(
    final AddCampaignFieldEvent event,
    final Emitter<CampaignFieldsState> emit,
  ) async {
    emit(
      CampaignAddFieldLoading(
        campaignFieldResponse: state.campaignFieldResponse!,
        emailGroups: state.emailGroups,
      ),
    );
    try {
      final res = await campaignFieldApi.addField(
        fieldName: event.fieldName,
        value: event.value,
        displayValue: event.displayValue,
        backendValue: event.backendValue,
        dependentField: event.dependentField,
        canvasData: event.canvasData,
      );
      res.fold(
        (final error) {
          emit(
            CampaignAddFieldError(
              message: "${error.message}",
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );

          showToast(
            msg: "${error.message}",
            webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
            textColor: Colors.white,
          );
        },
        (final message) {
          emit(
            CampaignAddFieldSuccess(
              dropDownId: event.value,
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );
          showToast(
            msg: message,
          );
        },
      );
    } on Exception catch (e) {
      emit(
        CampaignAddFieldError(
          message: e.toString(),
          campaignFieldResponse: state.campaignFieldResponse!,
          emailGroups: state.emailGroups,
        ),
      );
    }
  }

  Future<void> _deleteCampaignField(
    final DeleteCampaignFieldEvent event,
    final Emitter<CampaignFieldsState> emit,
  ) async {
    emit(
      CampaignDeleteFieldLoading(
        value: event.value,
        campaignFieldResponse: state.campaignFieldResponse!,
        emailGroups: state.emailGroups,
      ),
    );
    try {
      final res = await campaignFieldApi.deleteField(
        fieldName: event.fieldName,
        value: event.value,
        dependentField: event.dependentField,
        isCanvasDelete: event.isCanvasDelete,
        canvasType: event.canvasType,
      );
      res.fold(
        (final error) {
          emit(
            CampaignDeleteFieldError(
              message: "${error.message}",
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );

          showToast(
            msg: "${error.message}",
            webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
            textColor: Colors.white,
          );
        },
        (final data) {
          emit(
            CampaignDeleteFieldSuccess(
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );
          showToast(
            msg: data,
          );
        },
      );
    } on Exception catch (e) {
      emit(
        CampaignDeleteFieldError(
          message: e.toString(),
          campaignFieldResponse: state.campaignFieldResponse!,
          emailGroups: state.emailGroups,
        ),
      );
    }
  }

  Future<void> _updateCampaignField(
    final UpdateCampaignFieldEvent event,
    final Emitter<CampaignFieldsState> emit,
  ) async {
    emit(
      CampaignUpdateFieldLoading(
        value: event.value,
        campaignFieldResponse: state.campaignFieldResponse!,
        emailGroups: state.emailGroups,
      ),
    );
    try {
      final res = await campaignFieldApi.updateField(
        oldValue: event.oldValue,
        fieldName: event.fieldName,
        value: event.value,
        displayValue: event.displayValue,
        backendValue: event.backendValue,
        dependentField: event.dependentField,
        canvasData: event.canvasData,
      );
      res.fold(
        (final error) {
          emit(
            CampaignUpdateFieldError(
              message: "${error.message}",
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );

          showToast(
            msg: "${error.message}",
            webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
            textColor: Colors.white,
          );
        },
        (final data) {
          emit(
            CampaignUpdateFieldSuccess(
              campaignFieldResponse: state.campaignFieldResponse!,
              emailGroups: state.emailGroups,
            ),
          );
          showToast(
            msg: data,
          );
        },
      );
    } on Exception catch (e) {
      emit(
        CampaignUpdateFieldError(
          message: e.toString(),
          campaignFieldResponse: state.campaignFieldResponse!,
          emailGroups: state.emailGroups,
        ),
      );
    }
  }
}
