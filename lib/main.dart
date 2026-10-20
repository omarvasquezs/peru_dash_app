import 'package:flutter/material.dart';
import 'package:peru_dash_app/main_customer.dart';
import 'package:peru_dash_app/main_driver.dart';
import 'package:peru_dash_app/customer_app/screens/register_business_screen.dart';
import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';

void main() {
  runApp(const PeruDashDemoLauncherApp());
}

class PeruDashDemoLauncherApp extends StatelessWidget {
  const PeruDashDemoLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perú Dash - Demostración',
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
                const SizedBox(height: 18),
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
                const SizedBox(height: 6),
                const Text(
                  'Centro de Demostración y Presentación',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 28),

                // Card Cliente
                _buildRoleCard(
                  context: context,
                  title: 'App Cliente',
                  subtitle: 'Explorar restaurantes, catálogo, carrito y tracking de Google Maps en vivo',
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
                const SizedBox(height: 14),

                // Card Conductor
                _buildRoleCard(
                  context: context,
                  title: 'App Conductor / Repartidor',
                  subtitle: 'Navegación GPS Google Maps Turn-by-Turn, pedidos en tiempo real y ganancias',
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
                const SizedBox(height: 14),

                // Card Negocio
                _buildRoleCard(
                  context: context,
                  title: 'Registro de Negocios',
                  subtitle: 'Formulario de afiliación comercial de restaurantes y comercios aliados',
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
                const SizedBox(height: 26),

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
                      Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tip para la demo: Cada app cuenta con "Acceso Demo" rápido sin necesidad de reescribir credenciales.',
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
                            fontSize: 17,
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
