import 'package:flutter/material.dart';

class CustomerAddressService {
  static final CustomerAddressService _instance = CustomerAddressService._internal();
  factory CustomerAddressService() => _instance;
  CustomerAddressService._internal();

  static final List<Map<String, dynamic>> _addresses = [
    {
      'id': 'addr_1',
      'alias': 'Casa',
      'icon': Icons.home_rounded,
      'street': 'Av. Javier Prado Este 2450, Dpto 1201',
      'district': 'San Borja',
      'reference': 'Frente a la Rambla, torre B timbre 1201',
      'isDefault': false,
    },
    {
      'id': 'addr_2',
      'alias': 'Trabajo / Oficina',
      'icon': Icons.business_rounded,
      'street': 'Av. Víctor Andrés Belaúnde 147, Torre Real 2, Piso 8',
      'district': 'San Isidro',
      'reference': 'Dejar en recepción con seguridad',
      'isDefault': true, // Keep Trabajo / Oficina active as seen in user's action
    },
    {
      'id': 'addr_3',
      'alias': 'Casa de Playa',
      'icon': Icons.beach_access_rounded,
      'street': 'Km 43 Panamericana Sur, Condominio El Silencio, Casa 14',
      'district': 'Punta Hermosa',
      'reference': 'Tranca principal, condominio con portón blanco',
      'isDefault': false,
    },
  ];

  static final ValueNotifier<Map<String, dynamic>> activeAddressNotifier = ValueNotifier<Map<String, dynamic>>(
    _addresses.firstWhere((a) => a['isDefault'] == true, orElse: () => _addresses.first),
  );

  static List<Map<String, dynamic>> get addresses => _addresses;

  static Map<String, dynamic> get activeAddress => activeAddressNotifier.value;

  static String get activeAddressString {
    final a = activeAddress;
    return '${a['street']}, ${a['district']}';
  }

  static String get activeAddressSummary {
    final a = activeAddress;
    return '${a['alias']} (${a['district']})';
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
        a['street'] = street;
        a['district'] = district;
        a['reference'] = reference;
        if (isDefault) {
          setActiveAddress(id);
        }
        break;
      }
    }
    // Refresh notifier if the active address was edited
    if (activeAddress['id'] == id) {
      activeAddressNotifier.value = Map<String, dynamic>.from(
        _addresses.firstWhere((a) => a['id'] == id),
      );
    }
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
      'icon': alias.toLowerCase().contains('trabajo') || alias.toLowerCase().contains('oficina')
          ? Icons.business_rounded
          : (alias.toLowerCase().contains('playa')
              ? Icons.beach_access_rounded
              : Icons.home_rounded),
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
  }

  static void deleteAddress(String id) {
    final wasActive = activeAddress['id'] == id;
    _addresses.removeWhere((a) => a['id'] == id);

    if (wasActive && _addresses.isNotEmpty) {
      _addresses.first['isDefault'] = true;
      activeAddressNotifier.value = Map<String, dynamic>.from(_addresses.first);
    }
  }
}

