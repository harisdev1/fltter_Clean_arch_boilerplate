import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SecureStorage {
  SecureStorage(this._storage);
  final FlutterSecureStorage _storage;
  static const _session = 'taskline_session';

  Future<String?> readToken() => _storage.read(key: _session);
  Future<void> writeToken(String value) =>
      _storage.write(key: _session, value: value);
  Future<void> clearToken() => _storage.delete(key: _session);
}
