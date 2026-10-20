import "package:flutter/material.dart";
import "package:peru_dash_app/features/driver/screens/available_orders_screen.dart";
import "package:peru_dash_app/features/driver/screens/delivery_history_screen.dart";
import "package:peru_dash_app/features/driver/screens/driver_profile_screen.dart";
import "package:peru_dash_app/main_customer.dart";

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

  // Active delivery state for live demonstration
  Map<String, dynamic>? _activeDelivery;

  final List<Map<String, dynamic>> _availableOrdersPool = [
    {
      'id': '#PD-5120',
      'store': 'Bembos Express',
      'storeAddress': 'Av. Las Begonias 415, San Isidro',
      'customer': 'Andrea Torres',
      'customerAddress': 'Av. Pardo 620, Miraflores',
      'distance': '2.4 km',
      'fee': 12.00,
      'items': 'Combo La Clásica x2',
    },
    {
      'id': '#PD-5121',
      'store': 'Tambo+ Corpac',
      'storeAddress': 'Av. Guardia Civil 380, San Borja',
      'customer': 'Mateo Morales',
      'customerAddress': 'Jr. Dante 210, Surquillo',
      'distance': '1.6 km',
      'fee': 8.50,
      'items': 'Bebidas y snacks',
    },
    {
      'id': '#PD-5122',
      'store': 'Inkafarma San Borja',
      'storeAddress': 'Av. San Luis 1820',
      'customer': 'Lucía Vega',
      'customerAddress': 'Calle 28, San Borja',
      'distance': '3.1 km',
      'fee': 14.00,
      'items': 'Medicamentos de urgencia',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Default active delivery to show live route right away during demo
    _activeDelivery = {
      'id': '#PD-4092',
      'store': "Pollería Roky's",
      'storeAddress': 'Av. Rivera Navarrete 420, San Isidro',
      'customer': 'Omar Vásquez',
      'customerAddress': 'Av. Javier Prado Este 2450, San Borja',
      'distance': '2.8 km',
      'fee': 14.50,
      'step': 1, // 0: Dirigiéndose al local, 1: En local recogiendo, 2: En ruta al cliente
      'items': '2x 1/4 Pollo a la Brasa + 1x Jarra Chicha 1L',
    };
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _acceptOrder(Map<String, dynamic> order) {
    setState(() {
      _availableOrdersPool.removeWhere((o) => o['id'] == order['id']);
      _activeDelivery = {
        ...order,
        'step': 0,
      };
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ¡Aceptaste el pedido ${order['id']}! En camino al restaurante.'),
        backgroundColor: Colors.green[700],
      ),
    );
  }

  void _advanceDeliveryStep() {
    if (_activeDelivery == null) return;

    final currentStep = _activeDelivery!['step'] as int;
    if (currentStep < 2) {
      setState(() {
        _activeDelivery!['step'] = currentStep + 1;
      });
    } else {
      // Completed delivery!
      final earned = (_activeDelivery!['fee'] as num).toDouble();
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
              Text('Has completado la entrega de ${_activeDelivery!['id']}.', style: const TextStyle(color: Colors.white70)),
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
                  _activeDelivery = null;
                });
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
        onAdvanceStep: _advanceDeliveryStep,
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
            MaterialPageRoute(builder: (context) => const CustomerApp()),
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
                MaterialPageRoute(builder: (context) => const CustomerApp()),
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
