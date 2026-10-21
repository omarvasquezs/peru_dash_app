class ActiveOrder {
  final String orderId;
  final String storeName;
  final String storeAddress;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  int statusStep; // 0: Pedido recibido, 1: Cocinando, 2: Recojo, 3: En camino, 4: Entregado
  final String driverName;
  final String driverVehicle;
  final String customerName;
  final String customerPhone;

  ActiveOrder({
    required this.orderId,
    required this.storeName,
    this.storeAddress = "Av. Rivera Navarrete 420, San Isidro",
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.deliveryAddress,
    this.statusStep = 1,
    this.driverName = "Carlos Mendoza",
    this.driverVehicle = "Moto Honda CB125 (Placa: 4521-7B)",
    this.customerName = "Omar Vásquez",
    this.customerPhone = "+51 987 654 321",
  });

  String get itemsSummary => items.map((i) => '${i['qty'] ?? 1}x ${i['name']}').join(' + ');
}

