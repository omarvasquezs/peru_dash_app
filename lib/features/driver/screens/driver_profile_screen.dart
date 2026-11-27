import "package:flutter/material.dart";
import "package:peru_dash_app/services/api_service.dart";
import "package:peru_dash_app/main_driver.dart";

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

        _buildDriverInfoTile(Icons.two_wheeler, 'Vehículo Registrado', 'Unidad verificada'),
        _buildDriverInfoTile(Icons.badge_outlined, 'Documento y Licencia', 'Verificación de identidad'),
        _buildDriverInfoTile(Icons.shield_outlined, 'SOAT y Seguro', 'Documentación de conductor'),
        _buildDriverInfoTile(Icons.backpack_outlined, 'Mochila Térmica', 'Equipamiento de reparto'),
        _buildDriverInfoTile(Icons.account_balance_wallet_outlined, 'Cuenta de Pagos', 'Liquidaciones y depósitos'),
        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: () async {
            await ApiService.logout();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const DriverHomePage(title: 'Andafast Driver')),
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

