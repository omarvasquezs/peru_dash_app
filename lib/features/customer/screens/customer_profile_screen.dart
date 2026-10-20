import 'package:flutter/material.dart';
import 'package:peru_dash_app/features/vendor/screens/vendor_products_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_addresses_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_payment_methods_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_coupons_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_help_center_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  final String customerName;
  final VoidCallback onSwitchToDriver;

  const CustomerProfileScreen({
    super.key,
    required this.customerName,
    required this.onSwitchToDriver,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.orange.withValues(alpha: 0.15),
                  border: Border.all(color: Colors.orange, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text('OV', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange)),
              ),
              const SizedBox(height: 12),
              Text(customerName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              const SizedBox(height: 4),
              const Text('+51 987 654 321 • cliente@perudash.pe', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // Quick switch card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFEDD5)),
            boxShadow: const [
              BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.two_wheeler, color: Colors.orange, size: 28),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modo Repartidor', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 14)),
                    Text('Cambiar a la vista de conductor para la demo', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: onSwitchToDriver,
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

        // Acceso al Portal de Proveedores para publicar productos
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
            boxShadow: const [
              BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.storefront, color: Colors.white, size: 20),
            ),
            title: const Text(
              '🏪 Portal de Proveedor / Publicar Menú',
              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: const Text(
              'Publica platos, combos y gestiona disponibilidad en tiempo real',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.orange),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VendorProductsScreen()),
              );
            },
          ),
        ),

        _buildProfileTile(
          Icons.location_on_outlined,
          'Direcciones Guardadas',
          'Casa, Trabajo, Casa de Playa',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerAddressesScreen()),
            );
          },
        ),
        _buildProfileTile(
          Icons.payment_outlined,
          'Métodos de Pago',
          'Yape, Plin, Tarjeta **** 4812',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerPaymentMethodsScreen()),
            );
          },
        ),
        _buildProfileTile(
          Icons.local_offer_outlined,
          'Cupones & Promociones',
          '4 cupones activos (ANDAFAST20, etc.)',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerCouponsScreen()),
            );
          },
        ),
        _buildProfileTile(
          Icons.help_outline,
          'Centro de Ayuda Andafast',
          'Soporte en vivo, WhatsApp y reclamos',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerHelpCenterScreen()),
            );
          },
        ),
        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTile(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
        onTap: onTap,
      ),
    );
  }
}

