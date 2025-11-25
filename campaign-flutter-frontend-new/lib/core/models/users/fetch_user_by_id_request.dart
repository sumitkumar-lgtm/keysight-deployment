class FetchUserByIdRequest {
  FetchUserByIdRequest({required this.userId});

  final String userId;

  Map<String, dynamic> toMap() {
    return {
      "userId" : userId,
    };
  }
}