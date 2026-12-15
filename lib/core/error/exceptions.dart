sealed class DataException implements Exception {
  const DataException();
}

final class ServerException extends DataException {
  const ServerException();
}

final class NetworkException extends DataException {
  const NetworkException();
}

final class CacheException extends DataException {
  const CacheException();
}

final class UnauthorizedException extends DataException {
  const UnauthorizedException();
}

final class InvalidCodeException extends DataException {
  const InvalidCodeException();
}

final class UnexpectedException extends DataException {
  const UnexpectedException();
}
