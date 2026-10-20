import "package:flutter/material.dart";
import "package:peru_dash_app/models/active_order.dart";
import "package:peru_dash_app/shared_widgets/live_tracking_map_widget.dart";

class CustomerOrdersScreen extends StatelessWidget {
  final ActiveOrder? activeOrder;
  final VoidCallback onSimulateNextStep;

  const CustomerOrdersScreen({
    super.key,
    required this.activeOrder,
    required this.onSimulateNextStep,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (activeOrder != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFEDD5), width: 1.5),
              boxShadow: const [
                BoxShadow(color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pedido Activo ${activeOrder!.orderId}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                        Text('Origen: ${activeOrder!.storeName}', style: const TextStyle(color: Color(0xFFEA580C), fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.fiber_manual_record, color: Color(0xFFD97706), size: 8),
                          SizedBox(width: 4),
                          Text('EN VIVO', style: TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.bold, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tracking Steps Indicator
                _buildTrackingTimeline(activeOrder!.statusStep),

                const SizedBox(height: 18),
                // Mapa Google Maps con seguimiento GPS en vivo (Tamaño amplio: 380px)
                LiveTrackingMapWidget(
                  originName: activeOrder!.storeName,
                  destinationName: activeOrder!.deliveryAddress,
                  driverName: activeOrder!.driverName,
                  driverVehicle: activeOrder!.driverVehicle,
                  height: 380, // Tamaño grande para lucir el mapa
                ),

                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE2E8F0)),

                // Driver details if in delivery
                if (activeOrder!.statusStep >= 2) ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.orange.withValues(alpha: 0.15),
                        ),
                        child: const Icon(Icons.two_wheeler, color: Colors.orange, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(activeOrder!.driverName, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(activeOrder!.driverVehicle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.phone, color: Color(0xFF16A34A), size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],

                // Action to advance status in demo
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onSimulateNextStep,
                    icon: const Icon(Icons.fast_forward, color: Colors.orange, size: 18),
                    label: const Text('Avanzar Estado del Pedido (Demo)', style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF7ED),
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],

        const Text(
          'Historial de Pedidos Anteriores',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 12),

        _buildPastOrderCard(
          orderId: "#PD-3912",
          store: "Bembos Burger",
          date: "Ayer, 8:45 PM",
          total: "S/ 36.80",
          items: "1x Combo La Clásica, 1x Papas Onduladas",
        ),
        const SizedBox(height: 10),
        _buildPastOrderCard(
          orderId: "#PD-3840",
          store: "Tambo+ Express",
          date: "22 Sep, 6:15 PM",
          total: "S/ 18.40",
          items: "2x Empanada de Carne, 1x Gaseosa 500ml",
        ),
      ],
    );
  }

  Widget _buildTrackingTimeline(int step) {
    final steps = [
      {'title': 'Recibido', 'icon': Icons.receipt},
      {'title': 'Cocinando', 'icon': Icons.soup_kitchen},
      {'title': 'En Camino', 'icon': Icons.delivery_dining},
      {'title': 'Entregado', 'icon': Icons.check_circle},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(steps.length, (index) {
        final isCompleted = index <= step;
        final isCurrent = index == step;
        return Expanded(
          child: Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? Colors.orange : const Color(0xFFF1F5F9),
                  border: isCurrent ? Border.all(color: const Color(0xFFEA580C), width: 2.5) : Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  steps[index]['icon'] as IconData,
                  size: 18,
                  color: isCompleted ? Colors.white : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                steps[index]['title'] as String,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPastOrderCard({
    required String orderId,
    required String store,
    required String date,
    required String total,
    required String items,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(store, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 15)),
              Text(total, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 4),
          Text(items, style: const TextStyle(color: Color(0xFF475569), fontSize: 12)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Entregado', style: TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// CUSTOMER PROFILE SCREEN
// ------------------------------------------
