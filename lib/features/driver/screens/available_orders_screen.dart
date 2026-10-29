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
  final Function(Map<String, dynamic>)? onRejectOrder;
  final VoidCallback onAdvanceStep;
  final VoidCallback? onReloadOrders;

  const AvailableOrdersScreen({
    super.key,
    required this.isOnline,
    required this.onToggleOnline,
    required this.todayEarnings,
    required this.completedDeliveries,
    required this.activeDelivery,
    required this.availableOrders,
    required this.onAcceptOrder,
    this.onRejectOrder,
    required this.onAdvanceStep,
    this.onReloadOrders,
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

        // AndaFast Delivery & AndaFast Drive Dual Service Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.two_wheeler, color: Colors.orange, size: 18),
                    SizedBox(width: 4),
                    Icon(Icons.directions_car, color: Color(0xFF38BDF8), size: 18),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modo: Delivery 🛵 + AndaFast Drive 🚗',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5),
                    ),
                    Text(
                      'Recibe pedidos de restaurantes/tiendas y rutas de movilidad AndaFast Drive',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF10B981)),
                ),
                child: const Text(
                  'ACTIVO',
                  style: TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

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
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Entregar a: ${activeDelivery!['customer']}',
                                  style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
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
                                  'VINCULADO',
                                  style: TextStyle(color: Color(0xFF16A34A), fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(activeDelivery!['customerAddress'] as String, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                          const SizedBox(height: 2),
                          Text(
                            'Distancia: ${activeDelivery!['distance']} • Tel: ${activeDelivery!['customerPhone'] ?? "+51 987 654 321"}',
                            style: const TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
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
                  statusStep: (activeDelivery!['step'] as int? ?? 1) == 0
                      ? 1
                      : ((activeDelivery!['step'] as int? ?? 1) == 1 ? 2 : 3),
                ),

                const SizedBox(height: 14),

                // Step status indicator: Recogido -> En camino -> Entregado
                _buildDriverStatusStepper(activeDelivery!['step'] as int),
                const SizedBox(height: 12),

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
              Row(
                children: [
                  if (onReloadOrders != null)
                    InkWell(
                      onTap: onReloadOrders,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, size: 14, color: Color(0xFF475569)),
                            SizedBox(width: 4),
                            Text('Recargar', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                          ],
                        ),
                      ),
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
              child: Column(
                children: [
                  const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 40),
                  const SizedBox(height: 10),
                  const Text(
                    'No hay más pedidos pendientes por el momento.\n¡Excelente trabajo!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  if (onReloadOrders != null)
                    ElevatedButton.icon(
                      onPressed: onReloadOrders,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('🔄 Generar Nuevas Solicitudes Demo (Lima & Playa)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                ],
              ),
            )
          else
            ...availableOrders.map((order) => _buildOrderOpportunityCard(order, onAcceptOrder, onRejectOrder)),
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

  Widget _buildDriverStatusStepper(int step) {
    final stages = [
      {'label': 'Recogido', 'icon': Icons.inventory_2_outlined},
      {'label': 'En camino', 'icon': Icons.two_wheeler},
      {'label': 'Entregado', 'icon': Icons.check_circle_outline},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(stages.length * 2 - 1, (index) {
          if (index.isOdd) {
            final prevStageIdx = index ~/ 2;
            final isCompleted = step > prevStageIdx;
            return Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
              ),
            );
          }
          final stageIdx = index ~/ 2;
          final isCurrent = step == stageIdx;
          final isDone = step > stageIdx;
          final color = isDone
              ? const Color(0xFF16A34A)
              : (isCurrent ? Colors.orange : const Color(0xFF94A3B8));

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDone ? Icons.check_circle : (stages[stageIdx]['icon'] as IconData),
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                stages[stageIdx]['label'] as String,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: (isCurrent || isDone) ? FontWeight.bold : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDeliveryStepButton(int step, VoidCallback onAdvance) {
    String label = '1. Marcar como Recogido en Tienda 📦';
    Color btnColor = Colors.orange;

    if (step == 1) {
      label = '2. Cambiar Estado: En Camino al Cliente 🛵';
      btnColor = const Color(0xFF2563EB);
    } else if (step == 2) {
      label = '3. Cambiar Estado: Entregado al Cliente ✅';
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
    Function(Map<String, dynamic>)? onReject,
  ) {
    final isBeach = (order['customerAddress'] as String).toLowerCase().contains('playa') ||
        (order['customerAddress'] as String).toLowerCase().contains('hermosa');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBeach ? const Color(0xFF38BDF8) : const Color(0xFFE2E8F0),
          width: isBeach ? 1.5 : 1.0,
        ),
        boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        order['store'] as String,
                        style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isBeach) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF38BDF8)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.beach_access, size: 12, color: Color(0xFF0284C7)),
                            SizedBox(width: 3),
                            Text('RUTA PLAYA', style: TextStyle(color: Color(0xFF0284C7), fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                'S/ ${(order['fee'] as num).toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(isBeach ? Icons.beach_access : Icons.near_me, color: isBeach ? const Color(0xFF0284C7) : Colors.orange, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${order['distance']} • Destino: ${order['customerAddress']}',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (onReject != null) ...[
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: () => onReject(order),
                    icon: const Icon(Icons.close, size: 15, color: Color(0xFFDC2626)),
                    label: const Text('Rechazar', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold, fontSize: 12.5)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: () => onAccept(order),
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(
                    isBeach ? 'Aceptar Ruta Playa 🏖️' : 'Aceptar Pedido',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isBeach ? const Color(0xFF0284C7) : Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// DELIVERY HISTORY SCREEN
// ------------------------------------------
