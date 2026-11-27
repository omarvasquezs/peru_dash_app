import 'package:flutter/material.dart';
import 'package:peru_dash_app/services/customer_address_service.dart';
import 'package:peru_dash_app/features/vendor/screens/vendor_products_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_addresses_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_payment_methods_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_coupons_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_help_center_screen.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/services/session_service.dart';
import 'package:peru_dash_app/main_customer.dart';

class CustomerProfileScreen extends StatefulWidget {
  final String customerName;
  final VoidCallback onSwitchToDriver;

  const CustomerProfileScreen({
    super.key,
    required this.customerName,
    required this.onSwitchToDriver,
  });

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  late String _displayName;
  String _displayPhone = '';
  String _displayEmail = '';

  @override
  void initState() {
    super.initState();
    _displayName = widget.customerName;
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return;
    final res = await ApiService.getProfile(token);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final user = res['data'] as Map;
      setState(() {
        final name = user['name']?.toString();
        if (name != null && name.isNotEmpty) _displayName = name;
        _displayPhone = user['phone_number']?.toString() ?? '';
        _displayEmail = user['email']?.toString() ?? '';
      });
    }
  }

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _displayName);
    final phoneCtrl = TextEditingController(text: _displayPhone.replaceAll('+51 ', ''));
    final emailCtrl = TextEditingController(text: _displayEmail);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.edit, color: Colors.orange, size: 24),
            SizedBox(width: 8),
            Text('Editar Perfil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nombres y Apellidos',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 9,
                decoration: InputDecoration(
                  labelText: 'Teléfono Móvil',
                  prefixText: '+51 ',
                  counterText: '',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Correo Electrónico',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _displayName = nameCtrl.text.trim();
                  _displayPhone = '+51 ${phoneCtrl.text.trim()}';
                  _displayEmail = emailCtrl.text.trim();
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('¡Datos de perfil actualizados exitosamente!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Guardar Cambios', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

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
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.orange.withValues(alpha: 0.15),
                      border: Border.all(color: Colors.orange, width: 2.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _displayName.length >= 2
                          ? _displayName.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
                          : 'OV',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ),
                  InkWell(
                    onTap: _showEditProfileDialog,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.orange,
                      ),
                      child: const Icon(Icons.edit, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _displayName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: _showEditProfileDialog,
                    child: const Icon(Icons.edit_outlined, size: 18, color: Colors.orange),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$_displayPhone • $_displayEmail',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _showEditProfileDialog,
                icon: const Icon(Icons.person_outline, size: 16, color: Colors.orange),
                label: const Text('Editar Información Personal', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.orange),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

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
                onPressed: widget.onSwitchToDriver,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Abrir'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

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

        // 1. DIRECCIONES GUARDADAS (EDITAR, AGREGAR, ELIMINAR, PERSISTIR)
        ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: CustomerAddressService.activeAddressNotifier,
          builder: (context, activeAddr, _) {
            final activeDesc = activeAddr != null
                ? '${activeAddr['alias']} (${activeAddr['district']})'
                : 'Sin direcciones guardadas';
            return _buildProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Direcciones Guardadas',
              subtitle: 'Activa: $activeDesc',
              badge: 'Cambiar',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CustomerAddressesScreen()),
                );
                setState(() {});
              },
            );
          },
        ),

        // 2. MÉTODOS DE PAGO (EDITAR, AGREGAR TARJETA, YAPE, PLIN)
        _buildProfileTile(
          icon: Icons.payment_outlined,
          title: 'Métodos de Pago',
          subtitle: 'Yape, Plin, Tarjeta **** 4812',
          badge: 'Gestionar',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerPaymentMethodsScreen()),
            );
          },
        ),

        // 3. CUPONES & PROMOCIONES (VER, CANJEAR CÓDIGOS, COPIAR)
        _buildProfileTile(
          icon: Icons.local_offer_outlined,
          title: 'Cupones & Promociones',
          subtitle: '4 cupones activos (ANDAFAST20, etc.)',
          badge: 'Canjear',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerCouponsScreen()),
            );
          },
        ),

        // 4. CENTRO DE AYUDA ANDAFAST (CHAT EN VIVO, WHATSAPP, RECLAMOS, FAQ)
        _buildProfileTile(
          icon: Icons.help_outline,
          title: 'Centro de Ayuda Andafast',
          subtitle: 'Soporte en vivo, WhatsApp y reclamos',
          badge: '24/7',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CustomerHelpCenterScreen()),
            );
          },
        ),
        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: () async {
            await ApiService.logout();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const CustomerHomePage(title: 'Andafast Delivery')),
              (route) => false,
            );
          },
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Andafast Perú v2.2.0 • Todas las opciones activas',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          splashColor: Colors.orange.withValues(alpha: 0.15),
          highlightColor: Colors.orange.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.orange, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: Text(
                              badge,
                              style: const TextStyle(
                                color: Colors.orange,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
