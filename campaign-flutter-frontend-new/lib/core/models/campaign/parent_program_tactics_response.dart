class ParentProgramTacticsResponse {
  ParentProgramTacticsResponse({
    required this.success,
    this.mesage,
    this.result,
  });

  factory ParentProgramTacticsResponse.fromJson(final Map<String, dynamic> json) {
    return ParentProgramTacticsResponse(
      success: json['success'] ?? false,
      mesage: json['message'],
      result: List.from(json['result']),
    );
  }

  final bool success;
  final String? mesage;
  final List<String>? result;
}
