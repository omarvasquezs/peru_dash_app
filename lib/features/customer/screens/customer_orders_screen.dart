import "package:flutter/material.dart";
import "package:peru_dash_app/models/active_order.dart";
import "package:peru_dash_app/shared_widgets/live_tracking_map_widget.dart";

class CustomerOrdersScreen extends StatelessWidget {
  final ActiveOrder? activeOrder;
  final VoidCallback onSimulateNextStep;
  final Function(int)? onJumpToStep;
  final VoidCallback? onGoToHome;

  const CustomerOrdersScreen({
    super.key,
    required this.activeOrder,
    required this.onSimulateNextStep,
    this.onJumpToStep,
    this.onGoToHome,
  });

  @override
  Widget build(BuildContext context) {
    if (activeOrder == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.receipt_long_outlined, size: 48, color: Colors.orange),
              ),
              const SizedBox(height: 20),
              const Text(
                'Aún no tienes pedidos',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tus pedidos en curso y su seguimiento GPS en tiempo real aparecerán aquí cuando compres en un restaurante o tienda.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              if (onGoToHome != null)
                ElevatedButton.icon(
                  onPressed: onGoToHome,
                  icon: const Icon(Icons.restaurant, size: 18),
                  label: const Text('Explorar Restaurantes y Tiendas'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final isBeach = (activeOrder!.deliveryAddress.toLowerCase().contains('playa') ||
            activeOrder!.deliveryAddress.toLowerCase().contains('hermosa'));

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
                // Encabezado de orden y restaurante
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Pedido Activo ${activeOrder!.orderId}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  activeOrder!.storeName,
                                  style: const TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                isBeach ? Icons.beach_access : Icons.location_on,
                                size: 14,
                                color: isBeach ? const Color(0xFF0284C7) : Colors.redAccent,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Destino: ${activeOrder!.deliveryAddress}',
                                  style: TextStyle(
                                    color: isBeach ? const Color(0xFF0369A1) : const Color(0xFF64748B),
                                    fontSize: 12,
                                    fontWeight: isBeach ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                const SizedBox(height: 18),

                // Tracking Timeline de 5 Pasos Oficiales
                _buildTrackingTimeline(activeOrder!.statusStep, isBeach),

                const SizedBox(height: 14),

                // Tarjeta Explicativa de la Fase Actual
                _buildStepStatusCard(activeOrder!.statusStep, activeOrder!, isBeach),

                const SizedBox(height: 16),

                // Mapa Google Maps con seguimiento GPS en vivo
                LiveTrackingMapWidget(
                  originName: activeOrder!.storeName,
                  destinationName: activeOrder!.deliveryAddress,
                  driverName: activeOrder!.driverName,
                  driverVehicle: activeOrder!.driverVehicle,
                  statusStep: activeOrder!.statusStep,
                  height: 380, // Tamaño amplio para lucir la ruta
                ),

                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE2E8F0)),

                // Datos del Motorizado si ya está asignado o en camino
                if (activeOrder!.statusStep >= 1) ...[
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
                            Row(
                              children: [
                                Text(
                                  activeOrder!.driverName,
                                  style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: const Color(0xFF86EFAC)),
                                  ),
                                  child: const Text(
                                    'VINCULADO 🟢',
                                    style: TextStyle(color: Color(0xFF16A34A), fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${activeOrder!.driverVehicle} • Asignado',
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                            ),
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
                  const SizedBox(height: 14),
                ],

                // Botón para avanzar el estado del pedido
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onSimulateNextStep,
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 20),
                    label: Text(
                      _getNextStepButtonLabel(activeOrder!.statusStep),
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    '💡 Puedes pulsar cualquier paso del ciclo arriba para simularlo al instante.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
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

  String _getNextStepButtonLabel(int currentStep) {
    switch (currentStep) {
      case 0:
        return 'Avanzar a: Cocinando en Restaurante';
      case 1:
        return 'Avanzar a: Recojo del Motorizado';
      case 2:
        return 'Avanzar a: Motorizado en Ruta a Playa';
      case 3:
        return 'Avanzar a: ¡Pedido Entregado!';
      default:
        return 'Reiniciar Ciclo del Pedido (Demo)';
    }
  }

  Widget _buildStepStatusCard(int step, ActiveOrder order, bool isBeach) {
    String title = '';
    String desc = '';
    IconData icon = Icons.info_outline;
    Color color = Colors.orange;

    switch (step) {
      case 0:
        title = '1. Pedido Confirmado';
        desc = 'La orden ${order.orderId} fue recibida por ${order.storeName} y está en cola de cocina.';
        icon = Icons.receipt_long_rounded;
        color = const Color(0xFF475569);
        break;
      case 1:
        title = '2. Cocinando en el Restaurante';
        desc = '${order.storeName} está preparando tu pollo a la brasa y guarniciones. Conductor ${order.driverName} ya fue notificado.';
        icon = Icons.soup_kitchen_rounded;
        color = Colors.orange;
        break;
      case 2:
        title = '3. Recojo del Motorizado';
        desc = '${order.driverName} ha llegado a ${order.storeName} y está recogiendo y asegurando tu pedido en su mochila térmica.';
        icon = Icons.storefront_rounded;
        color = const Color(0xFF2563EB);
        break;
      case 3:
        title = isBeach ? '4. Motorizado en Ruta hacia la Playa' : '4. Motorizado en Camino';
        desc = isBeach
            ? 'Carlos va por la Panamericana Sur rumbo a tu Casa de Playa en Punta Hermosa. Sigue su GPS en vivo en el mapa abajo.'
            : 'Carlos va en camino hacia ${order.deliveryAddress}. Sigue su GPS en vivo en el mapa abajo.';
        icon = Icons.two_wheeler_rounded;
        color = const Color(0xFF16A34A);
        break;
      case 4:
        title = '5. ¡Pedido Entregado con Éxito!';
        desc = isBeach
            ? 'Tu pedido fue entregado en Casa de Playa (Condominio El Silencio, Punta Hermosa). ¡A disfrutar!'
            : 'Tu pedido fue entregado en ${order.deliveryAddress}. ¡Buen provecho!';
        icon = Icons.check_circle_rounded;
        color = const Color(0xFF16A34A);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155), height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(int step, bool isBeach) {
    final steps = [
      {'title': 'Pedido', 'icon': Icons.receipt_long},
      {'title': 'Cocinando', 'icon': Icons.soup_kitchen},
      {'title': 'Recojo', 'icon': Icons.storefront},
      {'title': isBeach ? 'En Ruta Playa' : 'En Camino', 'icon': Icons.two_wheeler},
      {'title': 'Entregado', 'icon': Icons.check_circle},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(steps.length, (index) {
        final isCompleted = index <= step;
        final isCurrent = index == step;

        return Expanded(
          child: InkWell(
            onTap: () {
              if (onJumpToStep != null) {
                onJumpToStep!(index);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? Colors.orange : const Color(0xFFF1F5F9),
                      border: isCurrent
                          ? Border.all(color: const Color(0xFFEA580C), width: 2.5)
                          : Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: Colors.orange.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      steps[index]['icon'] as IconData,
                      size: 16,
                      color: isCompleted ? Colors.white : const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    steps[index]['title'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isCurrent ? FontWeight.bold : (isCompleted ? FontWeight.w600 : FontWeight.normal),
                      color: isCurrent
                          ? Colors.orange
                          : (isCompleted ? const Color(0xFF0F172A) : const Color(0xFF94A3B8)),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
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
