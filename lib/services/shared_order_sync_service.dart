import 'package:flutter/foundation.dart';
import 'package:peru_dash_app/models/active_order.dart';
import 'package:peru_dash_app/services/customer_address_service.dart';

/// Servicio singleton para vincular y sincronizar en tiempo real
/// los pedidos y el estado de entrega entre la App Cliente y la App Conductor.
class SharedOrderSyncService {
  static final SharedOrderSyncService _instance = SharedOrderSyncService._internal();
  factory SharedOrderSyncService() => _instance;

  SharedOrderSyncService._internal() {
    reloadAvailableOrders();
    reloadStoreOrders();
    CustomerAddressService.activeAddressNotifier.addListener(_onCustomerAddressChanged);
  }

  static SharedOrderSyncService get instance => _instance;

  final ValueNotifier<ActiveOrder?> activeOrderNotifier = ValueNotifier<ActiveOrder?>(null);
  final ValueNotifier<List<Map<String, dynamic>>> availableOrdersNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  final ValueNotifier<List<Map<String, dynamic>>> storeOrdersNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  ActiveOrder? get currentOrder => activeOrderNotifier.value;

  void _initializeDefaultOrder() {
    final activeAddress = CustomerAddressService.activeAddressString;

    activeOrderNotifier.value = ActiveOrder(
      orderId: "#PD-4092",
      storeName: "Pollería Roky's San Isidro",
      storeAddress: "Av. Rivera Navarrete 420, San Isidro",
      items: [
        {"name": "1/4 Pollo a la Brasa", "qty": 2, "price": 24.90},
        {"name": "Jarra Chicha 1L", "qty": 1, "price": 8.50},
      ],
      subtotal: 58.30,
      deliveryFee: 3.50,
      total: 61.80,
      deliveryAddress: activeAddress,
      statusStep: 1, // Cocinando en restaurante
      driverName: "Carlos Mendoza",
      driverVehicle: "Moto Honda CB125 (Placa: 4521-7B)",
      customerName: "Omar Vásquez",
      customerPhone: "+51 987 654 321",
    );

    reloadAvailableOrders();
    reloadStoreOrders();
  }

  void _onCustomerAddressChanged() {
    final newAddress = CustomerAddressService.activeAddressString;
    final order = activeOrderNotifier.value;
    if (order != null) {
      activeOrderNotifier.value = ActiveOrder(
        orderId: order.orderId,
        storeName: order.storeName,
        storeAddress: order.storeAddress,
        items: order.items,
        subtotal: order.subtotal,
        deliveryFee: order.deliveryFee,
        total: order.total,
        deliveryAddress: newAddress,
        statusStep: order.statusStep,
        driverName: order.driverName,
        driverVehicle: order.driverVehicle,
        customerName: order.customerName,
        customerPhone: order.customerPhone,
      );
    }
  }

  /// Avanza el paso desde el lado del Conductor
  void driverAdvanceStep() {
    final order = activeOrderNotifier.value;
    if (order == null) return;

    int nextStep = order.statusStep;
    if (order.statusStep <= 1) {
      // 1. Llegué al Restaurante -> Recogiendo pedido
      nextStep = 2;
    } else if (order.statusStep == 2) {
      // 2. Confirmar Pedido Recogido y En Ruta -> En camino con GPS activo
      nextStep = 3;
    } else if (order.statusStep == 3) {
      // 3. Confirmar Entrega al Cliente y Cobro -> Entregado
      nextStep = 4;
    }

    setOrderStep(nextStep);
  }

  /// Establece un paso específico de la orden (0..4)
  void setOrderStep(int step) {
    final order = activeOrderNotifier.value;
    if (order == null) return;

    activeOrderNotifier.value = ActiveOrder(
      orderId: order.orderId,
      storeName: order.storeName,
      storeAddress: order.storeAddress,
      items: order.items,
      subtotal: order.subtotal,
      deliveryFee: order.deliveryFee,
      total: order.total,
      deliveryAddress: order.deliveryAddress,
      statusStep: step,
      driverName: order.driverName,
      driverVehicle: order.driverVehicle,
      customerName: order.customerName,
      customerPhone: order.customerPhone,
    );
  }

