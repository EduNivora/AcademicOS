class EdunivoraApiConfig {
  EdunivoraApiConfig._();

  static const String noticesBaseUrl = String.fromEnvironment(
    'EDUNIVORA_NOTICES_BASE_URL',
    defaultValue:
        'https://br-late-bread-bajll3is-notices.compute.c-8.eu-central-1.aws.neon.tech',
  );

  static const String aiBaseUrl = String.fromEnvironment(
    'EDUNIVORA_AI_BASE_URL',
    defaultValue:
        'https://br-late-bread-bajll3is-ai.compute.c-8.eu-central-1.aws.neon.tech',
  );

  static const String authBaseUrl = String.fromEnvironment(
    'EDUNIVORA_AUTH_BASE_URL',
    defaultValue:
        'https://ep-dry-leaf-baac97v8.neonauth.c-8.eu-central-1.aws.neon.tech/edunivora/auth',
  );

  static const int oauthLoopbackPort = 43821;
  static const String oauthLoopbackOrigin =
      'http://localhost:$oauthLoopbackPort';
  static const String oauthCallbackPath = '/auth/callback';
  static const String oauthErrorPath = '/auth/error';
  static const String oauthDeepLinkScheme = 'edunivora';
  static const String oauthDeepLinkHost = 'auth';
  static const String oauthDeepLinkCallbackPath = '/callback';
}
