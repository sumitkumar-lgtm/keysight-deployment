import 'dart:async';
import 'package:campaign_flutter_frontend/core/data/repositories/repositories.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/campaign_filters_request.dart';
import 'package:campaign_flutter_frontend/core/utils/app_strrings_const.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'export_campaign_event.dart';
part 'export_campaign_state.dart';

class ExportCampaignBloc
    extends Bloc<ExportCampaignEvent, ExportCampaignState> {
  ExportCampaignBloc() : super(ExportCampaignStateInitial()) {
    on<ExportCampaignsEvent>(_exportCampaign);
  }

  final CampaignRepository _campaignRepository =
  getIt.get<CampaignRepository>();

  Future<void> _exportCampaign(
    final ExportCampaignsEvent event,
    final Emitter<ExportCampaignState> emit,
  ) async {
    try {
      emit(ExportCampaignLoading());
      final response = await _campaignRepository.exportCampaign(
        event.filtersRequest,
      );
      await response.fold((final error) {
        emit(
          ExportCampaignFail(
            error.message ?? AppStrrings.errorUpdatingCampaign,
          ),
        );
      }, (final response) async {
        emit(const ExportCampaignSuccess());
      });
    } on Exception catch (_) {
      emit(const ExportCampaignFail(AppStrrings.errorUpdatingCampaign));
    }
  }
}
