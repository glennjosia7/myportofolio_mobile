import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

const _configuredApiBaseUrl = String.fromEnvironment('API_BASE_URL');

String resolveApiBaseUrl({
  String configured = _configuredApiBaseUrl,
  bool isWeb = kIsWeb,
  bool isRelease = kReleaseMode,
}) {
  final trimmed = configured.trim();
  if (trimmed.isNotEmpty) return trimmed;
  if (!isRelease && isWeb) return 'http://127.0.0.1:8000';
  return 'http://10.0.2.2:8000';
}

String get apiBaseUrl => resolveApiBaseUrl();
