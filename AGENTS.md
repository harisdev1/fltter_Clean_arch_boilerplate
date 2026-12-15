# Taskline contributor guide

Start with [Auth from sign-in screen to API](docs/auth-feature-guide.md) when adding a feature or onboarding from Angular. It includes the Angular equivalents, endpoint payloads, step-by-step traces, and a worked example of adding a new endpoint. Use `lib/features/tasks` as the example for local persistence and CRUD.

## Architecture and dependencies

- Organize product code under `lib/features/<feature>/{domain,data,presentation}`. Data and presentation depend on domain. Domain stays pure Dart and uses immutable Equatable entities, repository contracts, and one operation per use case.
- A page calls a Cubit or Bloc. The Cubit calls use cases through the domain boundary. Repositories orchestrate data sources and convert data exceptions to typed failures. The shared Dio client owns HTTP execution and interceptors. Remote datasources choose the HTTP method, endpoint, request serialization, and response decoder.
- Keep DTOs in data. Parse and validate payloads at the boundary, then put only business values in domain entities. The repository controls when conversion happens. Keep raw JSON, Dio types, and secure storage tokens outside domain and presentation.
- Keep shared clients, interceptors, storage wrappers, themes, widgets, routing, and DI in `lib/core`. Keep feature-specific paths, DTOs, datasources, and widgets in their feature.
- Use the remote data source as the feature's HTTP boundary. Auth also uses it to select the API or the offline demo.

## Naming

Use `lower_snake_case` for files and folders, `UpperCamelCase` for types, and `lowerCamelCase` for members. Keep one public responsibility per source file.

| Role | Location relative to the feature | Example |
| --- | --- | --- |
| Entity | `domain/entities/` | `auth_challenge.dart` → `AuthChallenge` |
| Repository contract | `domain/repositories/` | `auth_repository.dart` → `AuthRepository` |
| Use case | `domain/usecases/` | `verify_code.dart` → `VerifyCode` |
| Request DTO | `data/models/` | `verify_code_request_dto.dart` → `VerifyCodeRequestDto` |
| Response DTO | `data/models/` | `auth_session_dto.dart` → `AuthSessionDto` |
| Local or remote data source | `data/datasources/` | `auth_local_data_source.dart` → `AuthLocalDataSource` |
| Repository implementation | `data/repositories/` | `auth_repository_impl.dart` → `AuthRepositoryImpl` |
| Endpoint paths | `data/network/` | `auth_endpoints.dart` → `AuthEndpoints` |
| Cubit and sealed state | `presentation/cubit/` | `auth_cubit.dart`, `auth_state.dart` |
| Bloc, event, and state | `presentation/bloc/` | `<flow>_bloc.dart`, `<flow>_event.dart`, `<flow>_state.dart` |
| Page and feature widget | `presentation/pages/`, `presentation/widgets/` | `otp_page.dart`, `auth_layout.dart` |

Mirror the feature under `test/features/` for focused tests and name tests `<subject>_test.dart`. Use `part` for a Cubit or Bloc's state and event files when they share library-private details.

## Follow the closest case

### Add an HTTP operation

1. Check the method, path, auth requirements, request body, success payload, and error statuses. Put named paths in the feature's endpoint class.
2. Define the domain operation and result first. Add request and response DTOs and validate types and required fields explicitly. Use `AuthRemoteDataSource` as the endpoint example.
3. Reuse the shared `DioClient` and its interceptors. A datasource can pass `mapStatusError` to classify a status that is meaningful only for one endpoint. Auth verification owns its interpretation of HTTP 422.
4. In the repository, use an explicit `try` around the operation. Return `Right` after success. Catch `DataException` and return `Left(ExceptionToFailureMapper.map(error))`. Map DTOs to entities at this boundary.
5. Test request shape, decoding, and relevant error statuses with a stub HTTP adapter. Verify the normal screen flow when behavior changes.

### Add a screen or change a flow

- Start with Cubit. Choose Bloc when you need event transformers or multi-event orchestration, and leave a brief code comment explaining the choice.
- Use sealed Dart states with Equatable props and exhaustive state rendering. Put business rules in use cases and handle screen side effects through listeners or established router redirects.
- Guard duplicate submissions while async work is in flight. Check `isClosed` before async emissions. Keep valid data and user input available after failed writes or requests.
- The public Page reads its scoped Cubit or Bloc and passes values, validators, and callbacks to a private View. The View owns form keys, controllers, focus, and layout. Follow `LoginPage` and `_LoginView`.
- Put complete-input patterns in `RegularExpressions` and field callbacks in `AppValidators`. Pass validators and `AppInputFormatters` into shared input widgets from the screen. Keep validation in use cases as well so callers outside the widget tree follow the same rules.
- Provide Cubits and Blocs through their widget scope. Keep async loading, success, empty states, and recoverable failures reachable. Use shared widgets, theme tokens, ScreenUtil patterns, and `AppStrings`.
- Define route paths and names in `lib/core/router/routes.dart`, register them in `app_router.dart`, and preserve typed extras, auth redirects, and the root navigator key.

### Add or change persistence

- Use `LocalStorage` for non-sensitive preferences and `SecureStorage` for credentials. Wrap storage calls in a local data source and translate storage exceptions at the repository boundary.
- Keep reads compatible with stored formats already in use. When changing a write path, verify its failure behavior and the state shown after a restart. Use `tasks` as the example.
- Keep tokens, OTPs, and private request payloads out of logs and HTTP inspection. Use the existing staging debug gates.

## DI, generation, and verification

Register implementation bindings and presentation factories with Injectable. Keep plain Dart use-case constructors in `lib/core/di/use_case_module.dart`. Regenerate after changing DI or Envied declarations. Keep real `.env.*` files, generated Envied outputs, and signing credentials out of Git. Use `.env.example` to create both local flavor configs.

```sh
flutter pub get
dart run build_runner build
dart format lib test
flutter analyze
flutter test
```

Use `flutter run --flavor staging -t lib/main_staging.dart` for staging or `flutter run --flavor prod -t lib/main_prod.dart` for production. Pass `-d <device-id>` when targeting a specific device. See [README](README.md) for the SDK version, platform build commands, signing setup, and launcher icons.
