part of 'duplicate_camapigns_bloc.dart';

sealed class DuplicateCamapignsEvent extends Equatable {
  const DuplicateCamapignsEvent();

  @override
  List<Object> get props => [];
}

final class FetchDuplicateCampaignsEvent extends DuplicateCamapignsEvent {
  const FetchDuplicateCampaignsEvent({required this.campaignId});
  final String campaignId;

  @override
  List<Object> get props => [campaignId];
}
