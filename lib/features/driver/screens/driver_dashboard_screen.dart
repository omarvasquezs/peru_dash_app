import "package:flutter/material.dart";
import "package:peru_dash_app/features/driver/screens/available_orders_screen.dart";
import "package:peru_dash_app/features/driver/screens/delivery_history_screen.dart";
import "package:peru_dash_app/features/driver/screens/driver_profile_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart";
import "package:peru_dash_app/services/shared_order_sync_service.dart";
import "package:peru_dash_app/services/session_service.dart";
import "package:peru_dash_app/main.dart";

class DriverDashboardScreen extends StatefulWidget {
  final String driverName;
  const DriverDashboardScreen({super.key, required this.driverName});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  int _selectedIndex = 0;
  bool _isOnline = true;
  double _todayEarnings = 84.50;
  int _completedDeliveries = 6;

  Map<String, dynamic>? get _activeDelivery => SharedOrderSyncService.instance.driverActiveDelivery;
  List<Map<String, dynamic>> get _availableOrdersPool =>
      SharedOrderSyncService.instance.availableOrdersNotifier.value;

  @override
  void initState() {
    super.initState();
    SharedOrderSyncService.instance.activeOrderNotifier.addListener(_syncSharedOrder);
    SharedOrderSyncService.instance.availableOrdersNotifier.addListener(_syncSharedOrder);
  }

  @override
  void dispose() {
    SharedOrderSyncService.instance.activeOrderNotifier.removeListener(_syncSharedOrder);
    SharedOrderSyncService.instance.availableOrdersNotifier.removeListener(_syncSharedOrder);
    super.dispose();
  }

  void _syncSharedOrder() {
    if (mounted) {
      setState(() {});
    }
  }

  void _reloadAvailableOrders({bool showFeedback = true}) {
    SharedOrderSyncService.instance.reloadAvailableOrders();

    if (showFeedback && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔄 Se han cargado nuevas solicitudes (rutas urbanas y hacia la playa).'),
          backgroundColor: Colors.blueAccent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout(BuildContext context) async {
    await SessionService.instance.clearSession();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DemoRoleSelectionScreen()),
      (route) => false,
    );
  }

  void _acceptOrder(Map<String, dynamic> order) {
    SharedOrderSyncService.instance.acceptOrderAsDriver(order);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ¡Aceptaste el pedido ${order['id']}! En camino a ${order['store']}.'),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  void _rejectOrder(Map<String, dynamic> order) {
    SharedOrderSyncService.instance.rejectOrderAsDriver(order['id'] as String);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Pedido ${order['id']} rechazado y reasignado a otro repartidor.'),
        backgroundColor: Colors.red[700],
      ),
    );
  }

  void _advanceDeliveryStep() {
    if (_activeDelivery == null) return;

    final currentStep = _activeDelivery!['step'] as int;
    if (currentStep < 2) {
      SharedOrderSyncService.instance.driverAdvanceStep();
    } else {
      // Completed delivery!
      final earned = (_activeDelivery!['fee'] as num).toDouble();
      final orderId = _activeDelivery!['id'];

      SharedOrderSyncService.instance.driverAdvanceStep();

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
               Icon(Icons.check_circle, color: Colors.greenAccent, size: 28),
               SizedBox(width: 10),
               Text('¡Entrega Exitosa!', style: TextStyle(color: Colors.white, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Has completado la entrega de $orderId.', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Ganancia acreditada:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(
                      '+ S/ ${earned.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _todayEarnings += earned;
                  _completedDeliveries += 1;
                });
                if (_availableOrdersPool.isEmpty) {
                  _reloadAvailableOrders(showFeedback: false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Continuar recibiendo pedidos'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      AvailableOrdersScreen(
        isOnline: _isOnline,
        onToggleOnline: (val) => setState(() => _isOnline = val),
        todayEarnings: _todayEarnings,
        completedDeliveries: _completedDeliveries,
        activeDelivery: _activeDelivery,
        availableOrders: _availableOrdersPool,
        onAcceptOrder: _acceptOrder,
        onRejectOrder: _rejectOrder,
        onAdvanceStep: _advanceDeliveryStep,
        onReloadOrders: _reloadAvailableOrders,
      ),
      DeliveryHistoryScreen(
        todayEarnings: _todayEarnings,
        completedDeliveries: _completedDeliveries,
      ),
      DriverProfileScreen(
        driverName: widget.driverName,
        onSwitchToCustomer: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CustomerDashboardScreen(customerName: 'Omar Vásquez'),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo_driver.png', height: 26),
            const SizedBox(width: 8),
            const Text(
              'ANDAFAST DRIVER',
              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, letterSpacing: 0.8),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CustomerDashboardScreen(customerName: 'Omar Vásquez'),
                ),
              );
            },
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.orange, size: 18),
            label: const Text('Ver Cliente', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF64748B)),
            onPressed: () => _logout(context),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.orange,
        unselectedItemColor: const Color(0xFF64748B),
        elevation: 10,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: _activeDelivery != null,
              label: const Text('1'),
              child: const Icon(Icons.two_wheeler_outlined),
            ),
            activeIcon: const Icon(Icons.two_wheeler),
            label: 'Entregas',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Historial',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Mi Perfil',
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// DRIVER AVAILABLE ORDERS SCREEN
// ------------------------------------------
