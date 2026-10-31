import 'package:shared_preferences/shared_preferences.dart';

/// Persistencia de la sesión (token Sanctum) para no pedir login en cada apertura.
class SessionService {
  static final SessionService instance = SessionService();

  static const _tokenKey = 'auth_token';
  static const _expiresKey = 'auth_expires_at';
  static const _userTypeKey = 'auth_user_type';
  static const _userNameKey = 'auth_user_name';

  static String? _cachedToken;

  static Future<void> save({
    required String token,
    String? expiresAt,
    String? userType,
    String? userName,
  }) async {
    _cachedToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (expiresAt != null) await prefs.setString(_expiresKey, expiresAt);
    if (userType != null) await prefs.setString(_userTypeKey, userType);
    if (userName != null) await prefs.setString(_userNameKey, userName);
  }

  /// Devuelve el token vigente o `null` si no hay sesión / ya expiró.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = _cachedToken ?? prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) return null;

    final expires = DateTime.tryParse(prefs.getString(_expiresKey) ?? '');
    if (expires != null && expires.isBefore(DateTime.now())) {
      await clear();
      return null;
    }
    _cachedToken = token;
    return token;
  }

  static Future<String?> getUserType() async =>
      (await SharedPreferences.getInstance()).getString(_userTypeKey);

  static Future<String?> getUserName() async =>
      (await SharedPreferences.getInstance()).getString(_userNameKey);

  static Future<void> clear() async {
    _cachedToken = null;
    final prefs = await SharedPreferences.getInstance();
    for (final k in [_tokenKey, _expiresKey, _userTypeKey, _userNameKey]) {
      await prefs.remove(k);
    }
  }

  Future<void> clearSession() async => clear();
}

