class ConstantesApi {
  // Por defecto: emulador (10.0.2.2 = localhost de tu PC visto desde el emulador).
  // Para otra dirección: flutter run --dart-define=API_URL=http://...:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const String loginUrl     = '$baseUrl/auth/login/';
  static const String logoutUrl    = '$baseUrl/auth/logout/';
  static const String tiendasUrl   = '$baseUrl/auth/tiendas/';
  static String toggleTiendaUrl(int id) => '$baseUrl/auth/tiendas/$id/toggle/';
}