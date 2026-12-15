import 'package:flutter/foundation.dart';

const _backendUrl = String.fromEnvironment('CHATU_BACKEND_URL');
const _statsUrl = String.fromEnvironment('CHATU_STATS_URL');
const _imprintUrl = String.fromEnvironment('CHATU_IMPRINT_URL');
const _privacyUrl = String.fromEnvironment('CHATU_PRIVACY_URL');

Uri? _httpUrl(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri;
}

Uri? get statsUrl => _httpUrl(_statsUrl);
Uri? get imprintUrl => _httpUrl(_imprintUrl);
Uri? get privacyUrl => _httpUrl(_privacyUrl);

Uri backendEndpoint(List<String> pathSegments) {
  final value = _backendUrl.isEmpty && kIsWeb ? Uri.base.origin : _backendUrl;
  final base = _httpUrl(value);
  if (base == null || base.hasQuery || base.hasFragment) {
    throw StateError('Set CHATU_BACKEND_URL to an HTTP(S) backend base URL.');
  }
  return base.replace(pathSegments: [
    ...base.pathSegments.where((segment) => segment.isNotEmpty),
    ...pathSegments,
  ]);
}
