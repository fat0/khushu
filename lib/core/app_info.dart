class AppInfo {
  AppInfo._();

  static const String version =
      String.fromEnvironment('APP_VERSION', defaultValue: '0.0.0-dev');

  static const String buildNumber =
      String.fromEnvironment('APP_BUILD_NUMBER', defaultValue: '0');

  static String get displayVersion => 'Khushu v$version+$buildNumber';
}
