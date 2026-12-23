import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secrets live here and only here (MASVS-STORAGE-1): ABS tokens now,
/// the Gemini key later. Never mirror values into prefs or logs.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  static const _kAccessToken = 'abs.accessToken';
  static const _kRefreshToken = 'abs.refreshToken';
  static const _kGeminiKey = 'gemini.apiKey';

  Future<String?> readGeminiKey() => _storage.read(key: _kGeminiKey);

  Future<void> writeGeminiKey(String key) =>
      _storage.write(key: _kGeminiKey, value: key);

  Future<void> deleteGeminiKey() => _storage.delete(key: _kGeminiKey);

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);
  Future<String?> readRefreshToken() => _storage.read(key: _kRefreshToken);

  Future<void> writeTokens(
      {required String access, required String? refresh}) async {
    await _storage.write(key: _kAccessToken, value: access);
    if (refresh != null) {
      await _storage.write(key: _kRefreshToken, value: refresh);
    }
  }

  Future<void> deleteTokens() async {
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kRefreshToken);
  }
}
