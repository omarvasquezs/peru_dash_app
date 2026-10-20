import "package:flutter/material.dart";
import "package:peru_dash_app/shared_widgets/live_tracking_map_widget.dart";

class AvailableOrdersScreen extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;
  final double todayEarnings;
  final int completedDeliveries;
  final Map<String, dynamic>? activeDelivery;
  final List<Map<String, dynamic>> availableOrders;
  final Function(Map<String, dynamic>) onAcceptOrder;
  final VoidCallback onAdvanceStep;

  const AvailableOrdersScreen({
    super.key,
    required this.isOnline,
    required this.onToggleOnline,
    required this.todayEarnings,
    required this.completedDeliveries,
    required this.activeDelivery,
    required this.availableOrders,
    required this.onAcceptOrder,
    required this.onAdvanceStep,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Online / Offline Switcher Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isOnline ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
            boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isOnline ? const Color(0xFF16A34A) : Colors.redAccent,
                      boxShadow: isOnline
                          ? [
                              BoxShadow(
                                color: const Color(0xFF16A34A).withValues(alpha: 0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOnline ? '🟢 CONECTADO • DISPONIBLE' : '🔴 DESCONECTADO',
                        style: TextStyle(
                          color: isOnline ? const Color(0xFF16A34A) : Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        isOnline ? 'Recibiendo solicitudes en San Isidro / Miraflores' : 'No recibirás pedidos en este estado',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: isOnline,
                onChanged: onToggleOnline,
                activeThumbColor: const Color(0xFF16A34A),
                activeTrackColor: Colors.green.withValues(alpha: 0.2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Metrics Summary Cards
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Ganancias Hoy',
                value: 'S/ ${todayEarnings.toStringAsFixed(2)}',
                icon: Icons.payments_outlined,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Entregas Hoy',
                value: '$completedDeliveries pedidos',
                icon: Icons.check_circle_outline,
                color: const Color(0xFF16A34A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ACTIVE DELIVERY SECTION (IF IN PROGRESS)
        if (activeDelivery != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFEDD5), width: 1.8),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flash_on, color: Colors.orange, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          'PEDIDO EN CURSO ${activeDelivery!['id']}',
                          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Ganas S/ ${(activeDelivery!['fee'] as num).toStringAsFixed(2)}',
                        style: const TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Pickup location
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.store, color: Colors.orange, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recoger en: ${activeDelivery!['store']}', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(activeDelivery!['storeAddress'] as String, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                          Text('Items: ${activeDelivery!['items']}', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 8.0, top: 4, bottom: 4),
                  child: Icon(Icons.more_vert, color: Color(0xFFCBD5E1), size: 16),
                ),

                // Delivery dropoff
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.person_pin_circle, color: Color(0xFF16A34A), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Entregar a: ${activeDelivery!['customer']}', style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(activeDelivery!['customerAddress'] as String, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                          Text('Distancia: ${activeDelivery!['distance']}', style: const TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Mapa Google Maps con simulación GPS Turn-by-Turn para conductor (380px)
                LiveTrackingMapWidget(
                  originName: activeDelivery!['store'] as String,
                  destinationName: activeDelivery!['customerAddress'] as String,
                  driverName: "Tú (Conductor)",
                  driverVehicle: "Moto Honda CB125",
                  isDriverView: true,
                  height: 380, // Tamaño grande
                ),

                const SizedBox(height: 14),

                // Step status button
                _buildDeliveryStepButton(activeDelivery!['step'] as int, onAdvanceStep),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],

        // AVAILABLE ORDERS FEED
        if (isOnline) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Solicitudes Cercanas Disponibles',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${availableOrders.length} disponibles',
                  style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (availableOrders.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Center(
                child: Text(
                  'No hay más pedidos pendientes por el momento.\n¡Excelente trabajo!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            )
          else
            ...availableOrders.map((order) => _buildOrderOpportunityCard(order, onAcceptOrder)),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3))],
            ),
            child: Column(
              children: [
                const Icon(Icons.power_settings_new, color: Color(0xFF94A3B8), size: 50),
                const SizedBox(height: 12),
                const Text('Estás Desconectado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 6),
                const Text(
                  'Activa el interruptor arriba para comenzar a recibir solicitudes de entrega en tu zona.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => onToggleOnline(true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: const Text('Conectarse Ahora'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryStepButton(int step, VoidCallback onAdvance) {
    String label = '1. Llegué al Restaurante 📍';
    Color btnColor = Colors.orange;

    if (step == 1) {
      label = '2. Confirmar Pedido Recogido y En Ruta 🛵';
      btnColor = const Color(0xFF2563EB);
    } else if (step == 2) {
      label = '3. Confirmar Entrega al Cliente y Cobro ✅';
      btnColor = const Color(0xFF16A34A);
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onAdvance,
        style: ElevatedButton.styleFrom(
          backgroundColor: btnColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildOrderOpportunityCard(
    Map<String, dynamic> order,
    Function(Map<String, dynamic>) onAccept,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order['store'] as String, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                'S/ ${(order['fee'] as num).toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.near_me, color: Colors.orange, size: 14),
              const SizedBox(width: 4),
              Text('${order['distance']} • Destino: ${order['customerAddress']}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => onAccept(order),
              icon: const Icon(Icons.check, size: 16),
              label: const Text('Aceptar Pedido'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// DELIVERY HISTORY SCREEN
// ------------------------------------------
