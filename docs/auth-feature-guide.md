# Auth from sign-in screen to API

Taskline's Auth feature is a complete Flutter reference for requesting a sign-in code, verifying it, persisting the session, and protecting routes. The sample runs offline with any valid email and code `123456`. The HTTP flow uses the same screens, use cases, and repository, with an API service selected by `DEMO_MODE=false`.

## Start here if you know Angular

| Familiar Angular concept | Taskline equivalent | Where it belongs |
| --- | --- | --- |
| Routed component and its template | `LoginPage`, `OtpPage`, and leaf widgets | Presentation |
| Component store or signal-based facade | `AuthCubit` and its sealed `AuthState` variants | Presentation |
| Feature-level business operation | One callable class such as `RequestCode` | Domain |
| TypeScript interface and injection token | `AuthRepository` and its Injectable binding | Domain contract, bound at startup |
| Angular `HttpClient` and an endpoint-specific data service | Shared `DioClient.request<T>` and feature `AuthRemoteDataSource` | Core networking and feature data |
| TypeScript API interfaces plus runtime decoding | Request and response DTOs with explicit JSON conversion | Data |
| HTTP interceptor | Dio interceptor configured in `DioClient` | Core networking |
| Route configuration and guard | `GoRouter` routes and its reactive auth redirect | Core routing |
| Platform persistence service | `SecureStorage` behind `AuthLocalDataSource` | Core and feature data |
| Discriminated union or result object | Sealed Dart classes and `Either<Failure, T>` | Domain boundary |

An Angular HTTP Observable emits a response or error. In this code, the equivalent single API operation is a Dart `Future`. The Cubit exposes a stream of presentation states for rendering. The repository resolves both success and expected failure through `Either`, which the Cubit handles with `.match(onFailure, onSuccess)`.

The storage example here is for Flutter. For a browser application, use your backend's session design. Where supported, that often means server-set HttpOnly cookies with a matching CSRF strategy. Make that choice with the backend team as part of the Angular implementation.

## The feature layout

```text
lib/features/auth/
├── data/
│   ├── datasources/
│   │   ├── auth_local_data_source.dart       # secure session read, write, clear
│   │   ├── auth_remote_data_source.dart      # selects source and owns endpoint calls
│   │   └── demo_auth_data_source.dart        # five-minute, single-use demo challenge
│   ├── models/
│   │   ├── request_code_request_dto.dart     # serializes {email}
│   │   ├── verify_code_request_dto.dart      # serializes {challengeId, email, code}
│   │   ├── auth_challenge_dto.dart           # parses challenge JSON and maps to entity
│   │   └── auth_session_dto.dart             # parses access token for secure storage
│   ├── network/auth_endpoints.dart           # named Auth API paths
│   └── repositories/
│       └── auth_repository_impl.dart         # explicit repository error handling
├── domain/
│   ├── entities/auth_challenge.dart          # immutable business value
│   ├── repositories/auth_repository.dart    # four typed operations
│   └── usecases/                            # request, verify, restore, sign out
└── presentation/
    ├── cubit/                               # commands and sealed UI states
    ├── pages/                               # login and verification
    └── widgets/                             # feature-specific layout
```

Shared dependencies live in [DioClient](../lib/core/network/dio_client.dart), [SecureStorage](../lib/core/storage/secure_storage.dart), [AppRouter](../lib/core/router/app_router.dart), and [the DI modules](../lib/core/di/). These dependencies are wired at startup. Reading [the repository contract](../lib/features/auth/domain/repositories/auth_repository.dart) first gives you the feature's complete public surface.

## Case 1 · Request a code

