class DeleteUserRequest {
  DeleteUserRequest({required this.id});
  final String? id;

  Map<String, dynamic> toMap() {
    return {
      "id": id,
    };
  }

  DeleteUserRequest copyWith({
    final String? id,
  }) {
    return DeleteUserRequest(
      id: id ?? this.id,
    );
  }
}
