import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the Gemini API key in the platform's secure storage (Android
/// Keystore, iOS Keychain). The key is never written anywhere else.
class ApiKeyStore {
  const ApiKeyStore();

  static const _name = 'gemini_api_key';
  static final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );

  Future<String?> read() => _storage.read(key: _name);

  Future<void> save(String key) =>
      _storage.write(key: _name, value: key.trim());

  Future<void> clear() => _storage.delete(key: _name);

  Future<bool> exists() => _storage.containsKey(key: _name);
}
