import 'dart:async';
import 'package:campaign_flutter_frontend/core/data/repositories/repositories.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_update_request.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:campaign_flutter_frontend/core/utils/helper_functions.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'fetch_campaign_event.dart';
part 'fetch_campaign_state.dart';

class FetchCampaignBloc extends Bloc<FetchCampaignEvent, FetchCampaignState> {
  FetchCampaignBloc() : super(FetchCampaignStateInitial()) {
    on<FetchCampaignsEvent>(_fetchCampainsByFilter);
    on<UpdateCampaignEvent>(_updateCampaign);
    on<SyncWithEloqua>(_syncWithEloqua);
  }

  final CampaignRepository _campaignRepository =
  getIt.get<CampaignRepository>();

  Future<void> _syncWithEloqua(final event, final emit) async {
    emit(FetchCampaignLoading(response: state.response));
    try {
      final response = await _campaignRepository.syncCampaign();
      response.fold((final error) {
        showToast(
          msg: error.message.toString(),
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(
          FetchCampaignErr(
            error: error.message.toString(),
            response: state.response,
          ),
        );
      }, (final res) {
        showToast(msg: res.message!);
        emit(EloquaSyncCompleted(response: state.response));
      });
    } on Exception catch (e) {
      showToast(
        msg: e.toString(),
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
      );
      emit(FetchCampaignErr(error: e.toString(), response: state.response));
    }
  }

  Future<void> _fetchCampainsByFilter(
    final FetchCampaignsEvent event,
    final Emitter<FetchCampaignState> emit,
  ) async {
    try {
      emit(FetchCampaignLoading(response: state.response));
      final response = await _campaignRepository.fetchCampaignsByFilter(
        event.filtersRequest,
      );
      await response.fold((final error) {
        showToast(
          msg: error.message.toString(),
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(
          FetchCampaignErr(
            error: error.message ?? AppStrrings.errorFetchingCampaigns,
            response: state.response,
          ),
        );
      }, (final response) async {
        if ((event.filtersRequest.tacticSubType != null &&
            event.filtersRequest.parentProgram != null)) {
          emit(CampaignsNameLoaded(response: response));
        } else if (event.filtersRequest.parentProgram?.isNotEmpty ?? false) {
          emit(TacticsLoaded(response: response));
        } else if (event.filtersRequest.campaignId?.isNotEmpty ?? false) {
          emit(CampaignDetailLoaded(response: response));
        } else {
          emit(CampaignsLoaded(response: response));
        }
      });
    } on Exception catch (e) {
      showToast(msg: e.toString());
      emit(
        FetchCampaignErr(
          error: AppStrrings.errorFetchingCampaigns,
          response: state.response,
        ),
      );
    }
  }

  Future<void> _updateCampaign(
    final UpdateCampaignEvent event,
    final Emitter<FetchCampaignState> emit,
  ) async {
    try {
      emit(CampaignUpdateLoading(response: state.response));
      final response = await _campaignRepository.updateCampaign(
        event.updateRequest,
      );
      await response.fold((final error) {
        showToast(
          msg: error.message.toString(),
          webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
        );
        emit(
          CampaignUpdateFail(
            error: error.message ?? AppStrrings.errorUpdatingCampaign,
            response: state.response,
          ),
        );
      }, (final response) async {
        emit(CampaignUpdateSuccess(response: state.response));
      });
    } on Exception catch (e) {
      showToast(
        msg: e.toString(),
        webBgColor: "linear-gradient(to right, #ff0000, #ff0000)",
      );
      emit(
        CampaignUpdateFail(
          error: AppStrrings.errorUpdatingCampaign,
          response: state.response,
        ),
      );
    }
  }
}