1. [LoginPage](../lib/features/auth/presentation/pages/login_page.dart) supplies its validator and `AuthCubit.requestCode` callback to `_LoginView`. The view owns its form key and text controller. `FormState.validate()` blocks invalid submission and shows the error under the field.
2. [AuthCubit](../lib/features/auth/presentation/cubit/auth_cubit.dart) enters `AuthRequesting`. [RequestCode](../lib/features/auth/domain/usecases/request_code.dart) trims and normalizes the email, validates it, and calls the repository contract. Invalid input returns `InvalidInputFailure` before any HTTP request.
3. [AuthRepositoryImpl](../lib/features/auth/data/repositories/auth_repository_impl.dart) builds `RequestCodeRequestDto`. The remote data source selects the implementation from `AppConfig.demoMode`.
4. In HTTP mode, [AuthRemoteDataSource](../lib/features/auth/data/datasources/auth_remote_data_source.dart) sends the request through `DioClient.request<AuthChallengeDto>`. It uses the named path from [AuthEndpoints](../lib/features/auth/data/network/auth_endpoints.dart) and passes the DTO serializer and response decoder to the client. The DTO associates the response's challenge ID with the email from the original request.
5. The repository maps the DTO to `AuthChallenge` and returns `Right(challenge)`. The Cubit emits `AuthCodeSent`, and the router redirects to `/verify`. On failure, the Cubit keeps the user on the appropriate form and preserves input context.

**HTTP contract**

```http
POST /auth/challenge
Content-Type: application/json

{"email":"person@example.com"}
```

```json
{"challengeId":"challenge-1"}
```

The backend response must supply a non-empty string ID. The real response decoder has no field for the OTP. Only the offline demo supplies a visible `demoCode`.

## Case 2 · Verify, persist, and open tasks

1. [OtpPage](../lib/features/auth/presentation/pages/otp_page.dart) forwards the completed code to the Cubit. [VerifyCode](../lib/features/auth/domain/usecases/verify_code.dart) validates six digits before delegating to the repository.
2. The repository turns the current challenge plus the entered code into `VerifyCodeRequestDto`. The remote data source passes `AuthSessionDto.fromJson` to the shared client to validate and decode a successful response.
3. The repository writes the token through [AuthLocalDataSource](../lib/features/auth/data/datasources/auth_local_data_source.dart). It returns `Right(unit)` only after storage succeeds. The token stays inside the data layer.
4. The Cubit emits `AuthSignedIn` and the router redirects to `/tasks`. On the next app start, `RestoreSession` checks local secure storage before routing. The sample restores a locally persisted session. Backend expiry or refresh rules belong to the service integration.
5. `SignOut` clears the token through the repository. The router returns to sign-in after the storage operation succeeds.

**HTTP contract**

```http
POST /auth/verify
Content-Type: application/json

{"challengeId":"challenge-1","email":"person@example.com","code":"123456"}
```

```json
{"accessToken":"example-token-from-backend"}
```

Both Auth endpoints pass `requiresAuth: false` so the auth interceptor skips bearer attachment. The shared client still applies the JSON contract, device headers, and timeouts. Debug logging and HTTP inspection require explicit opt-in for safe public requests.

## Case 3 · Follow failures across the layers

| Scenario | Origin | Result seen by Cubit | UI effect |
| --- | --- | --- | --- |
| Invalid email or six-digit format | Domain use case | `InvalidInputFailure` | Show validation feedback on the current form |
| Wrong or expired code, including HTTP 422 from verify | Demo or Auth remote data source | `InvalidCodeFailure` | Keep the verification screen available for retry or resend |
| HTTP 422 from request code or other unhandled error response | Core error interceptor | `ServerFailure` | Show service error and allow the user to retry |
| Connection or timeout | Core error interceptor | `NetworkFailure` | Keep the current form and show connection feedback |
| Successful HTTP status with missing or invalid fields | Response DTO decoder | `ServerFailure` | Treat the response as unusable and keep the form available |
| Secure storage failure | Auth local data source | `CacheFailure` | Keep the current workflow available and show storage feedback |

Interceptors and data boundaries normalize exceptions. Each repository operation has an explicit `on DataException` catch. It calls [ExceptionToFailureMapper](../lib/core/error/exception_to_failure_mapper.dart) and returns `Left(Failure)`. Use cases and the Cubit work with typed results. Use actionable app copy for errors, and keep raw exception details or server response strings inside diagnostic tooling.

