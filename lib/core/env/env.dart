enum Flavor { staging, prod }

class AppConfig {
  const AppConfig(this.flavor, this.baseUrl, this.apiKey, this.demoMode);

  final Flavor flavor;
  final String baseUrl;
  final String apiKey;
  final bool demoMode;
}
