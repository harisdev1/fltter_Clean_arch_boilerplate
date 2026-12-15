# Taskline repository guide

## Clean Architecture

- Organize product code by feature under `lib/features/<feature>/`. Use `auth` as the reference for remote authentication, secure session storage, and routing. Use `tasks` as the reference for local persistence and CRUD.
- Keep each feature split into `domain`, `data`, and `presentation`. Both data and presentation depend on domain. Domain stays pure Dart and has no Flutter, Dio, storage, or DI framework imports.
- Put entities, repository contracts, and one-operation use cases in `domain/entities`, `domain/repositories`, and `domain/usecases`. Keep entities immutable and use Equatable for value equality.
- Put local and remote data sources in `data/datasources`, transport and persistence DTOs in `data/models`, and repository implementations in `data/repositories`. Convert between DTOs and entities at the data boundary.
- Put Cubits or Blocs, screens, and feature widgets in `presentation/cubit` or `presentation/bloc`, `presentation/pages`, and `presentation/widgets`. Screens call a Cubit or Bloc. Use cases and repository contracts keep transport and storage details out of presentation.
- Put reusable infrastructure, app-wide widgets, strings, and theme tokens in `lib/core`. A feature's data and presentation internals belong to that feature.

## File and type names

Use `lower_snake_case` for Dart files and folders, `UpperCamelCase` for types, and `lowerCamelCase` for Dart members. Prefer one public responsibility per source file.

| Responsibility | File example | Type example |
| --- | --- | --- |
| Entity | `task.dart` | `Task` |
| DTO | `task_dto.dart` | `TaskDto` |
| Repository contract | `task_repository.dart` | `TaskRepository` |
| Repository implementation | `task_repository_impl.dart` | `TaskRepositoryImpl` |
| Data source | `auth_remote_data_source.dart` | `AuthRemoteDataSource` |
| Use case | `request_code.dart` | `RequestCode` |
| Cubit and state | `auth_cubit.dart`, `auth_state.dart` | `AuthCubit`, `AuthState` |
| Bloc, event, and state | `<flow>_bloc.dart`, `<flow>_event.dart`, `<flow>_state.dart` | `<Flow>Bloc`, `<Flow>Event`, `<Flow>State` |
| Page | `task_editor_page.dart` | `TaskEditorPage` |
| Feature widget | `task_row.dart` | `TaskRow` |
| Test | `<subject>_test.dart` | Group by behavior |

Keep a Cubit's sealed state subclasses together in its state file. Use a `part` file when subclasses and the Cubit share library-private details. Follow the existing feature's naming for widgets and routes.

## State, errors, and wiring

- Start with Cubit. Use Bloc for flows that need event transformers or complex event coordination, and leave a short comment explaining the choice.
- Use sealed Dart 3 states with Equatable properties and exhaustive UI switches. Put side effects such as navigation and snack bars in listeners. Keep business logic out of widgets. Use local widget state for inputs and other transient UI concerns.
- Handle concurrent actions deliberately and check `isClosed` before emitting after an async gap. Keep persisted state and displayed state consistent when an operation fails.
- Normalize Dio and storage errors into the exceptions in `lib/core/error/exceptions.dart` at the infrastructure or data-source boundary. Convert exceptions to the sealed, user-facing failures in `lib/core/error/failures.dart` only in repository implementations. Return fpdart `Either<Failure, T>` through repository contracts and use cases.
- Wire feature implementations and presentation factories with GetIt and Injectable. Register plain Dart use cases in `lib/core/di/use_case_module.dart`. Build Cubits and Blocs as factories and give their providers ownership of their lifecycle.
- Add routes and name/path constants in `lib/core/router/`. Validate typed route extras and preserve the auth redirects and shared navigator key.
- Use the shared Dio client and storage wrappers. Store tokens with secure storage and ordinary preferences with shared preferences. Keep Alice and HTTP logging scoped to staging debug, and exclude credentials from logs.
- Use shared UI widgets, theme tokens, and the established ScreenUtil sizing patterns. Put user-facing strings in `AppStrings` and keep feature-specific widget composition in the feature.

## Local checks and flavors

Use the Flutter and Dart versions in `README.md`. Set up both local env files from `.env.example`. Commit only the example template and keep real environment values, generated Envied files, and signing credentials out of Git. Regenerate Injectable and Envied outputs from source after changes to DI or environment declarations.

```sh
flutter pub get
dart run build_runner build
dart format lib test
flutter analyze
flutter test
```

Use the matching entry point for each flavor.

```sh
flutter run --flavor staging -t lib/main_staging.dart
flutter run --flavor prod -t lib/main_prod.dart
```

If running on a specific Android device, pass `-d <device-id>`. See `README.md` for Android and iOS build, launcher icon, and signing commands. Verify a changed feature through its normal entry point and update existing tests when its behavior changes.
