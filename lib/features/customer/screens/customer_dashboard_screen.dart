import "dart:async";
import "package:flutter/material.dart";
import "package:peru_dash_app/services/api_service.dart";
import "package:peru_dash_app/services/customer_address_service.dart";
import "package:peru_dash_app/services/shared_order_sync_service.dart";
import "package:peru_dash_app/features/customer/screens/customer_home_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_orders_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_profile_screen.dart";
import "package:peru_dash_app/features/customer/widgets/payment_gateway_sheet.dart";
import "package:peru_dash_app/models/active_order.dart";
import "package:peru_dash_app/models/demo_product.dart";
import "package:peru_dash_app/services/session_service.dart";
import "package:peru_dash_app/main_customer.dart";

class CustomerDashboardScreen extends StatefulWidget {
  final String customerName;
  const CustomerDashboardScreen({super.key, required this.customerName});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  int _selectedIndex = 0; // Default to 'Inicio' (Catalogo de restaurantes)

  // Cart state: Map of ProductId -> {product: DemoProduct, qty: int}
  final Map<String, Map<String, dynamic>> _cart = {};
  List<ActiveOrder> _pastOrders = [];
  Timer? _orderPollTimer;

  ActiveOrder? get _currentActiveOrder => SharedOrderSyncService.instance.currentOrder;

