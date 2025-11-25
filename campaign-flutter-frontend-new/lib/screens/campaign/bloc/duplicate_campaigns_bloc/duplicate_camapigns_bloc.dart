import 'package:campaign_flutter_frontend/core/data/repositories/campaign_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:campaign_flutter_frontend/core/models/campaign/fetch_campaigns_response.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'duplicate_camapigns_event.dart';
part 'duplicate_camapigns_state.dart';

class DuplicateCamapignsBloc
    extends Bloc<DuplicateCamapignsEvent, DuplicateCamapignsState> {
  DuplicateCamapignsBloc() : super(DuplicateCamapignsInitial()) {
    on<DuplicateCamapignsEvent>((final event, final emit) {});
    on<FetchDuplicateCampaignsEvent>(_fetchDuplicateCampaigns);
  }

  final CampaignRepository _campaignRepository =
      getIt.get<CampaignRepository>();

  void _fetchDuplicateCampaigns(
    final FetchDuplicateCampaignsEvent event,
    final Emitter<DuplicateCamapignsState> emit,
  ) async {
    emit(DuplicateCamapignsLoading());
    final res =
        await _campaignRepository.fetchDuplicateCampaigns(event.campaignId);
    res.fold((final error) {
      emit(DuplicateCamapignsError(message: "${error.message}"));
    }, (final res) {
      emit(DuplicateCamapignsLoaded(campaigns: res.result ?? []));
    });
  }
}
