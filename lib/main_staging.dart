import 'bootstrap.dart';
import 'core/env/env.dart';
import 'core/env/env_staging.dart';

Future<void> main() => bootstrap(
  AppConfig(
    Flavor.staging,
    StagingEnv.baseUrl,
    StagingEnv.apiKey,
    StagingEnv.demoMode,
  ),
);
