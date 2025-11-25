class FormValidator {
  static bool isValidUrl(final String input) {
    final uri = Uri.tryParse(input);
    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.hasAuthority;
  }

  /// Validates the required field.
  static String? validateRequired(final String? value, final String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }
    return null; // Return null if the input is valid
  }

  /// Validates the required field.
  static String? validateProgramDescriptor(final String? value, final String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }
    if (value.length > 15) {
      return 'Must be 15 characters or fewer.';
    }
    final regex = RegExp(r'^[a-zA-Z0-9 _-]+$');
    if (!regex.hasMatch(value)) {
      return 'Only letters, numbers, -, _ and spaces are allowed.';
    }
    return null; // Valid
  }

  static String? validateTemplateName(final String? value, final String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? validateTemplateDescription(final String? value, final String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? validateFieldDescription(final String? value, final String fieldName) {
    if (value == null) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? validateTemplateId(final String? value, final String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? lastNameValidator(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last Name is required';
    }

    final trimmed = value.trim();

    if (trimmed.length < 2) {
      return 'Last Name must be at least 2 characters long';
    }

    if (trimmed.length > 50) {
      return 'Max 50 characters allowed';
    }

    if (!RegExp(r"^[A-Za-z' -]+$").hasMatch(trimmed)) {
      return 'Only letters, -, ’ are allowed';
    }

    return null;
  }

  static String? firstNameValidator(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First Name is required';
    }

    final trimmed = value.trim();

    if (trimmed.length < 2) {
      return 'First Name must be at least 2 characters long';
    }

    if (trimmed.length > 50) {
      return 'Max 50 characters allowed';
    }

    if (!RegExp(r"^[A-Za-z' -]+$").hasMatch(trimmed)) {
      return 'Only letters, -, ’ are allowed';
    }

    return null;
  }

  static String? displayNameValueValidator(final String? value, final String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < 2) {
      return 'Min 2 chars';
    }
    if (value.length > 100) {
      return 'Max 100 chars';
    }
    if (!RegExp(r"^[A-Za-z' -]+$").hasMatch(value)) {
      return 'Only letters, -, ’ are allowed';
    }
    return null;
  }

  static String? abbreviationValidator(final String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Abbreviation is required';
    }
    if (value.length < 2) {
      return 'Min 2 chars';
    }
    if (value.length > 10) {
      return 'Max 10 chars';
    }
    if (!RegExp(r'^[A-Za-z0-9+\-()]+$').hasMatch(value)) {
      return 'Only letters, numbers, +, -, (), are allowed';
    }
    return null;
  }

  static String? validateAlphabeticName(final String? value, final String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < 2) {
      return 'Min 2 chars';
    }
    if (value.length > 100) {
      return 'Max 100 chars';
    }
    if (!RegExp(r'^[A-Za-z\s\-]{2,56}$').hasMatch(value.trim())) {
      return "Only letters, spaces, and hyphens allowed";
    }
    return null;
  }
}
