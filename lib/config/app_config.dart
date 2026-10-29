/// Configuración de entorno. Se inyecta al compilar:
///
///   flutter build web \
///     --dart-define=API_URL=https://api.andafast.pe/api \
///     --dart-define=GOOGLE_CLIENT_ID=xxxx.apps.googleusercontent.com
class AppConfig {
  /// Client ID de OAuth tipo "Web" (también se usa como serverClientId en Android/iOS,
  /// de modo que el id_token tenga como audiencia el mismo ID que acepta el backend).
  static const String googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  static bool get isGoogleConfigured => googleClientId.isNotEmpty;
}

