import "package:flutter/material.dart";
import "package:peru_dash_app/services/session_service.dart";
import "package:peru_dash_app/main.dart";

class DriverProfileScreen extends StatelessWidget {
  final String driverName;
  final VoidCallback onSwitchToCustomer;

  const DriverProfileScreen({
    super.key,
    required this.driverName,
    required this.onSwitchToCustomer,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.orange.withValues(alpha: 0.2),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.two_wheeler, size: 40, color: Colors.orange),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 14, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                driverName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  SizedBox(width: 4),
                  Text(
                    '4.96 • 184 entregas completadas',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Quick switch card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.shopping_bag_outlined, color: Colors.orange, size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modo Cliente', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                    Text('Cambiar a la vista de usuario para la demo', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: onSwitchToCustomer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
                child: const Text('Abrir'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildDriverInfoTile(Icons.two_wheeler, 'Vehículo Registrado', 'Moto Honda CB125 • Placa: 4521-7B'),
        _buildDriverInfoTile(Icons.badge_outlined, 'DNI y Licencia B-IIc', 'DNI: 47829104 • Vigente'),
        _buildDriverInfoTile(Icons.shield_outlined, 'SOAT y Seguro', 'Vigente hasta Dic 2026'),
        _buildDriverInfoTile(Icons.backpack_outlined, 'Mochila Térmica', 'Verificada y aprobada ✅'),
        _buildDriverInfoTile(Icons.account_balance_wallet_outlined, 'Cuenta de Pagos BCP', 'CCI: 002-194-00281920-19'),
        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: () async {
            await SessionService.instance.clearSession();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const DemoRoleSelectionScreen()),
              (route) => false,
            );
          },
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDriverInfoTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ),
    );
  }
}

