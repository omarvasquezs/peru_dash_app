import 'package:flutter/material.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/services/session_service.dart';

class CustomerAddressService {
  static final CustomerAddressService _instance = CustomerAddressService._internal();
  factory CustomerAddressService() => _instance;
  CustomerAddressService._internal();

  static final List<Map<String, dynamic>> _addresses = [];

  static final ValueNotifier<Map<String, dynamic>?> activeAddressNotifier =
      ValueNotifier<Map<String, dynamic>?>(null);

  static List<Map<String, dynamic>> get addresses => _addresses;

  static Map<String, dynamic>? get activeAddress => activeAddressNotifier.value;

  static String get activeAddressString {
    final a = activeAddress;
    if (a == null) return 'Agregar dirección de entrega';
    return '${a['street']}, ${a['district']}';
  }

  static String get activeAddressSummary {
    final a = activeAddress;
    if (a == null) return 'Sin dirección';
    return '${a['alias']} (${a['district']})';
  }

  static IconData _iconForAlias(String alias) {
    final lower = alias.toLowerCase();
    if (lower.contains('trabajo') || lower.contains('oficina')) {
      return Icons.business_rounded;
    }
    if (lower.contains('playa')) {
      return Icons.beach_access_rounded;
    }
    return Icons.home_rounded;
  }

  static Future<void> loadFromBackend() async {
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return;

    final res = await ApiService.getCustomerProfile(token);
    if (res['success'] != true || res['data'] is! Map) return;

    final user = res['data'] as Map;
    final customer = user['customer'] is Map ? user['customer'] as Map : null;
    if (customer == null) return;

    final prefs = customer['delivery_preferences'] is Map ? customer['delivery_preferences'] as Map : null;
    final saved = prefs?['saved_addresses'];

    _addresses.clear();
    if (saved is List && saved.isNotEmpty) {
      for (final item in saved) {
        if (item is Map) {
          final alias = (item['alias'] ?? 'Dirección').toString();
          _addresses.add({
            'id': (item['id'] ?? 'addr_${_addresses.length + 1}').toString(),
            'alias': alias,
            'icon': _iconForAlias(alias),
            'street': (item['street'] ?? '').toString(),
            'district': (item['district'] ?? 'Lima').toString(),
            'reference': (item['reference'] ?? '').toString(),
            'isDefault': item['isDefault'] == true,
          });
        }
      }
    } else if (customer['address_street'] != null && customer['address_street'].toString().isNotEmpty) {
      _addresses.add({
        'id': 'addr_1',
        'alias': 'Principal',
        'icon': Icons.home_rounded,
        'street': customer['address_street'].toString(),
        'district': (customer['address_district'] ?? 'Lima').toString(),
        'reference': '',
        'isDefault': true,
      });
    }

    if (_addresses.isNotEmpty) {
      activeAddressNotifier.value = Map<String, dynamic>.from(
        _addresses.firstWhere((a) => a['isDefault'] == true, orElse: () => _addresses.first),
      );
    } else {
      activeAddressNotifier.value = null;
    }
  }

  static Future<void> _syncToBackend() async {
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return;

    final serializable = _addresses.map((a) => {
          'id': a['id'],
          'alias': a['alias'],
          'street': a['street'],
          'district': a['district'],
          'reference': a['reference'],
          'isDefault': a['isDefault'] == true,
        }).toList();

    final current = activeAddress;
    await ApiService.updateCustomerProfile(token, {
      if (current != null) 'address_street': current['street'],
      if (current != null) 'address_district': current['district'],
      'delivery_preferences': {
        'language': 'es',
        'currency': 'PEN',
        'saved_addresses': serializable,
      },
    });
  }

  static void setActiveAddress(String id) {
    for (var a in _addresses) {
      if (a['id'] == id) {
        a['isDefault'] = true;
        activeAddressNotifier.value = Map<String, dynamic>.from(a);
      } else {
        a['isDefault'] = false;
      }
    }
    _syncToBackend();
  }

  static void updateAddress({
    required String id,
    required String alias,
    required String street,
    required String district,
    required String reference,
    required bool isDefault,
  }) {
    for (var a in _addresses) {
      if (a['id'] == id) {
        a['alias'] = alias;
        a['icon'] = _iconForAlias(alias);
        a['street'] = street;
        a['district'] = district;
        a['reference'] = reference;
        if (isDefault) {
          setActiveAddress(id);
        }
        break;
      }
    }
    if (activeAddress?['id'] == id) {
      activeAddressNotifier.value = Map<String, dynamic>.from(
        _addresses.firstWhere((a) => a['id'] == id),
      );
    }
    _syncToBackend();
  }

  static void addAddress({
    required String alias,
    required String street,
    required String district,
    required String reference,
    required bool isDefault,
  }) {
    final newId = 'addr_${DateTime.now().millisecondsSinceEpoch}';
    final newMap = {
      'id': newId,
      'alias': alias,
      'icon': _iconForAlias(alias),
      'street': street,
      'district': district,
      'reference': reference,
      'isDefault': isDefault || _addresses.isEmpty,
    };

    if (isDefault || _addresses.isEmpty) {
      for (var a in _addresses) {
        a['isDefault'] = false;
      }
      activeAddressNotifier.value = Map<String, dynamic>.from(newMap);
    }

    _addresses.add(newMap);
    _syncToBackend();
  }

  static void deleteAddress(String id) {
    final wasActive = activeAddress?['id'] == id;
    _addresses.removeWhere((a) => a['id'] == id);

    if (wasActive && _addresses.isNotEmpty) {
      _addresses.first['isDefault'] = true;
      activeAddressNotifier.value = Map<String, dynamic>.from(_addresses.first);
    } else if (_addresses.isEmpty) {
      activeAddressNotifier.value = null;
    }
    _syncToBackend();
  }
}
