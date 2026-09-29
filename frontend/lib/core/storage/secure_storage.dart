import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CISecureStorage {
  CISecureStorage._();
  static final CISecureStorage instance = CISecureStorage._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    wOptions: WindowsOptions(useBackwardCompatibility: true),
  );

  static const String _accessTokenKey = 'ci_access_token';
  static const String _refreshTokenKey = 'ci_refresh_token';

  // Fallback in-memory map for platforms with sandbox limitations
  final Map<String, String> _memCache = {};

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _memCache[_accessTokenKey] = accessToken;
    _memCache[_refreshTokenKey] = refreshToken;
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    } catch (_) {
      // In-memory fallback is preserved
    }
  }

  Future<String?> getAccessToken() async {
    if (_memCache.containsKey(_accessTokenKey)) {
      return _memCache[_accessTokenKey];
    }
    try {
      final token = await _storage.read(key: _accessTokenKey);
      if (token != null) _memCache[_accessTokenKey] = token;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getRefreshToken() async {
    if (_memCache.containsKey(_refreshTokenKey)) {
      return _memCache[_refreshTokenKey];
    }
    try {
      final token = await _storage.read(key: _refreshTokenKey);
      if (token != null) _memCache[_refreshTokenKey] = token;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    _memCache.clear();
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}
