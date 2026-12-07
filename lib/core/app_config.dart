/// Points at the bdhealthplus_new Laravel API ("Swasti Health").
/// Override at build/run time with
/// `--dart-define=API_BASE_URL=http://localhost:8000/api/v1` to point at a
/// local dev server instead of production.
class AppConfig {
  static const _override = String.fromEnvironment('API_BASE_URL');
  static const _productionBaseUrl = 'https://swastihealth.org/api/v1';

  static String get apiBaseUrl => _override.isNotEmpty ? _override : _productionBaseUrl;
}
