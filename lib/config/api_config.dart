class ApiConfig {
  // Posibilidad de inyectar la URL base al compilar con --dart-define=API_URL=https://...
  static const String _envBaseUrl = String.fromEnvironment('API_URL');

  // Configuración de URL del Servidor VPS de Producción (HTTPS)
  static const String _defaultDdevHttps = 'https://api.andafast.torreplast.com.pe/api';

  // Permite sobreescribir la URL dinámicamente en tiempo de ejecución (para pruebas o config local)
  static String? _customBaseUrl;

  static void setBaseUrl(String url) {
    _customBaseUrl = url;
  }

  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    return _defaultDdevHttps;
  }

  // API Endpoints
  static String get registerDriver => '$baseUrl/register/driver';
  static String get registerCustomer => '$baseUrl/register/customer';
  static String get registerBusiness => '$baseUrl/register/business';
  static String get login => '$baseUrl/login';
  static String get socialLogin => '$baseUrl/auth/social';
  static String get logout => '$baseUrl/logout';
  static String get profile => '$baseUrl/profile';
  static String get driverProfile => '$baseUrl/driver/profile';
  static String get customerProfile => '$baseUrl/customer/profile';
  static String get businessProfile => '$baseUrl/business/profile';
  static String get driverDocuments => '$baseUrl/driver/documents';
  static String get businessDocuments => '$baseUrl/business/documents';
  static String get products => '$baseUrl/products';
  static String get businesses => '$baseUrl/businesses';
  static String get businessProducts => '$baseUrl/business/products';
  static String get businessLogo => '$baseUrl/business/logo';
  static String productImage(dynamic id) => '$baseUrl/business/products/$id/image';
  static String get checkout => '$baseUrl/orders/checkout';
  static String get customerOrders => '$baseUrl/orders/my-orders';
  static String get driverOrders => '$baseUrl/orders/driver';
  static String acceptOrder(dynamic id) => '$baseUrl/orders/$id/accept';
  static String orderTracking(dynamic id) => '$baseUrl/orders/$id/tracking';
  static String updateDriverLocation(dynamic id) => '$baseUrl/orders/$id/location';
  static String get adminContacts => '$baseUrl/admin/contacts';
  static String get test => '$baseUrl/test';

  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> getAuthHeaders(String token) => {
    ...headers,
    'Authorization': 'Bearer $token',
  };
}
