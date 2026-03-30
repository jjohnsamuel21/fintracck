import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper around flutter_secure_storage.
/// All token operations go through here — never access storage directly.
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _keyAccessToken = 'ft_access_token';
  static const _keyRefreshToken = 'ft_refresh_token';
  static const _keyAppPin = 'ft_app_pin';

  // ── Access Token ──────────────────────────────────────────
  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _keyAccessToken, value: token);

  Future<String?> getAccessToken() =>
      _storage.read(key: _keyAccessToken);

  Future<void> deleteAccessToken() =>
      _storage.delete(key: _keyAccessToken);

  // ── Refresh Token ─────────────────────────────────────────
  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _keyRefreshToken, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: _keyRefreshToken);

  Future<void> deleteRefreshToken() =>
      _storage.delete(key: _keyRefreshToken);

  // ── App PIN ───────────────────────────────────────────────
  Future<void> savePin(String pin) =>
      _storage.write(key: _keyAppPin, value: pin);

  Future<String?> getPin() => _storage.read(key: _keyAppPin);

  Future<bool> hasPin() async =>
      (await _storage.read(key: _keyAppPin)) != null;

  // ── Clear All ─────────────────────────────────────────────
  Future<void> clearAll() => _storage.deleteAll();
}
