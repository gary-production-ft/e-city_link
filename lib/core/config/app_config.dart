/// Application-wide configuration values.
class AppConfig {
  AppConfig._();

  /// Citylink helpline number. Empty until a verified number is provided.
  static const String helplineNumber =
      String.fromEnvironment('HELPLINE_NUMBER');

  static bool get hasHelplineNumber => helplineNumber.trim().isNotEmpty;
}
