import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/secure_storage.dart';

@lazySingleton
class AuthLocalDataSource {
  AuthLocalDataSource(this._storage);
  final SecureStorage _storage;

  Future<String?> readToken() => _access(_storage.readToken);
  Future<void> writeToken(String token) =>
      _access(() => _storage.writeToken(token));
  Future<void> clearToken() => _access(_storage.clearToken);

  Future<T> _access<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Exception {
      throw const CacheException();
    }
  }
}
