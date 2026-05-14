const String appBackendBaseUrl = String.fromEnvironment(
  'APP_BACKEND_BASE_URL',
  defaultValue: 'http://127.0.0.1:8787',
);

final Uri appBackendBaseUri = Uri.parse(appBackendBaseUrl);
