import "package:flutter/material.dart";
import "package:peru_dash_app/features/driver/screens/available_orders_screen.dart";
import "package:peru_dash_app/features/driver/screens/delivery_history_screen.dart";
import "package:peru_dash_app/features/driver/screens/driver_profile_screen.dart";
import "package:peru_dash_app/models/active_order.dart";
import "package:peru_dash_app/services/api_service.dart";
import "package:peru_dash_app/services/shared_order_sync_service.dart";
import "package:peru_dash_app/services/session_service.dart";
import "package:peru_dash_app/main_driver.dart";

class DriverDashboardScreen extends StatefulWidget {
  final String driverName;
  const DriverDashboardScreen({super.key, required this.driverName});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  int _selectedIndex = 0;
  bool _isOnline = true;
  double _todayEarnings = 0.0;
  int _completedDeliveries = 0;
  List<Map<String, dynamic>> _apiAvailableOrders = [];

  Map<String, dynamic>? get _activeDelivery => SharedOrderSyncService.instance.driverActiveDelivery;
  List<Map<String, dynamic>> get _availableOrdersPool => _apiAvailableOrders;

  @override
  void initState() {
    super.initState();
    SharedOrderSyncService.instance.activeOrderNotifier.addListener(_syncSharedOrder);
    _reloadAvailableOrders(showFeedback: false);
  }

  @override
  void dispose() {
    SharedOrderSyncService.instance.activeOrderNotifier.removeListener(_syncSharedOrder);
    super.dispose();
  }

  void _syncSharedOrder() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _reloadAvailableOrders({bool showFeedback = true}) async {
    final token = await SessionService.getToken();
    if (token != null && token.isNotEmpty) {
      final res = await ApiService.getDriverOrders(token);
      if (!mounted) return;
      if (res['success'] == true && res['data'] is Map) {
        final data = res['data'] as Map;
        final stats = data['stats'] is Map ? data['stats'] as Map : const {};
        final rawOrders = data['orders'] is List ? data['orders'] as List : const [];

        final parsedOrders = rawOrders.whereType<Map>().map((o) {
          final order = ActiveOrder.fromJson(Map<String, dynamic>.from(o));
          return {
            'backendId': order.backendId,
            'id': order.orderId,
            'store': order.storeName,
            'storeAddress': order.storeAddress,
            'customer': order.customerName,
            'customerAddress': order.deliveryAddress,
            'distance': 'En zona',
            'fee': order.deliveryFee,
            'items': order.itemsSummary,
            'rawOrder': order,
          };
        }).toList();

        setState(() {
          _todayEarnings = double.tryParse('${stats['today_earnings'] ?? 0}') ?? 0.0;
          _completedDeliveries = int.tryParse('${stats['completed_deliveries'] ?? 0}') ?? 0;
          final activeId = SharedOrderSyncService.instance.currentOrder?.orderId;
          _apiAvailableOrders = parsedOrders.where((o) => o['id'] != activeId).toList();
        });
      }
    }

    if (showFeedback && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔄 Pedidos disponibles actualizados desde el servidor.'),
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
    await ApiService.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DriverHomePage(title: 'Andafast Driver')),
      (route) => false,
    );
  }

  Future<void> _acceptOrder(Map<String, dynamic> order) async {
    final token = await SessionService.getToken();
    final backendId = order['backendId'];
    if (token != null && backendId != null) {
      await ApiService.acceptOrder(token, backendId);
    }

    if (order['rawOrder'] is ActiveOrder) {
      SharedOrderSyncService.instance.activeOrderNotifier.value = order['rawOrder'] as ActiveOrder;
      setState(() {
        _apiAvailableOrders.removeWhere((o) => o['id'] == order['id']);
      });
    } else {
      SharedOrderSyncService.instance.acceptOrderAsDriver(order);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ¡Aceptaste el pedido ${order['id']}! En camino a ${order['store']}.'),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  void _rejectOrder(Map<String, dynamic> order) {
    setState(() {
      _apiAvailableOrders.removeWhere((o) => o['id'] == order['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Pedido ${order['id']} ocultado de tu lista.'),
        backgroundColor: Colors.red[700],
      ),
    );
  }

  Future<void> _advanceDeliveryStep() async {
    if (_activeDelivery == null) return;

    final activeOrder = SharedOrderSyncService.instance.currentOrder;
    final currentStep = _activeDelivery!['step'] as int;
    final nextBackendStep = currentStep == 0 ? 2 : (currentStep == 1 ? 3 : 4);

    final token = await SessionService.getToken();
    if (token != null && activeOrder?.backendId != null) {
      await ApiService.updateDriverLocation(
        token: token,
        orderId: activeOrder!.backendId,
        latitude: -12.0950,
        longitude: -77.0200,
        statusStep: nextBackendStep,
        etaMinutes: nextBackendStep >= 4 ? 0 : 8,
      );
    }

    if (currentStep < 2) {
      SharedOrderSyncService.instance.driverAdvanceStep();
    } else {
      // Completed delivery!
      final earned = (_activeDelivery!['fee'] as num).toDouble();
      final orderId = _activeDelivery!['id'];

      SharedOrderSyncService.instance.driverAdvanceStep();
      if (!mounted) return;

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
        onSwitchToCustomer: () {},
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
