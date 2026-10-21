import 'package:flutter/material.dart';
import 'package:peru_dash_app/customer_app/screens/register_business_screen.dart';
import 'package:peru_dash_app/features/admin/screens/admin_contacts_screen.dart';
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
      title: 'Perú Dash - Demostración Integral',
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.orange.withValues(alpha: 0.12),
                      border: Border.all(color: Colors.orange, width: 2),
                    ),
                    child: const Icon(Icons.rocket_launch, size: 44, color: Colors.orange),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'PERÚ DASH / ANDAFAST',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Super App de Delivery & Logística para el Perú',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),

                // 1. App Cliente
                _buildRoleCard(
                  context: context,
                  title: 'App Cliente',
                  subtitle: 'Catálogo con búsqueda inteligente, carrito, pasarela de pago y tracking GPS en vivo',
                  icon: Icons.shopping_bag_outlined,
                  color: Colors.orange,
                  badgeText: 'Experiencia Usuario',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomerApp()),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // 2. App Conductor
                _buildRoleCard(
                  context: context,
                  title: 'App Conductor / Repartidor',
                  subtitle: 'Navegación GPS Google Maps Turn-by-Turn, pedidos entrantes y liquidación de ganancias',
                  icon: Icons.two_wheeler,
                  color: const Color(0xFF10B981),
                  badgeText: 'Operación & Logística',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DriverApp()),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // 3. Portal Proveedores / Menú
                _buildRoleCard(
                  context: context,
                  title: 'Portal de Proveedores',
                  subtitle: 'Publicación de nuevos productos/platos en catálogo, gestión de stock y precios',
                  icon: Icons.restaurant_menu,
                  color: const Color(0xFF8B5CF6),
                  badgeText: 'Gestión de Menú',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const VendorProductsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // 4. Afiliación de Negocios
                _buildRoleCard(
                  context: context,
                  title: 'Afiliación de Negocios',
                  subtitle: 'Formulario de registro con validación de RUC de 11 dígitos y DNI con el backend',
                  icon: Icons.storefront,
                  color: const Color(0xFF6366F1),
                  badgeText: 'Comercios Aliados',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterBusinessScreen()),
                    );
                  },
                ),
                const SizedBox(height: 12),

                // 5. Demostración de Pasarela de Pago
                _buildRoleCard(
                  context: context,
                  title: 'Pasarela de Pagos Perú',
                  subtitle: 'Prueba interactiva de cobro por Yape (código de aprobación), Plin, Tarjeta y Efectivo',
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
                const SizedBox(height: 12),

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
                const SizedBox(height: 12),

                // 7. Panel de Administrador - Contactos & SMS en BD
                _buildRoleCard(
                  context: context,
                  title: 'Panel Administrador (Contactos & SMS)',
                  subtitle: 'Base de datos MariaDB en vivo: total de contactos registrados (celular/correo) y registro de SMS enviados',
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF0284C7),
                  badgeText: 'Base de Datos MariaDB',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminContactsScreen()),
                    );
                  },
                ),

                const SizedBox(height: 24),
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
                          'Todas las opciones se encuentran conectadas y validadas con la base de datos de DDEV.',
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
