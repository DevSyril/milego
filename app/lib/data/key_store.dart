import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the database key is kept. Each [slot] holds its own key.
abstract interface class DatabaseKeyStore {
  Future<String?> read({String slot});
  Future<void> write(String key, {String slot});
}

/// The slot of a budget that never had to replace its key.
const defaultKeySlot = 'database_key';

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

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read({String slot = defaultKeySlot}) =>
      _storage.read(key: slot);

  @override
  Future<void> write(String key, {String slot = defaultKeySlot}) =>
      _storage.write(key: slot, value: key);
}
