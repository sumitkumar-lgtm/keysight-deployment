import 'dart:async';
import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description.dart';
import 'package:campaign_flutter_frontend/core/models/admin_campaign_fields/update_field_description_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'admin_campaign_fields_state.dart';
part 'admin_campaign_fields_event.dart';

class AdminCampaignFieldsBloc
    extends Bloc<AdminCampaignFieldsEvent, AdminCampaignFieldsState> {
  AdminCampaignFieldsBloc() : super(const FieldsInitial()) {
    on<LoadFields>(_loadCampaignFields);

    on<UpdateFields>(_updateFields);
    on<CampaignFieldsDescriptionEvent>(_updateCampaignFieldDescription);
  }

  final AdminCampaignFieldsRepository _repository =
      getIt.get<AdminCampaignFieldsRepository>();

  FutureOr<void> _updateFields(final event, final emit) async {
    try {
      final response = await _repository
          .updateAdminCampaignFields(event.updateAdminCampaignFieldsRequest);
      response.fold((final error) {
        emit(FieldsError(error.message.toString()));
      }, (final res) {
        emit(FieldsUpdated(updateResponse: res));
      });
    } on Exception catch (e) {
      emit(FieldsError(e.toString()));
    }
  }

  FutureOr<void> _loadCampaignFields(
    final LoadFields event,
    final Emitter<AdminCampaignFieldsState> emit,
  ) async {
    try {
      emit(const FieldsLoading());
      final response = await _repository.loadAdminCampaignFields();
      response.fold((final error) {
        emit(FieldsError(error.message.toString()));
      }, (final res) {
        emit(FieldsLoaded(response: res));
      });
    } on Exception catch (e) {
      emit(FieldsError(e.toString()));
    }
  }

  Future<void> _updateCampaignFieldDescription(
    final CampaignFieldsDescriptionEvent event,
    final Emitter<AdminCampaignFieldsState> emit,
  ) async {
    try {
      final res =
          await _repository.updateAdminCampaignDescriptionFields(event.request);
      res.fold(
        (final error) {
          showToast(
            msg: "${error.message}",
            webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
            textColor: Colors.white,
          );
        },
        (final data) {
          emit(
            CampaignUpdateFieldDescriptionSuccess(
              updateFieldDescriptionResponse: data,
            ),
          );
          showToast(
            msg: data.message ?? AppStrrings.descriptionUpdatedSuccessfully,
          );
        },
      );
    } on Exception catch (e) {
      showToast(
        msg: e.toString(),
        webBgColor: "linear-gradient(to right, #FF0000, #FF0000)",
        textColor: Colors.white,
      );
    }
  }
}
