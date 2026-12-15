# Taskline

Taskline is a Flutter reference app with email OTP sign-in and a local task list. Add, edit, complete, and delete tasks. Tasks stay on the device within the installed flavor or browser origin. The demo accepts any valid email address and displays the six-digit code on the verification screen.

## Get started

Use Flutter 3.47.1 with Dart 3.13.1 or a compatible stable version. Copy `.env.example` to both `.env.staging` and `.env.prod`, then run these commands from the project root.

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
```

Recent build_runner releases regenerate owned outputs automatically. The requested legacy command, `dart run build_runner build --delete-conflicting-outputs`, is accepted but reports that the flag was removed.

Both sample configs enable the offline demo. To connect a real service, set `DEMO_MODE=false` and the flavor's HTTPS `BASE_URL`. The app expects `POST /auth/challenge` with `{"email":"…"}` to return `{"challengeId":"…"}`, and `POST /auth/verify` with the challenge ID, email, and code to return `{"accessToken":"…"}`. It maps HTTP 422 to an invalid or expired code. Sign-out and expiration clear the stored token. Add backend revocation or refresh per your service contract. Treat `API_KEY` as client-visible configuration. Keep server credentials on the server. Envied obfuscates the supplied values and each entry point imports its flavor's config.

## Run and build

```sh
flutter run --flavor staging -t lib/main_staging.dart
flutter run --flavor prod -t lib/main_prod.dart

flutter build apk --flavor staging -t lib/main_staging.dart
flutter build apk --flavor prod -t lib/main_prod.dart
flutter build appbundle --flavor staging -t lib/main_staging.dart
flutter build appbundle --flavor prod -t lib/main_prod.dart
flutter build ipa --flavor staging -t lib/main_staging.dart
flutter build ipa --flavor prod -t lib/main_prod.dart
```

Both mobile flavors have distinct bundle identifiers, display names, and icons. Use Xcode on macOS for iOS and select your signing team and provisioning profiles. Android uses SDK 37 to compile. For a signed release, set storeFile, storePassword, keyAlias, and keyPassword in the ignored android/key.properties file. The storeFile path is relative to android/ unless absolute. Use the shared Xcode schemes or the six VS Code launch configurations for Debug, Profile, and Release. For a local browser run, use `flutter run -d chrome -t lib/main_staging.dart`.

To regenerate the launcher icons after changing the source PNGs, run `dart run flutter_launcher_icons`.

## Architecture

Read [Auth from sign-in screen to API](docs/auth-feature-guide.md) for the complete feature walkthrough, Angular equivalents, API contracts, and a guide to adding an endpoint. [AGENTS.md](AGENTS.md) documents the repo conventions.

- `lib/features/auth` contains login, OTP verification, and session management. `lib/features/tasks` owns the local task list. Each feature has its own data, domain, and presentation layers.
- Data sources normalize infrastructure errors into typed exceptions. Repositories convert those exceptions to `Either<Failure, T>`. Plain Dart entities and one-operation use cases sit in domain. Cubits expose sealed states that screens render with exhaustive switches.
- GetIt and Injectable wire dependencies. GoRouter owns protected routes, redirects, and route parameters. Dio interceptors handle authentication, exception normalization, and device headers. Debug logging and Alice are available in staging. To opt a safe public request into staging HTTP diagnostics, use `DioClient.request` with `requiresAuth: false` and `inspect: true`. Shared preferences store task data and secure storage holds the session token.
- `lib/core` contains the cross-feature configuration, theme, and shared widgets. Add a feature by creating its entity, repository contract, and use cases in domain, a repository and data sources in data, and Cubits, screens, and feature widgets in presentation. Register the use cases in the DI module, add any new route, and regenerate. Start with a Cubit. Use Bloc when a flow needs event transformers or richer event orchestration.
