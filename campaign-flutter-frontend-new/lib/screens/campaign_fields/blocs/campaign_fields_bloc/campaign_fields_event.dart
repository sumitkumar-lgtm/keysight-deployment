part of 'campaign_fields_bloc.dart';

sealed class CampaignFieldsEvent extends Equatable {
  const CampaignFieldsEvent();

  @override
  List<Object?> get props => [];
}

final class GetCampaignFieldsEvent extends CampaignFieldsEvent {
  const GetCampaignFieldsEvent({
    required this.fieldName,
    this.isLoaderRun = true,
  });
  final String fieldName;
  final bool isLoaderRun;
  @override
  List<Object?> get props => [fieldName, isLoaderRun];
}

final class GetEmailGroupsEvent extends CampaignFieldsEvent {
  const GetEmailGroupsEvent();
}

final class AddCampaignFieldEvent extends CampaignFieldsEvent {
  const AddCampaignFieldEvent({
    required this.fieldName,
    required this.displayValue,
    required this.value,
    this.backendValue,
    this.dependentField,
    this.canvasData,
  });
  final String fieldName;
  final String displayValue;
  final String value;
  final String? backendValue;
  final String? dependentField;
  final List<CanvasItem>? canvasData;
  @override
  List<Object?> get props => [
        fieldName,
        value,
        backendValue,
        dependentField,
        canvasData,
        displayValue,
      ];
}

final class UpdateCampaignFieldEvent extends CampaignFieldsEvent {
  const UpdateCampaignFieldEvent({
    required this.fieldName,
    required this.oldValue,
    required this.value,
    required this.displayValue,
    this.backendValue,
    this.dependentField,
    this.canvasData,
  });
  final String fieldName;
  final String oldValue;
  final String value;
  final String? displayValue;
  final String? backendValue;
  final String? dependentField;
  final List<CanvasItem>? canvasData;
  @override
  List<Object?> get props => [
        fieldName,
        oldValue,
        value,
        displayValue,
        backendValue,
        dependentField,
        canvasData,
      ];
}

final class DeleteCampaignFieldEvent extends CampaignFieldsEvent {
  const DeleteCampaignFieldEvent({
    required this.fieldName,
    required this.value,
    this.dependentField,
    this.isCanvasDelete,
    this.canvasType,
  });
  final String fieldName;
  final String value;
  final String? dependentField;
  final bool? isCanvasDelete;
  final String? canvasType;

  @override
  List<Object?> get props =>
      [fieldName, value, dependentField, isCanvasDelete, canvasType];
}