In the demo, resending replaces the prior challenge, verifying consumes it, and changing email returns to the login form. The Cubit gates repeat submissions while a request is in flight and checks its lifecycle after awaiting async work.

## Add input rules at the right layer

- [RegularExpressions](../lib/core/validation/regular_expressions.dart) holds whole-value patterns. [AppValidators](../lib/core/validation/app_validators.dart) applies them and returns an error message or `null`. Both the form and the relevant use case reuse those rules.
- [AppInputFormatters](../lib/core/widgets/app_input_formatters.dart) controls how text is entered. The OTP widget accepts digits and limits the input to six characters. The use case still validates complete values supplied by any caller.
- The public Page passes state, validators and callbacks to the private View. The View owns the form key and disposes its controller. For OTP, the page binds verify, resend and change-email callbacks while the private view renders the controls.

See [Flutter form validation](https://docs.flutter.dev/cookbook/forms/validation) and [Flutter input formatter guidance](https://api.flutter.dev/flutter/services/FilteringTextInputFormatter-class.html).

## Apply the same pattern to another endpoint

For example, to add a `Profile` feature that reads `GET /profile`:

1. Create `profile.dart` and `profile_repository.dart` in domain. Define the fields the UI uses and a `GetProfile` use case returning `Either<Failure, Profile>`.
2. Put JSON field names, nullable field handling, and validation in `profile_dto.dart`. Map the DTO to `Profile` inside the repository, or via a DTO method called by the repository.
3. Add a named `ProfileEndpoints` path and `profile_remote_data_source.dart`. Inject the existing Dio client and give the datasource control over the endpoint and decoder. The shared auth interceptor supplies bearer authorization by default.
4. Add a local data source if the feature needs persistence. Let the repository coordinate reads, writes, and any cache policy. Keep transport details in the remote data source.
5. Bind `ProfileRepositoryImpl` with Injectable and construct `GetProfile` in the DI use-case module. Convert data exceptions to failures in the implementation.
6. Add `profile_cubit.dart` with sealed loading, ready and failure states, then render those states in `profile_page.dart`. Add a GoRouter route and a provider for the Cubit.
7. Test parsing and the HTTP contract through the repository with an injected Dio adapter. Add a widget test for any new user-visible state transition.

### What an endpoint call looks like

```dart
Future<ProfileDto> fetchProfile() => _client.request(
  method: HttpMethod.get,
  path: '/profile',
  decode: ProfileDto.fromJson,
);
```

`DioClient.request<T>` accepts a method, a path on the configured API, a decoder, an optional JSON body, and optional query parameters or cancellation. A list decoder checks the array and maps each item. For a successful response with an empty body, use a decoder that returns the appropriate success value for that datasource.

The interceptor chain reads bearer tokens from secure storage, clears the matching stored token after a protected HTTP 401, attaches device metadata, and normalizes HTTP, connection, and timeout errors. Alice and Pretty Dio Logger run in staging debug. Opt in only for safe public requests using `requiresAuth: false` and `inspect: true`. The client sends requests against the configured flavor URL and rejects host overrides.

## Run and verify

Copy `.env.example` to `.env.staging` and `.env.prod` before generating. The example enables offline demo mode. To exercise a backend, change the local flavor's `BASE_URL` and `DEMO_MODE`, regenerate, and use an endpoint implementing the contracts above.

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run --flavor staging -t lib/main_staging.dart
```

[HTTP tests](../test/features/auth/auth_http_flow_test.dart) exercise the shared client, datasource, response decoders, interceptors, repository, and secure storage wrapper using a stub Dio adapter. [Widget tests](../test/widget_test.dart) exercise the offline OTP flow, recovery after an invalid code, task completion, and task restoration. See [the README](../README.md) for device, signing, and platform build commands.
