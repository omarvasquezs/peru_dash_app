import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:peru_dash_app/config/app_config.dart';

/// Credenciales devueltas por Google. El backend las verifica; la app nunca envía
/// email / nombre / id como fuente de identidad.
class GoogleCredentials {
  final String? idToken;
  final String? accessToken;
  const GoogleCredentials({this.idToken, this.accessToken});
}

class GoogleAuthResult {
  final GoogleCredentials? credentials;
  final String? error;
  final bool cancelled;

  const GoogleAuthResult.ok(this.credentials)
      : error = null,
        cancelled = false;
  const GoogleAuthResult.failed(this.error)
      : credentials = null,
        cancelled = false;
  const GoogleAuthResult.cancelled()
      : credentials = null,
        error = null,
        cancelled = true;
}

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email', 'profile'],
    // En web se usa clientId; en Android/iOS serverClientId para obtener un id_token
    // cuya audiencia coincide con GOOGLE_CLIENT_IDS del backend.
    clientId: kIsWeb && AppConfig.isGoogleConfigured ? AppConfig.googleClientId : null,
    serverClientId: !kIsWeb && AppConfig.isGoogleConfigured ? AppConfig.googleClientId : null,
  );

  static Future<GoogleAuthResult> signIn() async {
    if (!AppConfig.isGoogleConfigured) {
      return const GoogleAuthResult.failed(
        'El inicio de sesión con Google no está configurado (falta GOOGLE_CLIENT_ID).',
      );
    }

    try {
      // Fuerza el selector de cuenta (evita quedar atado a una sesión anterior).
      await _googleSignIn.signOut();
      final account = await _googleSignIn.signIn();
      if (account == null) return const GoogleAuthResult.cancelled();

      final auth = await account.authentication;
      if (auth.idToken == null && auth.accessToken == null) {
        return const GoogleAuthResult.failed('Google no devolvió credenciales. Intenta nuevamente.');
      }
      return GoogleAuthResult.ok(
        GoogleCredentials(idToken: auth.idToken, accessToken: auth.accessToken),
      );
    } catch (e) {
      return GoogleAuthResult.failed('No se pudo iniciar sesión con Google. Intenta nuevamente.');
    }
  }

  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
  }
}