  /// Conductor acepta un pedido de la lista de oportunidades
  void acceptOrderAsDriver(Map<String, dynamic> orderMap) {
    // Retirar de disponibles
    final currentList = List<Map<String, dynamic>>.from(availableOrdersNotifier.value);
    currentList.removeWhere((o) => o['id'] == orderMap['id']);
    availableOrdersNotifier.value = currentList;

    activeOrderNotifier.value = ActiveOrder(
      orderId: orderMap['id'] as String,
      storeName: orderMap['store'] as String,
      storeAddress: (orderMap['storeAddress'] as String?) ?? 'Av. Principal 123',
      items: [
        {"name": orderMap['items'] ?? "Pedido completo", "qty": 1, "price": (orderMap['fee'] as num).toDouble()}
      ],
      subtotal: (orderMap['fee'] as num).toDouble() * 3.5,
      deliveryFee: (orderMap['fee'] as num).toDouble(),
      total: (orderMap['fee'] as num).toDouble() * 4.5,
      deliveryAddress: orderMap['customerAddress'] as String,
      statusStep: 1, // En preparación / conductor en camino
      driverName: "Carlos Mendoza",
      driverVehicle: "Moto Honda CB125 (Placa: 4521-7B)",
      customerName: (orderMap['customer'] as String?) ?? "Cliente Andafast",
      customerPhone: "+51 987 654 321",
    );
  }

  /// Conductor rechaza un pedido de la lista de oportunidades
  void rejectOrderAsDriver(String orderId) {
    final currentList = List<Map<String, dynamic>>.from(availableOrdersNotifier.value);
    currentList.removeWhere((o) => o['id'] == orderId);
    availableOrdersNotifier.value = currentList;
  }

  /// Cliente realiza un nuevo pedido desde el carrito o pasarela
  void clientCreateNewOrder(ActiveOrder newOrder) {
    activeOrderNotifier.value = newOrder;
    reloadAvailableOrders();
    final updatedStoreOrders = List<Map<String, dynamic>>.from(storeOrdersNotifier.value);
    updatedStoreOrders.insert(0, {
      'id': newOrder.orderId,
      'customer': newOrder.customerName,
      'phone': newOrder.customerPhone,
      'address': newOrder.deliveryAddress,
      'items': newOrder.itemsSummary,
      'total': newOrder.total,
      'status': 'pending', // pending -> preparing -> ready -> rejected
      'timeAgo': 'Hace instantes',
      'driver': newOrder.driverName,
    });
    storeOrdersNotifier.value = updatedStoreOrders;
  }

  /// Comercio acepta pedido entrante
  void acceptOrderAsStore(String orderId) {
    final list = List<Map<String, dynamic>>.from(storeOrdersNotifier.value);
    for (int i = 0; i < list.length; i++) {
      if (list[i]['id'] == orderId) {
        list[i] = {...list[i], 'status': 'preparing'};
      }
    }
    storeOrdersNotifier.value = list;
    if (activeOrderNotifier.value?.orderId == orderId) {
      setOrderStep(1);
    }
  }

  /// Comercio rechaza pedido entrante
  void rejectOrderAsStore(String orderId) {
    final list = List<Map<String, dynamic>>.from(storeOrdersNotifier.value);
    for (int i = 0; i < list.length; i++) {
      if (list[i]['id'] == orderId) {
        list[i] = {...list[i], 'status': 'rejected'};
      }
    }
    storeOrdersNotifier.value = list;
  }

  /// Comercio indica que el pedido está listo para recoger por el repartidor
  void markOrderReadyAsStore(String orderId) {
    final list = List<Map<String, dynamic>>.from(storeOrdersNotifier.value);
    for (int i = 0; i < list.length; i++) {
      if (list[i]['id'] == orderId) {
        list[i] = {...list[i], 'status': 'ready'};
      }
    }
    storeOrdersNotifier.value = list;
    if (activeOrderNotifier.value?.orderId == orderId) {
      setOrderStep(2);
    }
  }

