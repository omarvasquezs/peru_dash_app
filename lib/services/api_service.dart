import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:peru_dash_app/config/api_config.dart';
import 'package:peru_dash_app/services/session_service.dart';

class ApiService {
  static const Duration _timeoutDuration = Duration(seconds: 15);

  // Driver Registration
  static Future<Map<String, dynamic>> registerDriver({
    required String fullName,
    required String dni,
    required String dateOfBirth,
    required String phone,
    String? email,
    required String password,
    required String address,
    required String distrito,
    required String provincia,
    required String departamento,
    required String vehicleType,
    String? licensePlate,
    required bool hasHelmet,
    required bool hasThermalBag,
    required String workSchedule,
    String? workZones,
    bool agreedToTerms = true,
    bool agreedToPrivacy = true,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.registerDriver),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'full_name': fullName,
              'dni': dni,
              'date_of_birth': dateOfBirth,
              'phone_number': phone,
              'email': (email != null && email.trim().isNotEmpty) ? email.trim() : null,
              'password': password,
              'address': address,
              'distrito': distrito,
              'provincia': provincia,
              'departamento': departamento,
              'vehicle_type': vehicleType,
              'license_plate': licensePlate,
              'has_helmet': hasHelmet,
              'has_thermal_bag': hasThermalBag,
              'work_schedule': workSchedule,
              'work_zones': workZones ?? '',
              'user_type': 'driver',
              'agreed_to_terms': agreedToTerms,
              'agreed_to_privacy': agreedToPrivacy,
            }),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo conectar con el servidor. Revisa tu conexión.',
      };
    }
  }

  // Customer Registration
  static Future<Map<String, dynamic>> registerCustomer({
    required String fullName,
    String? email,
    required String password,
    required String phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.registerCustomer),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'full_name': fullName,
              'email': (email != null && email.trim().isNotEmpty) ? email.trim() : null,
              'password': password,
              'phone_number': phone,
              'user_type': 'customer',
            }),
          )
          .timeout(_timeoutDuration);

      return await _persistSession(_handleResponse(response));
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo conectar con el servidor. Revisa tu conexión.',
      };
    }
  }

  // Standard Login (validates with Laravel database)
  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
    required String userType,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.login),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'identifier': identifier,
              'password': password,
              'user_type': userType,
            }),
          )
          .timeout(_timeoutDuration);

      return await _persistSession(_handleResponse(response));
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo conectar con el servidor. Revisa tu conexión.',
      };
    }
  }

  // Social Login (Google). El backend verifica el token con Google; la app solo envía
  // credenciales, nunca email/nombre/id como fuente de identidad.
  static Future<Map<String, dynamic>> socialLogin({
    String provider = 'google',
    String? idToken,
    String? accessToken,
    String userType = 'customer',
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.socialLogin),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'provider': provider,
              if (idToken != null) 'id_token': idToken,
              if (accessToken != null) 'access_token': accessToken,
              'user_type': userType,
            }),
          )
          .timeout(_timeoutDuration);

      return await _persistSession(_handleResponse(response));
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo conectar con el servidor. Revisa tu conexión.',
      };
    }
  }

  /// Guarda el token si la respuesta de login/registro lo incluye.
  static Future<Map<String, dynamic>> _persistSession(Map<String, dynamic> result) async {
    if (result['success'] == true && result['data'] is Map) {
      final data = result['data'] as Map;
      final token = data['token']?.toString();
      if (token != null && token.isNotEmpty) {
        final user = data['user'] is Map ? data['user'] as Map : const {};
        await SessionService.save(
          token: token,
          expiresAt: data['expires_at']?.toString(),
          userType: user['user_type']?.toString(),
          userName: user['name']?.toString(),
        );
      }
    }
    return result;
  }

  static Future<void> logout() async {
    final token = await SessionService.getToken();
    if (token != null) {
      try {
        await http
            .post(Uri.parse(ApiConfig.logout), headers: ApiConfig.getAuthHeaders(token))
            .timeout(_timeoutDuration);
      } catch (_) {}
    }
    await SessionService.clear();
  }

  // Business Registration
  static Future<Map<String, dynamic>> registerBusiness({
    required String businessName,
    required String ruc,
    required String businessType,
    required String legalRepresentativeName,
    required String legalRepresentativeDni,
    required String addressStreet,
    required String addressDistrict,
    required String addressProvince,
    required String addressDepartment,
    required String phoneNumber,
    String? corporateEmail,
    required String password,
    required Map<String, dynamic> operatingHours,
    required bool agreedToTerms,
    required bool agreedToPrivacy,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.registerBusiness),
            headers: ApiConfig.headers,
            body: jsonEncode({
              'business_name': businessName,
              'ruc': ruc,
              'business_type': businessType,
              'legal_representative_name': legalRepresentativeName,
              'legal_representative_dni': legalRepresentativeDni,
              'address_street': addressStreet,
              'address_district': addressDistrict,
              'address_province': addressProvince,
              'address_department': addressDepartment,
              'phone_number': phoneNumber,
              'corporate_email': (corporateEmail != null && corporateEmail.trim().isNotEmpty) ? corporateEmail.trim() : null,
              'password': password,
              'operating_hours': operatingHours,
              'user_type': 'business',
              'agreed_to_terms': agreedToTerms,
              'agreed_to_privacy': agreedToPrivacy,
            }),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'No se pudo conectar con el servidor. Revisa tu conexión.',
      };
    }
  }

  // Products Search with Filters & Categories
  static Future<Map<String, dynamic>> searchProducts({
    String? search,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (category != null && category != 'Todos') {
        queryParams['category'] = category;
      }
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (sortBy != null) queryParams['sort_by'] = sortBy;

      final uri = Uri.parse(ApiConfig.products).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);
      final response = await http.get(uri, headers: ApiConfig.headers).timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al buscar productos: ${e.toString()}',
      };
    }
  }

  // Public Businesses with Logo & Products
  static Future<Map<String, dynamic>> getPublicBusinesses() async {
    try {
      final response = await http
          .get(Uri.parse(ApiConfig.businesses), headers: ApiConfig.headers)
          .timeout(_timeoutDuration);
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cargar comercios: ${e.toString()}',
      };
    }
  }

  // Vendor: Upload Business Logo
  static Future<Map<String, dynamic>> uploadBusinessLogo({
    required String token,
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.businessLogo));
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });
      request.files.add(http.MultipartFile.fromBytes('logo', bytes, filename: filename));
      final streamed = await request.send().timeout(_timeoutDuration);
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al subir el logo: ${e.toString()}',
      };
    }
  }

  // Vendor: Upload Product Image
  static Future<Map<String, dynamic>> uploadProductImage({
    required String token,
    required dynamic productId,
    required Uint8List bytes,
    required String filename,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.productImage(productId)));
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
      final streamed = await request.send().timeout(_timeoutDuration);
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al subir la foto del plato: ${e.toString()}',
      };
    }
  }

  // Vendor: Get Business Profile
  static Future<Map<String, dynamic>> getBusinessProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.businessProfile),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);
      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cargar perfil del comercio: ${e.toString()}',
      };
    }
  }

  // Vendor: Get Business Products
  static Future<Map<String, dynamic>> getBusinessProducts(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.businessProducts),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cargar productos del negocio: ${e.toString()}',
      };
    }
  }

  // Vendor: Publish Product (supports optional photo upload)
  static Future<Map<String, dynamic>> publishProduct({
    required String token,
    required String name,
    required double price,
    double? originalPrice,
    required String category,
    String? description,
    String? imageEmoji,
    Uint8List? imageBytes,
    String? imageFilename,
    int stock = 50,
  }) async {
    try {
      if (imageBytes != null && imageFilename != null) {
        final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.businessProducts));
        request.headers.addAll({
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        });
        request.fields['name'] = name;
        request.fields['price'] = price.toString();
        if (originalPrice != null) request.fields['original_price'] = originalPrice.toString();
        request.fields['category'] = category;
        request.fields['description'] = description ?? '';
        request.fields['image_emoji'] = imageEmoji ?? '🍽️';
        request.fields['stock'] = stock.toString();
        request.files.add(http.MultipartFile.fromBytes('image', imageBytes, filename: imageFilename));

        final streamed = await request.send().timeout(_timeoutDuration);
        final response = await http.Response.fromStream(streamed);
        return _handleResponse(response);
      }

      final response = await http
          .post(
            Uri.parse(ApiConfig.businessProducts),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode({
              'name': name,
              'price': price,
              'original_price': originalPrice,
              'category': category,
              'description': description ?? '',
              'image_emoji': imageEmoji ?? '🍽️',
              'stock': stock,
            }),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al publicar producto: ${e.toString()}',
      };
    }
  }

  // Payment Gateway: Checkout Order
  static Future<Map<String, dynamic>> checkout({
    String? token,
    required List<Map<String, dynamic>> items,
    required String deliveryAddress,
    required String paymentMethod,
    String? yapePhone,
    String? yapeCode,
    String? cardLast4,
    double? latitude,
    double? longitude,
    dynamic businessId,
  }) async {
    try {
      final headers = token != null && token.isNotEmpty
          ? ApiConfig.getAuthHeaders(token)
          : ApiConfig.headers;

      final response = await http
          .post(
            Uri.parse(ApiConfig.checkout),
            headers: headers,
            body: jsonEncode({
              'items': items,
              'delivery_address': deliveryAddress,
              'payment_method': paymentMethod,
              'yape_phone': yapePhone,
              'yape_code': yapeCode,
              'card_last4': cardLast4,
              'delivery_latitude': latitude ?? -12.0984,
              'delivery_longitude': longitude ?? -77.0125,
              'business_id': businessId,
            }),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error procesando el pago en pasarela: ${e.toString()}',
      };
    }
  }

  // Get Customer Orders (History & Active)
  static Future<Map<String, dynamic>> getMyOrders(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.customerOrders),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener pedidos: ${e.toString()}',
      };
    }
  }

  // Get Driver Available/Active Orders & Stats
  static Future<Map<String, dynamic>> getDriverOrders(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.driverOrders),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener pedidos del repartidor: ${e.toString()}',
      };
    }
  }

  // Driver Accepts Order
  static Future<Map<String, dynamic>> acceptOrder(String token, dynamic orderId) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.acceptOrder(orderId)),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al aceptar el pedido: ${e.toString()}',
      };
    }
  }

  // Customer Profile & Saved Addresses
  static Future<Map<String, dynamic>> getCustomerProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.customerProfile),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener perfil del cliente: ${e.toString()}',
      };
    }
  }

  static Future<Map<String, dynamic>> updateCustomerProfile(
    String token,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse(ApiConfig.customerProfile),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode(payload),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar perfil del cliente: ${e.toString()}',
      };
    }
  }

  // Real-time GPS Tracking
  static Future<Map<String, dynamic>> getOrderTracking(dynamic orderId) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.orderTracking(orderId)),
            headers: ApiConfig.headers,
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error obteniendo coordenadas GPS de tracking: ${e.toString()}',
      };
    }
  }

  // Driver GPS Location Update
  static Future<Map<String, dynamic>> updateDriverLocation({
    required String token,
    required dynamic orderId,
    required double latitude,
    required double longitude,
    double? bearing,
    int? statusStep,
    int? etaMinutes,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.updateDriverLocation(orderId)),
            headers: ApiConfig.getAuthHeaders(token),
            body: jsonEncode({
              'latitude': latitude,
              'longitude': longitude,
              'bearing': bearing ?? 0.0,
              'status_step': statusStep,
              'eta_minutes': etaMinutes,
            }),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error enviando coordenadas de GPS: ${e.toString()}',
      };
    }
  }

  // Get Profile (unified)
  static Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      final response = await http
          .get(
            Uri.parse(ApiConfig.profile),
            headers: ApiConfig.getAuthHeaders(token),
          )
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener perfil: ${e.toString()}',
      };
    }
  }

  // Admin Contacts & Metrics Feed
  static Future<Map<String, dynamic>> getAdminContacts({
    String? search,
    String? userType,
  }) async {
    try {
      Uri uri = Uri.parse(ApiConfig.adminContacts);
      final queryParams = <String, String>{};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (userType != null && userType.isNotEmpty && userType != 'all') {
        queryParams['user_type'] = userType;
      }
      if (queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final token = await SessionService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Inicia sesión como administrador para ver este panel.'};
      }

      final response = await http
          .get(uri, headers: ApiConfig.getAuthHeaders(token))
          .timeout(_timeoutDuration);

      return _handleResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al conectar con la base de datos de administración: ${e.toString()}',
      };
    }
  }

  // Handle HTTP Response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'data': data is Map<String, dynamic> && data.containsKey('data') ? data['data'] : data,
          'message': data is Map<String, dynamic> ? (data['message'] ?? 'Operación exitosa') : 'Operación exitosa',
        };
      } else {
        return {
          'success': false,
          'message': data is Map<String, dynamic> ? (data['message'] ?? 'Error del servidor') : 'Error del servidor',
          'errors': data is Map<String, dynamic> ? (data['errors'] ?? {}) : {},
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error procesando respuesta del servidor (${response.statusCode})',
      };
    }
  }
}
