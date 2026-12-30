import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the database key is kept.
abstract interface class DatabaseKeyStore {
  Future<String?> read();
  Future<void> write(String key);
}

/// Keeps the key in the phone's vault, encrypted by the Android Keystore.
final class SecureKeyStore implements DatabaseKeyStore {
  SecureKeyStore({String namespace = 'milego'})
    : _storage = FlutterSecureStorage(
        aOptions: AndroidOptions(
          storageNamespace: namespace,
          // The default erases the key on any read error, which would make
          // the budget unreadable for good.
          resetOnError: false,
        ),
      );

  static const _entry = 'database_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _entry);

  @override
  Future<void> write(String key) => _storage.write(key: _entry, value: key);
}
