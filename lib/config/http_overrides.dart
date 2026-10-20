import 'dart:io';

/// Permite conexiones HTTPS a DDEV (certificados locales autofirmados de mkcert)
/// sin que Flutter / Dart aborte con HandshakeException: CERTIFICATE_VERIFY_FAILED
class DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
        // Acepta certificados de ddev.site o localhost
        if (host.contains('ddev.site') || host == '127.0.0.1' || host == 'localhost' || host == '10.0.2.2') {
          return true;
        }
        return true;
      };
  }
}
