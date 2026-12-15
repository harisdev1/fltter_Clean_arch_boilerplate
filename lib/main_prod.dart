import 'bootstrap.dart';
import 'core/env/env.dart';
import 'core/env/env_prod.dart';

Future<void> main() => bootstrap(
  AppConfig(Flavor.prod, ProdEnv.baseUrl, ProdEnv.apiKey, ProdEnv.demoMode),
);
