class AppEnvironment {
  const AppEnvironment({
    required this.baseUrl,
    required this.apiBaseUrl,
  });

  factory AppEnvironment.fromDartEnvironment() {
    return const AppEnvironment(
      baseUrl: String.fromEnvironment('env_base_url'),
      apiBaseUrl: String.fromEnvironment('env_api_base_url'),
    );
  }

  final String baseUrl;
  final String apiBaseUrl;
}
