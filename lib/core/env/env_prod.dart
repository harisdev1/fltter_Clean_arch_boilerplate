import 'package:envied/envied.dart';
part 'env_prod.g.dart';

@Envied(path: '.env.prod', obfuscate: true)
abstract class ProdEnv {
  @EnviedField(varName: 'BASE_URL')
  static final String baseUrl = _ProdEnv.baseUrl;
  @EnviedField(varName: 'API_KEY', defaultValue: '')
  static final String apiKey = _ProdEnv.apiKey;
  @EnviedField(varName: 'DEMO_MODE', obfuscate: false)
  static const bool demoMode = _ProdEnv.demoMode;
}
