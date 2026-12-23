import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _keyName = 'neovie_db_key';

/// Where the database key is kept.
abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String key);
}

/// The Android Keystore, through flutter_secure_storage.
class SecureKeyStore implements KeyStore {
  const SecureKeyStore([this.storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage storage;

  @override
  Future<String?> read() => storage.read(key: _keyName);

  @override
  Future<void> write(String key) => storage.write(key: _keyName, value: key);
}

/// A new random 256-bit key, as 64 hex characters.
String newDatabaseKey() {
  final random = Random.secure();
  return List.generate(
    32,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// The database exists but its key is gone: it cannot be read any more.
class MissingKeyException implements Exception {
  const MissingKeyException();
}

/// Returns the key of [store], creating it when there is none. When
/// [databaseExists], a missing key is an error: a new key would only hide it.
Future<String> loadOrCreateKey(
  KeyStore store, {
  bool databaseExists = false,
}) async {
  final existing = await store.read();
  if (existing != null) return existing;
  if (databaseExists) throw const MissingKeyException();
  final key = newDatabaseKey();
  await store.write(key);
  return key;
}
