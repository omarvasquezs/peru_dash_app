import "package:flutter/material.dart";

class DeliveryHistoryScreen extends StatelessWidget {
  final double todayEarnings;
  final int completedDeliveries;

  const DeliveryHistoryScreen({
    super.key,
    required this.todayEarnings,
    required this.completedDeliveries,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF047857)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Resumen Semanal de Conductor', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 6),
              const Text('S/ 482.50', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hoy: S/ ${todayEarnings.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  Text('$completedDeliveries entregas completadas', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        const Text(
          'Entregas Realizadas Hoy',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),

        _buildHistoryItem(
          orderId: '#PD-4089',
          store: "Pollería Roky's San Isidro",
          customer: "María Gómez (Miraflores)",
          time: "14:20 PM",
          earned: "S/ 14.50",
          tip: "S/ 3.00",
        ),
        _buildHistoryItem(
          orderId: '#PD-4082',
          store: "Bembos Dos de Mayo",
          customer: "Jorge Ramos (San Isidro)",
          time: "13:05 PM",
          earned: "S/ 12.00",
          tip: "S/ 2.50",
        ),
        _buildHistoryItem(
          orderId: '#PD-4076',
          store: "Tambo+ Angamos",
          customer: "Camila Díaz (Surquillo)",
          time: "12:10 PM",
          earned: "S/ 9.00",
          tip: "S/ 0.00",
        ),
        _buildHistoryItem(
          orderId: '#PD-4070',
          store: "Inkafarma Javier Prado",
          customer: "Fernando Ruiz (San Borja)",
          time: "11:15 AM",
          earned: "S/ 16.00",
          tip: "S/ 5.00",
        ),
      ],
    );
  }

  Widget _buildHistoryItem({
    required String orderId,
    required String store,
    required String customer,
    required String time,
    required String earned,
    required String tip,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.done_all, color: Colors.greenAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                  Text(customer, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  Text('$time • $orderId', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(earned, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 15)),
              Text('Propina: $tip', style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// DRIVER PROFILE SCREEN
// ------------------------------------------
