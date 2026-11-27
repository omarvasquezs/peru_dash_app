class ActiveOrder {
  final int? backendId;
  final String orderId;
  final String storeName;
  final String storeAddress;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  int statusStep; // 0: Pedido recibido, 1: Cocinando, 2: Recojo, 3: En camino, 4: Entregado
  final String status;
  final String driverName;
  final String driverVehicle;
  final String customerName;
  final String customerPhone;
  final String? createdAt;

  ActiveOrder({
    this.backendId,
    required this.orderId,
    required this.storeName,
    this.storeAddress = "Local aliado",
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.deliveryAddress,
    this.statusStep = 1,
    this.status = 'preparing',
    this.driverName = "Repartidor por asignar",
    this.driverVehicle = "Unidad asignada",
    this.customerName = "Cliente",
    this.customerPhone = "",
    this.createdAt,
  });

  factory ActiveOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final List<Map<String, dynamic>> parsedItems = rawItems is List
        ? rawItems.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];

    return ActiveOrder(
      backendId: json['id'] is int ? json['id'] as int : int.tryParse('${json['id'] ?? ''}'),
      orderId: (json['order_code'] ?? '#PD-${json['id'] ?? ''}').toString(),
      storeName: (json['store_name'] ?? 'Comercio Aliado').toString(),
      storeAddress: (json['store_address'] ?? 'Local aliado').toString(),
      items: parsedItems,
      subtotal: double.tryParse('${json['subtotal'] ?? 0}') ?? 0.0,
      deliveryFee: double.tryParse('${json['delivery_fee'] ?? 5.0}') ?? 5.0,
      total: double.tryParse('${json['total'] ?? 0}') ?? 0.0,
      deliveryAddress: (json['delivery_address'] ?? '').toString(),
      statusStep: int.tryParse('${json['status_step'] ?? 1}') ?? 1,
      status: (json['status'] ?? 'preparing').toString(),
      driverName: (json['driver_name'] ?? 'Repartidor asignado').toString(),
      driverVehicle: (json['driver_vehicle'] ?? 'Unidad asignada').toString(),
      customerName: (json['customer_name'] ?? 'Cliente').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  String get itemsSummary => items.map((i) => '${i['qty'] ?? 1}x ${i['name']}').join(' + ');
}
