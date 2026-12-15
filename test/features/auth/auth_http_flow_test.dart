import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:flutter_clean_arch_boilerplate/core/env/env.dart';
import 'package:flutter_clean_arch_boilerplate/core/error/exceptions.dart';
import 'package:flutter_clean_arch_boilerplate/core/error/failures.dart';
import 'package:flutter_clean_arch_boilerplate/core/network/dio_client.dart';
import 'package:flutter_clean_arch_boilerplate/core/storage/secure_storage.dart';
import 'package:flutter_clean_arch_boilerplate/core/utils/app_logger.dart';
import 'package:flutter_clean_arch_boilerplate/core/utils/device_info_service.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/demo_auth_data_source.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/entities/auth_challenge.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/request_code.dart';
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/verify_code.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const config = AppConfig(Flavor.prod, 'https://taskline.invalid', '', false);
  final requests = <RequestOptions>[];
  late DioClient client;
  late SecureStorage storage;
  late AuthRepositoryImpl repository;

  void respondWith(ResponseBody Function(RequestOptions) respond) {
    client.httpClientAdapter = _StubAdapter((request) {
      requests.add(request);
      return respond(request);
    });
  }

  setUp(() async {
    requests.clear();
    FlutterSecureStorage.setMockInitialValues({});
    storage = SecureStorage(const FlutterSecureStorage());
    client = DioClient(
      config,
      storage,
      AppLogger(config),
      const DeviceDetails(platform: 'test'),
    );
    repository = AuthRepositoryImpl(
      AuthRemoteDataSource(client, DemoAuthDataSource(), config),
      AuthLocalDataSource(storage),
      config,
    );
  });

  tearDown(() => client.close());

  test(
    'normalizes input, sends typed payloads and persists the token',
    () async {
      await storage.writeToken('previous-token');
      respondWith(
        (request) => switch (request.path) {
          '/auth/challenge' => _json(200, {'challengeId': 'challenge-1'}),
          '/auth/verify' => _json(200, {'accessToken': 'new-token'}),
          _ => throw StateError('Unexpected path ${request.path}'),
        },
      );

      final requestCode = RequestCode(repository);
      final verifyCode = VerifyCode(repository);
      final result = await requestCode('  Person@Example.com ');
      const expected = AuthChallenge(
        id: 'challenge-1',
        email: 'person@example.com',
      );
      expect(result, const Right<Failure, AuthChallenge>(expected));
      expect(
        await verifyCode(expected, '123456'),
        const Right<Failure, Unit>(unit),
      );
      expect(await storage.readToken(), 'new-token');
      expect(
        await repository.restoreSession(),
        const Right<Failure, bool>(true),
      );
      expect(await repository.signOut(), const Right<Failure, Unit>(unit));
      expect(await storage.readToken(), isNull);

      expect(requests.map((request) => request.method), ['POST', 'POST']);
      expect(requests.map((request) => request.data), [
        {'email': 'person@example.com'},
        {
          'challengeId': 'challenge-1',
          'email': 'person@example.com',
          'code': '123456',
        },
      ]);
      for (final request in requests) {
        expect(request.headers['Authorization'], isNull);
        expect(request.headers['X-Client-Platform'], 'test');
        expect(request.extra['public'], isTrue);
      }
    },
  );

  test(
    'maps HTTP 422 according to the endpoint and does not persist a token',
    () async {
      respondWith(
        (_) => _json(422, {'message': 'Server text is not displayed'}),
      );
      const challenge = AuthChallenge(
        id: 'challenge-1',
        email: 'person@example.com',
      );

      final invalidCode = await repository.verifyCode(challenge, '111111');
      final rejectedChallenge = await repository.requestCode(challenge.email);
      expect(invalidCode, const Left<Failure, Unit>(InvalidCodeFailure()));
      expect(
        rejectedChallenge,
        const Left<Failure, AuthChallenge>(ServerFailure()),
      );
      expect(await storage.readToken(), isNull);
    },
  );

  test('maps malformed success payloads to ServerFailure', () async {
    respondWith(
      (request) => request.path == '/auth/challenge'
          ? _json(200, {'challengeId': 123})
          : _json(200, {'accessToken': '  '}),
    );
    const challenge = AuthChallenge(
      id: 'challenge-1',
      email: 'person@example.com',
    );

    expect(
      await repository.requestCode(challenge.email),
      const Left<Failure, AuthChallenge>(ServerFailure()),
    );
    expect(
      await repository.verifyCode(challenge, '123456'),
      const Left<Failure, Unit>(ServerFailure()),
    );
    expect(await storage.readToken(), isNull);
  });

  test('maps timeouts to NetworkFailure', () async {
    respondWith(
      (request) => throw DioException.connectionTimeout(
        timeout: const Duration(seconds: 10),
        requestOptions: request,
      ),
    );
    expect(
      await repository.requestCode('person@example.com'),
      const Left<Failure, AuthChallenge>(NetworkFailure()),
    );
  });

  test(
    'shared client attaches a bearer token and clears it after a protected 401',
    () async {
      await storage.writeToken('active-token');
      respondWith((_) => _json(401, {'message': 'Expired'}));

      await expectLater(
        client.request<Object?>(
          method: HttpMethod.get,
          path: '/profile',
          queryParameters: {'expand': 'name'},
          decode: (json) => json,
        ),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(requests.single.headers['Authorization'], 'Bearer active-token');
      expect(requests.single.uri.queryParameters, {'expand': 'name'});
      expect(await storage.readToken(), isNull);
    },
  );

  test(
    'shared client rejects an absolute URL before sending the token',
    () async {
      await storage.writeToken('active-token');
      respondWith((_) => _json(200, {}));

      await expectLater(
        client.request<Object?>(
          method: HttpMethod.get,
          path: 'https://other.invalid/profile',
          decode: (json) => json,
        ),
        throwsA(isA<UnexpectedException>()),
      );
      expect(requests, isEmpty);
    },
  );

  test(
    'domain validation rejects invalid inputs before any network request',
    () async {
      respondWith((_) => throw StateError('Invalid input reached the API'));
      const challenge = AuthChallenge(
        id: 'challenge-1',
        email: 'person@example.com',
      );

      expect(
        await RequestCode(repository)('person..name@example.com'),
        const Left<Failure, AuthChallenge>(
          InvalidInputFailure('Enter a valid email address.'),
        ),
      );
      expect(
        await VerifyCode(repository)(challenge, '12345a'),
        isA<Left<Failure, Unit>>(),
      );
      expect(requests, isEmpty);
    },
  );
}

ResponseBody _json(int status, Map<String, Object?> json) =>
    ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.respond);

  final ResponseBody Function(RequestOptions) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => respond(options);

  @override
  void close({bool force = false}) {}
}
