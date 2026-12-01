import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SessionStorage {
  Future<String?> read();
  Future<void> save(String token);
  Future<bool> clearIfCurrent(String token);
  Future<void> clear();
}

class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage(this._storage);
  final FlutterSecureStorage _storage;
  static const _key = 'futurehube.session.token';
  Future<void> _tail = Future.value();
  Future<T> _ordered<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<String?> read() => _ordered(() => _storage.read(key: _key));

  @override
  Future<void> save(String token) =>
      _ordered(() => _storage.write(key: _key, value: token));

  @override
  Future<void> clear() => _ordered(() => _storage.delete(key: _key));

  @override
  Future<bool> clearIfCurrent(String token) => _ordered(() async {
    if (await _storage.read(key: _key) != token) return false;
    await _storage.delete(key: _key);
    return true;
  });
}
