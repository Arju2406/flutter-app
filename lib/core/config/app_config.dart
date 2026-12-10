/// Runtime configuration.
///
/// The default points at the live Cloudflare tunnel created for this build.
/// You can override it at build time:
///   flutter run --dart-define=API_BASE_URL=https://post-schedules-forbes-manufacture.trycloudflare.com
/// Users can also change the server URL on the login screen; it is persisted.
class AppConfig {
  static const String defaultApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://post-schedules-forbes-manufacture.trycloudflare.com',
  );

  static const String demoEmail = 'priya.raman@northstar.example';
  static const String demoPassword = 'demo1234';

  /// Public discovery file that always points at the current quick tunnel.
  /// The Contents API is used first (not cached like raw.githubusercontent),
  /// with the raw file as a fallback.
  static const String tunnelDiscoveryApi =
      'https://api.github.com/repos/Arju2406/flutter-app/contents/tunnel.json';
  static const String tunnelDiscoveryUrl =
      'https://raw.githubusercontent.com/Arju2406/flutter-app/main/tunnel.json';

  static const String apiDocsPath = '/docs';
}