  @override
  void initState() {
    super.initState();
    SharedOrderSyncService.instance.activeOrderNotifier.addListener(_syncSharedOrder);
    _loadCustomerOrders();
    CustomerAddressService.loadFromBackend();
    _orderPollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted && _currentActiveOrder != null && _currentActiveOrder!.statusStep < 4) {
        _refreshActiveOrderTracking();
      }
    });
  }

  @override
  void dispose() {
    _orderPollTimer?.cancel();
    SharedOrderSyncService.instance.activeOrderNotifier.removeListener(_syncSharedOrder);
    super.dispose();
  }

  Future<void> _loadCustomerOrders() async {
    final token = await SessionService.getToken();
    if (token == null || token.isEmpty) return;

    final res = await ApiService.getMyOrders(token);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is List) {
      final orders = (res['data'] as List)
          .whereType<Map>()
          .map((e) => ActiveOrder.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final active = orders.where((o) => o.status != 'delivered' && o.statusStep < 4).toList();
      final past = orders.where((o) => o.status == 'delivered' || o.statusStep >= 4).toList();

      setState(() {
        _pastOrders = past;
      });

      if (active.isNotEmpty) {
        SharedOrderSyncService.instance.activeOrderNotifier.value = active.first;
      }
    }
  }

  Future<void> _refreshActiveOrderTracking() async {
    final active = _currentActiveOrder;
    if (active?.backendId == null) {
      await _loadCustomerOrders();
      return;
    }
    final res = await ApiService.getOrderTracking(active!.backendId);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final updated = ActiveOrder.fromJson(Map<String, dynamic>.from(res['data'] as Map));
      SharedOrderSyncService.instance.activeOrderNotifier.value = updated;
      if (updated.status == 'delivered' || updated.statusStep >= 4) {
        await _loadCustomerOrders();
      }
    }
  }

  void _syncSharedOrder() {
    if (mounted) {
      setState(() {});
    }
  }

  void _addToCart(DemoProduct product) {
    setState(() {
      if (_cart.containsKey(product.id)) {
        _cart[product.id]!['qty'] = (_cart[product.id]!['qty'] as int) + 1;
      } else {
        _cart[product.id] = {
          'product': product,
          'qty': 1,
        };
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Agregado: ${product.name} al carrito'),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.orange[800],
      ),
    );
  }

  void _removeFromCart(String productId) {
    setState(() {
      if (_cart.containsKey(productId)) {
        final currentQty = _cart[productId]!['qty'] as int;
        if (currentQty > 1) {
          _cart[productId]!['qty'] = currentQty - 1;
        } else {
          _cart.remove(productId);
        }
      }
    });
  }

  double get _cartTotal {
    double total = 0;
    _cart.forEach((_, item) {
      final p = item['product'] as DemoProduct;
      final q = item['qty'] as int;
      total += p.price * q;
    });
    return total;
  }

  int get _cartItemCount {
    int count = 0;
    _cart.forEach((_, item) {
      count += (item['qty'] as int);
    });
    return count;
  }

  void _openCartModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tu Carrito de Pedido',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFE2E8F0)),
                  if (_cart.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Text(
                          'El carrito está vacío.\n¡Agrega deliciosos platos de la lista!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF64748B)),
                        ),
                      ),
                    )
                  else ...[
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView(
                        shrinkWrap: true,
                        children: _cart.values.map((item) {
                          final prod = item['product'] as DemoProduct;
                          final qty = item['qty'] as int;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(prod.imageEmoji, style: const TextStyle(fontSize: 20)),
                            ),
                            title: Text(prod.name, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14, fontWeight: FontWeight.w600)),
                            subtitle: Text('S/ ${prod.price.toStringAsFixed(2)} c/u', style: const TextStyle(color: Colors.orange, fontSize: 12)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.orange, size: 20),
                                  onPressed: () {
                                    _removeFromCart(prod.id);
                                    setModalState(() {});
                                    setState(() {});
                                  },
                                ),
                                Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, color: Colors.orange, size: 20),
                                  onPressed: () {
                                    _addToCart(prod);
                                    setModalState(() {});
                                    setState(() {});
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(color: Color(0xFFE2E8F0)),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Costo de envío:', style: TextStyle(color: Color(0xFF64748B))),
                        Text('S/ 3.50', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total a pagar:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        Text(
                          'S/ ${(_cartTotal + 3.50).toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Entrega en: ${CustomerAddressService.activeAddressString}',
                              style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => PaymentGatewaySheet(
                            subtotal: _cartTotal,
                            deliveryFee: 3.50,
                            items: _cart.values.map((e) {
                              final p = e['product'] as DemoProduct;
                              return {
                                'name': p.name,
                                'qty': e['qty'],
                                'price': p.price,
                              };
                            }).toList(),
                            deliveryAddress: CustomerAddressService.activeAddressString,
                            onPaymentSuccess: (newOrder) {
                              SharedOrderSyncService.instance.clientCreateNewOrder(newOrder);
                              setState(() {
                                _cart.clear();
                                _selectedIndex = 1; // Switch to 'Mis Pedidos' (GPS tracking)
                              });
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.payment, color: Colors.white),
                      label: const Text('Proceder al Pago (Yape, Plin, Tarjeta, Efectivo)'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 1) {
      _loadCustomerOrders();
    }
  }

  Future<void> _logout(BuildContext context) async {
    await ApiService.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CustomerHomePage(title: 'Andafast Delivery')),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 26),
            const SizedBox(width: 8),
            const Text(
              'ANDAFAST',
              style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF64748B)),
            onPressed: () => _logout(context),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          CustomerHomeScreen(
            onAddToCart: _addToCart,
            onOpenCart: _openCartModal,
            cartItemCount: _cartItemCount,
          ),
          CustomerOrdersScreen(
            activeOrder: _currentActiveOrder,
            pastOrders: _pastOrders,
            onRefreshOrder: _refreshActiveOrderTracking,
            onGoToHome: () {
              setState(() {
                _selectedIndex = 0;
              });
            },
          ),
          CustomerProfileScreen(
            customerName: widget.customerName,
            onSwitchToDriver: () {},
          ),
        ],
      ),
      bottomSheet: (_cartItemCount > 0 && _selectedIndex == 0)
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
              ),
              child: ElevatedButton(
                onPressed: _openCartModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$_cartItemCount items',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                      ),
                    ),
                    const Text('Ver Carrito de Compras', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                    Text(
                      'S/ ${_cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.orange,
        unselectedItemColor: const Color(0xFF64748B),
        elevation: 10,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: _currentActiveOrder != null && _currentActiveOrder!.statusStep < 3,
              label: const Text('1'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            activeIcon: const Icon(Icons.receipt_long),
            label: 'Mis Pedidos',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// CUSTOMER HOME SCREEN (Interactive Stores)
// ------------------------------------------
