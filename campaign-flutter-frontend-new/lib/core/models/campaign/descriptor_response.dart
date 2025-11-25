class DescriptorResponse {
  DescriptorResponse({
    required this.success,
    required this.message,
    required this.result,
  });

  factory DescriptorResponse.fromJson(final Map<String, dynamic> json) {
    return DescriptorResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      result: DescriptorResult.fromJson(json['result']),
    );
  }

  final bool success;
  final String message;
  final DescriptorResult result;
}

class DescriptorResult {
  DescriptorResult({required this.generatedDescriptor});

  factory DescriptorResult.fromJson(final Map<String, dynamic> json) {
    return DescriptorResult(
      generatedDescriptor: json['generateDescriptor'] as String,
    );
  }

  final String generatedDescriptor;
}
