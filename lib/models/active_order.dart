class ActiveOrder {
  final String orderId;
  final String storeName;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  int statusStep; // 0: Recibido, 1: En preparación, 2: En camino, 3: Entregado
  final String driverName;
  final String driverVehicle;

  ActiveOrder({
    required this.orderId,
    required this.storeName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.deliveryAddress,
    this.statusStep = 1,
    this.driverName = "Carlos Mendoza",
    this.driverVehicle = "Moto Honda CB125 (Placa: 4521-7B)",
  });
}

