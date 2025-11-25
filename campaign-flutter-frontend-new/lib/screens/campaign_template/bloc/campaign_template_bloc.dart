import 'dart:async';
import 'package:campaign_flutter_frontend/core/core.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/campaign_template_repository.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_event.dart';
import 'package:campaign_flutter_frontend/screens/campaign_template/bloc/campaign_template_state.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class CampaignTemplateBloc
    extends Bloc<CampaignTemplateEvent, CampaignTemplateState> {
  CampaignTemplateBloc() : super(const CampaignTemplateInitial()) {
    on<LoadCampaignTemplate>(_loadCampaignFields);

    on<DeleteCampaignTemplate>(_deleteCampaignTemplate);
    on<AddCampaignTemplate>(_addcampaignTemplate);
    on<UpdateCampaignTemplate>(_updatecampaignTemplate);
  }

  final CampaignTemplateRepository _repository =
  getIt.get<CampaignTemplateRepository>();

  FutureOr<void> _addcampaignTemplate(final AddCampaignTemplate event, final emit) async {
    try {
      final response = await _repository
          .addCampaignTemplate(event.addCampaignTemplateRequest);
      response.fold((final error) {
        emit(CampaiginTemplateError(error.message.toString()));
      }, (final res) {
        emit(AddCampaignTemplateState(res));
      });
    } on Exception catch (e) {
      emit(CampaiginTemplateError(e.toString()));
    }
  }

  FutureOr<void> _loadCampaignFields(
    final LoadCampaignTemplate event,
    final Emitter<CampaignTemplateState> emit,
  ) async {
    try {
      emit(const CampaignTemplateLoading());
      final response = await _repository.loadCampaignTemplate();
      response.fold((final error) {
        emit(CampaiginTemplateFetchError(error.message.toString()));
      }, (final res) {
        emit(CampaignTemplateLoaded(response: res));
      });
    } on Exception catch (e) {
      showToast(
        msg: e.toString(),
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
      );
      emit(CampaiginTemplateFetchError(e.toString()));
    }
  }

  FutureOr<void> _deleteCampaignTemplate(
    final DeleteCampaignTemplate event,
    final Emitter<CampaignTemplateState> emit,
  ) async {
    try {
      emit(const CampaignTemplateLoading());
      final response =
          await _repository.deleteCampaignTemplate(event.campaignId);
      response.fold((final error) {
        emit(CampaiginTemplateError(error.message.toString()));
      }, (final res) {
        emit(CampaignTemplateDeleted(res));
      });
    } on Exception catch (e) {
      emit(CampaiginTemplateError(e.toString()));
    }
  }

  FutureOr<void> _updatecampaignTemplate(
    final UpdateCampaignTemplate event,
    final emit,
  ) async {
    try {
      final response = await _repository
          .updateCampaignTemplate(event.updateCampaignTemplateRequest);
      response.fold((final error) {
        emit(CampaiginTemplateError(error.message.toString()));
      }, (final res) {
        emit(UpdateCampaignTemplateState(res));
      });
    } on Exception catch (e) {
      emit(CampaiginTemplateError(e.toString()));
    }
  }
}