  /// Recarga los pedidos entrantes en el Panel del Comercio
  void reloadStoreOrders() {
    final active = activeOrderNotifier.value;
    storeOrdersNotifier.value = [
      if (active != null)
        {
          'id': active.orderId,
          'customer': active.customerName,
          'phone': active.customerPhone,
          'address': active.deliveryAddress,
          'items': active.itemsSummary,
          'total': active.total,
          'status': active.statusStep >= 2 ? 'ready' : 'preparing',
          'timeAgo': 'Pedido vinculado en vivo',
          'driver': active.driverName,
        },
      {
        'id': '#PD-4105',
        'customer': 'Valeria Quispe',
        'phone': '+51 994 112 330',
        'address': 'Av. Aviación 2810, San Borja',
        'items': '2x 1/4 Pollo a la Brasa + 1x Jarra Chicha 1L',
        'total': 58.30,
        'status': 'pending',
        'timeAgo': 'Hace 1 min',
        'driver': 'Por asignar',
      },
      {
        'id': '#PD-4102',
        'customer': 'Rodrigo Salazar',
        'phone': '+51 981 445 219',
        'address': 'Calle Los Pinos 340, Miraflores',
        'items': '1x Pollo Entero Familiar + Gaseosa 1.5L',
        'total': 79.90,
        'status': 'pending',
        'timeAgo': 'Hace 3 min',
        'driver': 'Carlos Mendoza (Cerca)',
      },
    ];
  }

  /// Reinicia el ciclo de demostración
  void resetOrderCycle() {
    _initializeDefaultOrder();
  }

  /// Representación del pedido activo adaptada para la pantalla de Andafast Driver
  Map<String, dynamic>? get driverActiveDelivery {
    final order = activeOrderNotifier.value;
    if (order == null || order.statusStep >= 4) return null;

    final isBeach = order.deliveryAddress.toLowerCase().contains('playa') ||
        order.deliveryAddress.toLowerCase().contains('hermosa');

    // Mapeo de statusStep (0..4) a paso de conductor (0..2):
    // 0 o 1 -> 0: Llegué al Restaurante 📍
    // 2      -> 1: Confirmar Pedido Recogido y En Ruta 🛵
    // 3      -> 2: Confirmar Entrega al Cliente y Cobro ✅
    int driverStep = 0;
    if (order.statusStep == 2) {
      driverStep = 1;
    } else if (order.statusStep == 3) {
      driverStep = 2;
    }

    return {
      'id': order.orderId,
      'store': order.storeName,
      'storeAddress': order.storeAddress,
      'customer': order.customerName,
      'customerPhone': order.customerPhone,
      'customerAddress': order.deliveryAddress,
      'distance': isBeach ? '43.2 km' : '2.8 km',
      'fee': isBeach ? 38.50 : 14.50,
      'step': driverStep,
      'items': order.itemsSummary,
    };
  }

  /// Recarga el pool de pedidos disponibles (Lima y Playas del Sur)
  void reloadAvailableOrders() {
    final activeId = activeOrderNotifier.value?.orderId;

    final pool = <Map<String, dynamic>>[
      {
        'id': '#PD-7720',
        'store': 'Pardos Chicken Panamericana',
        'storeAddress': 'C.C. Mall del Sur, San Juan de Miraflores',
        'customer': 'Familia Barrenechea (Playa)',
        'customerAddress': 'Km 43 Panamericana Sur, Condominio Playa El Silencio, Punta Hermosa',
        'distance': '41.5 km',
        'fee': 42.00,
        'items': '1x Pollo Entero a la Brasa + Papas + Gaseosa 2.25L',
      },
      {
        'id': '#PD-5120',
        'store': 'Bembos Express',
        'storeAddress': 'Av. Las Begonias 415, San Isidro',
        'customer': 'Andrea Torres',
        'customerAddress': 'Av. Pardo 620, Miraflores',
        'distance': '2.4 km',
        'fee': 12.00,
        'items': 'Combo La Clásica x2',
      },
      {
        'id': '#PD-5121',
        'store': 'Tambo+ Corpac',
        'storeAddress': 'Av. Guardia Civil 380, San Borja',
        'customer': 'Mateo Morales',
        'customerAddress': 'Jr. Dante 210, Surquillo',
        'distance': '1.6 km',
        'fee': 8.50,
        'items': 'Bebidas y snacks',
      },
      {
        'id': '#PD-5122',
        'store': 'Inkafarma San Borja',
        'storeAddress': 'Av. San Luis 1820, San Borja',
        'customer': 'Lucía Vega',
        'customerAddress': 'Calle 28, San Borja',
        'distance': '3.1 km',
        'fee': 14.00,
        'items': 'Medicamentos de urgencia',
      },
    ];

    availableOrdersNotifier.value = pool.where((o) => o['id'] != activeId).toList();
  }
}

