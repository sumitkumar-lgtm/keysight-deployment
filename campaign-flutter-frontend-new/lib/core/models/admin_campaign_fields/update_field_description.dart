class UpdateFieldDescriptionRequest {

  UpdateFieldDescriptionRequest({
    this.fieldName,
    this.description,
  });

  String? fieldName;
  String? description;

  Map<String, dynamic> toMap() {
    return {
      'fieldName': fieldName,
      'description': description,
    };
  }

  UpdateFieldDescriptionRequest copyWith({
    final String? fieldName,
    final String? description,
  }) {
    return UpdateFieldDescriptionRequest(
      fieldName: fieldName ?? this.fieldName,
      description: description ?? this.description,
    );
  }
}
