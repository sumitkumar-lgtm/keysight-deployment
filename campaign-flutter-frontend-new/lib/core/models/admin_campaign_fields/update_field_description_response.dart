class UpdateFieldDescriptionResponse {

  UpdateFieldDescriptionResponse({this.success, this.message});

  UpdateFieldDescriptionResponse.fromJson(final Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
  }

  bool? success;
  String? message;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    return data;
  }
}
