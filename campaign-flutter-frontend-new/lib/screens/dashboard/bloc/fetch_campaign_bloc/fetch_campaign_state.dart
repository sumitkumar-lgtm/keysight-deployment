part of 'fetch_campaign_bloc.dart';

@immutable
class FetchCampaignState extends Equatable {
  const FetchCampaignState({this.response});
  final CampaignListResponse? response;

  @override
  List<Object?> get props => [response];
}

final class FetchCampaignStateInitial extends FetchCampaignState {}

final class FetchCampaignLoading extends FetchCampaignState {
  const FetchCampaignLoading({required super.response});
}

final class FetchCampaignErr extends FetchCampaignState {
  const FetchCampaignErr({required this.error, required super.response});
  final String error;
}

final class CampaignsLoaded extends FetchCampaignState {
  const CampaignsLoaded({required super.response});
}

final class TacticsLoaded extends FetchCampaignState {
  const TacticsLoaded({required super.response});
}

final class CampaignsNameLoaded extends FetchCampaignState {
  const CampaignsNameLoaded({required super.response});
}

final class CampaignDetailLoaded extends FetchCampaignState {
  const CampaignDetailLoaded({required super.response});
}

final class CampaignUpdateSuccess extends FetchCampaignState {
  const CampaignUpdateSuccess({required super.response});
}

final class CampaignUpdateFail extends FetchCampaignState {
  const CampaignUpdateFail({required this.error, required super.response});
  final String error;
}

final class CampaignUpdateLoading extends FetchCampaignState {
  const CampaignUpdateLoading({required super.response});
}

final class EloquaSyncCompleted extends FetchCampaignState {
  const EloquaSyncCompleted({required super.response});
}
