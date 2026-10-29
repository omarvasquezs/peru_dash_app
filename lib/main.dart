import 'package:flutter/material.dart';
import 'package:peru_dash_app/features/admin/screens/admin_contacts_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart';
import 'package:peru_dash_app/features/customer/widgets/payment_gateway_sheet.dart';
import 'package:peru_dash_app/features/vendor/screens/vendor_products_screen.dart';
import 'package:peru_dash_app/main_customer.dart';
import 'package:peru_dash_app/main_driver.dart';
import 'package:peru_dash_app/shared_widgets/live_tracking_map_widget.dart';
import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';

void main() {
  runApp(const PeruDashDemoLauncherApp());
}

class PeruDashDemoLauncherApp extends StatelessWidget {
  const PeruDashDemoLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perú Dash / AndaFast - 3 Interfaces',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ResponsiveMobileFrame(child: child ?? const SizedBox.shrink()),
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      home: const DemoRoleSelectionScreen(),
    );
  }
}

class DemoRoleSelectionScreen extends StatelessWidget {
  const DemoRoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset('assets/images/logo.png', height: 84),
                ),
                const SizedBox(height: 12),
                const Text(
                  'PERÚ DASH / ANDAFAST',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '3 interfaces integradas en una sola plataforma conectada a DDEV',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 18),
                const Text(
                  'LAS 3 INTERFACES PRINCIPALES DE LA PLATAFORMA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 10),

                // 1. App del cliente 📱
                _buildMainInterfaceCard(
                  context: context,
                  title: '1. App del cliente 📱',
                  badgeText: 'Compras & Delivery',
                  icon: Icons.phone_iphone,
                  color: Colors.orange,
                  bullets: const [
                    'Ve restaurantes / tiendas.',
                    'Hace el pedido.',
                    'Paga (Yape, Plin, Tarjeta, Efectivo).',
                    'Ve el estado y ubicación del repartidor en vivo.',
                  ],
                  primaryButtonLabel: 'Abrir App Cliente',
                  onPrimaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CustomerDashboardScreen(customerName: 'Omar Vásquez'),
                      ),
                    );
                  },
                  secondaryButtonLabel: 'Login / Registro',
                  onSecondaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomerApp(initialProfile: 'customer')),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // 2. App del repartidor / conductor 🛵🚗
                _buildMainInterfaceCard(
                  context: context,
                  title: '2. App del repartidor / conductor 🛵🚗',
                  badgeText: 'Delivery + AndaFast Drive',
                  icon: Icons.two_wheeler,
                  color: const Color(0xFF10B981),
                  bullets: const [
                    'Recibe pedidos cercanos.',
                    'Acepta o rechaza solicitudes.',
                    'Ve la ruta en el mapa GPS.',
                    'Cambia estados: recogido → en camino → entregado.',
                    'Preparado también para AndaFast Drive 🚗.',
                  ],
                  primaryButtonLabel: 'Abrir App Repartidor',
                  onPrimaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DriverDashboardScreen(driverName: 'Carlos Mendoza'),
                      ),
                    );
                  },
                  secondaryButtonLabel: 'Login / Registro',
                  onSecondaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DriverApp()),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // 3. Panel/app del comercio 🏪
                _buildMainInterfaceCard(
                  context: context,
                  title: '3. Panel / app del comercio 🏪',
                  badgeText: 'Restaurantes & Tiendas',
                  icon: Icons.storefront,
                  color: const Color(0xFF6366F1),
                  bullets: const [
                    'Restaurante o tienda recibe pedidos en vivo.',
                    'Acepta / rechaza pedidos entrantes.',
                    'Indica cuándo el pedido está listo.',
                    'Administra productos, precios y horarios.',
                  ],
                  primaryButtonLabel: 'Abrir Panel Comercio',
                  onPrimaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorProductsScreen()),
                    );
                  },
                  secondaryButtonLabel: 'Login / Registro',
                  onSecondaryTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomerApp(initialProfile: 'business')),
                    );
                  },
                ),
                const SizedBox(height: 22),

                const Text(
                  'CONTROL CENTRAL & UTILIDADES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),

                // 4. Panel Administrador
                _buildRoleCard(
                  context: context,
                  title: 'Panel Administrador (Control Central)',
                  subtitle: 'Control de usuarios, comercios, repartidores, contactos y registro de SMS en MariaDB',
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF0284C7),
                  badgeText: 'Sistemas / BD',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminContactsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 5. Demostración de Pasarela de Pago
                _buildRoleCard(
                  context: context,
                  title: 'Pasarela de Pagos Perú',
                  subtitle: 'Prueba rápida de cobro por Yape (código de aprobación), Plin, Tarjeta y Efectivo',
                  icon: Icons.credit_card,
                  color: const Color(0xFFEC4899),
                  badgeText: 'Fintech / Checkout',
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => PaymentGatewaySheet(
                        subtotal: 54.90,
                        deliveryFee: 5.00,
                        items: const [
                          {'name': '1/4 Pollo a la Brasa con Papas', 'price': 24.90, 'qty': 2},
                          {'name': 'Chicha Morada 1L', 'price': 8.50, 'qty': 1},
                        ],
                        deliveryAddress: 'Av. Javier Prado Este 2450, San Borja',
                        onPaymentSuccess: (order) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('¡Orden ${order.orderId} pagada con éxito!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 6. Demostración de Mapa Google Maps en Vivo
                _buildRoleCard(
                  context: context,
                  title: 'Google Maps Live Tracking',
                  subtitle: 'HUD con velocímetro, capas satélite/tráfico y ruta animada en calles de Lima',
                  icon: Icons.map_outlined,
                  color: const Color(0xFF0EA5E9),
                  badgeText: 'Geolocalización GPS',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Scaffold(
                          appBar: AppBar(
                            title: const Text('Simulador GPS Google Maps', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0F172A),
                            elevation: 0.5,
                          ),
                          body: const LiveTrackingMapWidget(
                            originName: "Pollería Roky's (San Isidro)",
                            destinationName: "Cliente (San Borja)",
                            driverName: "Carlos Mendoza",
                            driverVehicle: "Moto Honda CB125 (4521-7B)",
                            height: double.infinity,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified, color: Colors.green, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Las 3 interfaces están sincronizadas en tiempo real entre sí y conectadas a la base de datos de DDEV.',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainInterfaceCard({
    required BuildContext context,
    required String title,
    required String badgeText,
    required IconData icon,
    required Color color,
    required List<String> bullets,
    required String primaryButtonLabel,
    required VoidCallback onPrimaryTap,
    required String secondaryButtonLabel,
    required VoidCallback onSecondaryTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                  Expanded(
                    child: Text(
                      b,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: onPrimaryTap,
                  icon: const Icon(Icons.open_in_new, size: 15),
                  label: Text(primaryButtonLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: onSecondaryTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(secondaryButtonLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String badgeText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: color,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
