class AppConstants {
  AppConstants._();

  static const String appName = 'BunnyToon';
  static const String appVersion = '1.0.0';

  /// Ganti dengan URL publik backend Neon lu setelah di-deploy (jangan pakai localhost di APK publik).
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://10.0.2.2:8787',
  );

  static const Duration networkTimeout = Duration(seconds: 25);
  static const String defaultSourceId = 'fizzo';

  static const List<String> bundledPlugins = <String>[
    'fizzo',
    'wattpad',
    'noveltoon',
  ];

  static const Map<String, String> pluginAssetPaths = <String, String>{
    'fizzo': 'assets/plugins/fizzo.js',
    'wattpad': 'assets/plugins/wattpad.js',
    'noveltoon': 'assets/plugins/noveltoon.js',
  };
}
