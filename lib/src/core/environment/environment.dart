class AppEnvironment {
  const AppEnvironment({
    required this.baseUrl,
    required this.apiBaseUrl,
    required this.socketUrl,
  });

  factory AppEnvironment.fromDartEnvironment() {
    return const AppEnvironment(
      baseUrl: String.fromEnvironment('env_base_url'),
      apiBaseUrl: String.fromEnvironment('env_api_base_url'),
      socketUrl: String.fromEnvironment('env_socket_url'),
    );
  }

  final String baseUrl;
  final String apiBaseUrl;
  final String socketUrl;
}
