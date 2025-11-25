part of 'campaign_fields_bloc.dart';

class CampaignFieldsState extends Equatable {
  const CampaignFieldsState({this.campaignFieldResponse, this.emailGroups});
  final CampaignFieldResponse? campaignFieldResponse;
  final List<String>? emailGroups;

  @override
  List<Object?> get props => [campaignFieldResponse, emailGroups];
}

final class CampaignFieldsInitial extends CampaignFieldsState {}

final class CampaignFieldsLoading extends CampaignFieldsState {
  const CampaignFieldsLoading({super.emailGroups});
}

final class CampaignFieldsLoaded extends CampaignFieldsState {
  const CampaignFieldsLoaded({
    required CampaignFieldResponse super.campaignFieldResponse,
    super.emailGroups,
  });
}

final class CampaignFieldsError extends CampaignFieldsState {
  const CampaignFieldsError({required this.message, super.emailGroups});
  final String message;

  @override
  List<Object> get props => [message];
}

final class CampaignEmailGroupLoading extends CampaignFieldsState {
  const CampaignEmailGroupLoading({
    required CampaignFieldResponse super.campaignFieldResponse,
  });
}

final class CampaignEmailGroupLoaded extends CampaignFieldsState {
  const CampaignEmailGroupLoaded({
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
}

final class CampaignEmailGroupError extends CampaignFieldsState {
  const CampaignEmailGroupError({
    super.campaignFieldResponse,
    required this.message,
  });
  final String message;

  @override
  List<Object> get props => [message];
}

final class CampaignAddFieldLoading extends CampaignFieldsState {
  const CampaignAddFieldLoading({
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
}

final class CampaignAddFieldSuccess extends CampaignFieldsState {
  const CampaignAddFieldSuccess({
    this.dropDownId,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String? dropDownId;

  @override
  List<Object> get props => [dropDownId!];
}

final class CampaignAddFieldError extends CampaignFieldsState {
  const CampaignAddFieldError({
    required this.message,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String message;

  @override
  List<Object> get props => [message];
}

final class CampaignDeleteFieldLoading extends CampaignFieldsState {
  const CampaignDeleteFieldLoading({
    required this.value,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String value;

  @override
  List<Object> get props => [value, campaignFieldResponse!];
}

final class CampaignDeleteFieldSuccess extends CampaignFieldsState {
  const CampaignDeleteFieldSuccess({
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
}

final class CampaignDeleteFieldError extends CampaignFieldsState {
  const CampaignDeleteFieldError({
    required this.message,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String message;

  @override
  List<Object> get props => [message];
}

final class CampaignUpdateFieldLoading extends CampaignFieldsState {
  const CampaignUpdateFieldLoading({
    required this.value,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String value;

  @override
  List<Object> get props => [value, campaignFieldResponse!];
}

final class CampaignUpdateFieldSuccess extends CampaignFieldsState {
  const CampaignUpdateFieldSuccess({
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
}

final class CampaignUpdateFieldError extends CampaignFieldsState {
  const CampaignUpdateFieldError({
    required this.message,
    required CampaignFieldResponse super.campaignFieldResponse,
    required super.emailGroups,
  });
  final String message;

  @override
  List<Object> get props => [message];
}
