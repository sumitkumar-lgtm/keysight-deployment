class EnviornmentConfig {
  static String get baseUrl {
    return const String.fromEnvironment('BASE_URL');
  }

  static String get clientId {
    return const String.fromEnvironment('CLIENT_ID');
  }

  static String get tenantId {
    return const String.fromEnvironment('TENANT_ID');
  }

  static String get redirectUriMobile {
    return const String.fromEnvironment('REDIRECT_URI_MOBILE');
  }

  static String get redirectUriWeb {
    return const String.fromEnvironment('REDIRECT_URI_WEB');
  }
}
