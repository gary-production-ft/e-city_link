import '../domain/models/geo_point.dart';

/// Build flavor for environment-specific API URLs and logging.
enum AppFlavor { dev, staging, prod }

/// Multi-city configuration hook so Nashik Transit can expand to other
/// regional networks (e.g. Pune, Nagpur) without rewriting core features.
class CityConfig {
  const CityConfig({
    required this.cityId,
    required this.cityName,
    required this.operatorBrand,
    required this.mapCenter,
    required this.currencySymbol,
  });

  final String cityId;
  final String cityName;
  final String operatorBrand;
  final GeoPoint mapCenter;
  final String currencySymbol;

  static const CityConfig nashik = CityConfig(
    cityId: 'nashik',
    cityName: 'Nashik',
    operatorBrand: 'Nashik Citylink',
    mapCenter: GeoPoint(19.9975, 73.7898),
    currencySymbol: '₹',
  );
}

/// Environment configuration read from `--dart-define=FLAVOR=dev|staging|prod`.
abstract final class AppEnv {
  static const String _rawFlavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );

  static AppFlavor get flavor {
    switch (_rawFlavor) {
      case 'prod':
        return AppFlavor.prod;
      case 'staging':
        return AppFlavor.staging;
      default:
        return AppFlavor.dev;
    }
  }

  static String get apiBaseUrl {
    switch (flavor) {
      case AppFlavor.prod:
        return 'https://api.nashiktransit.in/v1';
      case AppFlavor.staging:
        return 'https://staging-api.nashiktransit.in/v1';
      case AppFlavor.dev:
        return 'https://dev-api.nashiktransit.in/v1';
    }
  }

  static String get flavorLabel => flavor.name.toUpperCase();
  static const String appVersion = '1.0.0+1';
  static const CityConfig activeCity = CityConfig.nashik;
}
