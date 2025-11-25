part of 'duplicate_camapigns_bloc.dart';

sealed class DuplicateCamapignsState extends Equatable {
  const DuplicateCamapignsState();

  @override
  List<Object> get props => [];
}

final class DuplicateCamapignsInitial extends DuplicateCamapignsState {}

final class DuplicateCamapignsLoading extends DuplicateCamapignsState {}

final class DuplicateCamapignsLoaded extends DuplicateCamapignsState {
  const DuplicateCamapignsLoaded({required this.campaigns});
  final List<Campaigns> campaigns;

  @override
  List<Object> get props => [campaigns];
}

final class DuplicateCamapignsError extends DuplicateCamapignsState {
  const DuplicateCamapignsError({required this.message});
  final String message;

  @override
  List<Object> get props => [message];
}
