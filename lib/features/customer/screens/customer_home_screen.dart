import "package:flutter/material.dart";
import "package:peru_dash_app/services/customer_address_service.dart";
import "package:peru_dash_app/features/customer/screens/customer_addresses_screen.dart";
import "package:peru_dash_app/models/demo_product.dart";
import "package:peru_dash_app/models/demo_store.dart";
import "package:peru_dash_app/services/api_service.dart";

class CustomerHomeScreen extends StatefulWidget {
  final Function(DemoProduct) onAddToCart;
  final VoidCallback onOpenCart;
  final int cartItemCount;

  const CustomerHomeScreen({
    super.key,
    required this.onAddToCart,
    required this.onOpenCart,
    required this.cartItemCount,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _selectedCategory = 'Todos';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<DemoProduct> _apiProducts = [];
  List<DemoStore> _apiStores = [];
  bool _isLoadingApi = false;
  String _sortBy = 'relevance'; // 'relevance', 'price_asc', 'price_desc'

  final List<String> _categories = [
    'Todos',
    'Envíos',
    'Pollerías',
    'Hamburguesas',
    'Pizzas',
    'Chifa & Sushi',
    'Supermercado',
    'Farmacia',
    'Café & Postres',
  ];

  @override
  void initState() {
    super.initState();
    _fetchApiProducts();
    _fetchApiBusinesses();
  }

  Future<void> _fetchApiBusinesses() async {
    try {
      final res = await ApiService.getPublicBusinesses();
      if (!mounted) return;
      if (res['success'] == true && res['data'] is List) {
        final list = (res['data'] as List).whereType<Map>().map((b) {
          final rawProducts = b['products'] is List ? b['products'] as List : const [];
          final products = rawProducts
              .whereType<Map>()
              .map((p) => DemoProduct.fromJson(Map<String, dynamic>.from(p)))
              .toList();

          final type = (b['business_type'] ?? 'Restaurante').toString();
          String mappedCategory = type;
          final nameLower = (b['business_name'] ?? '').toString().toLowerCase();
          if (nameLower.contains('roky') || nameLower.contains('pollo')) {
            mappedCategory = 'Pollerías';
          } else if (nameLower.contains('bembos') || nameLower.contains('burger')) {
            mappedCategory = 'Hamburguesas';
          } else if (nameLower.contains('chifa') || nameLower.contains('sushi')) {
            mappedCategory = 'Chifa & Sushi';
          } else if (products.isNotEmpty) {
            mappedCategory = products.first.category;
          }

          return DemoStore(
            name: (b['business_name'] ?? 'Comercio Aliado').toString(),
            category: mappedCategory,
            rating: '${b['rating'] ?? 4.8} ⭐',
            deliveryTime: '25-35 min',
            deliveryFee: 3.50,
            emoji: mappedCategory == 'Pollerías'
                ? '🍗'
                : (mappedCategory == 'Hamburguesas'
                    ? '🍔'
                    : (mappedCategory == 'Chifa & Sushi' ? '🥢' : '🍽️')),
            logoUrl: b['logo_url']?.toString(),
            distance: (b['address_district'] ?? 'Lima').toString(),
            products: products,
          );
        }).where((s) => s.products.isNotEmpty).toList();

        if (list.isNotEmpty) {
          setState(() => _apiStores = list);
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchApiProducts() async {
    setState(() => _isLoadingApi = true);
    try {
      final res = await ApiService.searchProducts(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _selectedCategory != 'Todos' ? _selectedCategory : null,
        sortBy: _sortBy != 'relevance' ? _sortBy : null,
      );

      if (!mounted) return;

      if (res['success'] == true) {
        final dynamic rawList = res['data'] is Map<String, dynamic>
            ? (res['data']['products'] ?? res['data']['data'] ?? [])
            : (res['data'] is List ? res['data'] : []);

        if (rawList is List) {
          setState(() {
            _apiProducts = rawList
                .map((item) => DemoProduct.fromJson(item as Map<String, dynamic>))
                .toList();
            _isLoadingApi = false;
          });
          return;
        }
      }
      setState(() => _isLoadingApi = false);
    } catch (_) {
      if (mounted) setState(() => _isLoadingApi = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildServiceShortcut({
    required String label,
    required String emoji,
    required String category,
    bool isHighlighted = false,
  }) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = (_selectedCategory == category) ? 'Todos' : category;
          _searchQuery = '';
          _searchController.clear();
        });
        _fetchApiProducts();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 70,
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.orange
                    : (isHighlighted ? const Color(0xFFFEF3C7) : Colors.white),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? Colors.orange
                      : (isHighlighted ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0)),
                  width: isHighlighted || isSelected ? 1.5 : 1.0,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.orange : const Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filtrado en vivo por Categoría y Texto de Búsqueda (Tienda, Categoría o Producto)
    final sourceStores = _apiStores.isNotEmpty ? _apiStores : kDemoStores;
    final filteredStores = sourceStores.where((store) {
      final matchesCategory = _selectedCategory == 'Todos' || store.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (_searchQuery.isEmpty) return true;

      final q = _searchQuery.toLowerCase();
      final storeNameMatch = store.name.toLowerCase().contains(q);
      final categoryMatch = store.category.toLowerCase().contains(q);
      final productsMatch = store.products.any((p) =>
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q));

      return storeNameMatch || categoryMatch || productsMatch;
    }).map((store) {
      if (_searchQuery.isEmpty) return store;

      final q = _searchQuery.toLowerCase();
      final matchingProducts = store.name.toLowerCase().contains(q)
          ? store.products
          : store.products.where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q)).toList();

      return DemoStore(
        name: store.name,
        category: store.category,
        rating: store.rating,
        deliveryTime: store.deliveryTime,
        deliveryFee: store.deliveryFee,
        emoji: store.emoji,
        logoUrl: store.logoUrl,
        promoBadge: store.promoBadge,
        distance: store.distance,
        products: matchingProducts.isEmpty ? store.products : matchingProducts,
      );
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
      children: [
        // Location header interactivo conectado al servicio de direcciones
        ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: CustomerAddressService.activeAddressNotifier,
          builder: (context, activeAddr, _) {
            final street = activeAddr?['street'] ?? 'Toca para agregar dirección de entrega';
            final district = activeAddr?['district'] ?? 'Lima';
            final alias = activeAddr?['alias'] ?? 'Nueva dirección';

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CustomerAddressesScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on, color: Colors.orange, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                alias.isNotEmpty ? alias : 'Dirección de Entrega',
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Colors.orange),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            street,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFEDD5)),
                      ),
                      child: Text(
                        district,
                        style: const TextStyle(
                          color: Color(0xFFC2410C),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        // Search Bar interactiva moderna y limpia (estilo Rappi / DoorDash)
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _searchQuery.isNotEmpty ? Colors.orange : const Color(0xFFE2E8F0),
              width: _searchQuery.isNotEmpty ? 1.5 : 1.0,
            ),
          ),
          child: TextField(
            controller: _searchController,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
            onChanged: (val) {
              setState(() {
                _searchQuery = val.trim();
              });
              _fetchApiProducts();
            },
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B), size: 20),
              hintText: 'Buscar restaurantes, platos o tiendas...',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 18),
                      tooltip: 'Borrar búsqueda',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                        _fetchApiProducts();
                      },
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Servicios Rápidos estilo Rappi / PedidosYa
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildServiceShortcut(
                label: 'Envíos',
                emoji: '📦',
                category: 'Envíos',
                isHighlighted: true,
              ),
              _buildServiceShortcut(
                label: 'Pollerías',
                emoji: '🍗',
                category: 'Pollerías',
              ),
              _buildServiceShortcut(
                label: 'Turbo 10m',
                emoji: '⚡',
                category: 'Supermercado',
                isHighlighted: true,
              ),
              _buildServiceShortcut(
                label: 'Burgers',
                emoji: '🍔',
                category: 'Hamburguesas',
              ),
              _buildServiceShortcut(
                label: 'Pizzas',
                emoji: '🍕',
                category: 'Pizzas',
              ),
              _buildServiceShortcut(
                label: 'Chifa & Nikkei',
                emoji: '🥢',
                category: 'Chifa & Sushi',
              ),
              _buildServiceShortcut(
                label: 'Supermercado',
                emoji: '🛒',
                category: 'Supermercado',
              ),
              _buildServiceShortcut(
                label: 'Farmacia',
                emoji: '💊',
                category: 'Farmacia',
              ),
              _buildServiceShortcut(
                label: 'Café & Postres',
                emoji: '☕',
                category: 'Café & Postres',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Promo Banner estilo RappiPrime
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEA580C), Color(0xFFC2410C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('ANDAFAST PRO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '¡Envíos Gratis Ilimitados!',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text('En pedidos desde S/ 25 en restaurantes aliados', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              const Text('🛵💨', style: TextStyle(fontSize: 42)),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Categories Chips
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = _categories[idx];
              final isSelected = cat == _selectedCategory;
              return ChoiceChip(
                label: Text(cat),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedCategory = cat);
                    _fetchApiProducts();
                  }
                },
                selectedColor: Colors.orange,
                backgroundColor: Colors.white,
                side: BorderSide(color: isSelected ? Colors.orange : const Color(0xFFCBD5E1)),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Sort Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Icon(Icons.sort, size: 16, color: Color(0xFF64748B)),
              const SizedBox(width: 6),
              const Text('Ordenar:', style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              _buildSortChip('⚡ Relevancia', 'relevance'),
              const SizedBox(width: 6),
              _buildSortChip('💵 Menor S/', 'price_asc'),
              const SizedBox(width: 6),
              _buildSortChip('💎 Mayor S/', 'price_desc'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Sección de productos sincronizados de la Base de Datos / Proveedores
        _buildApiProductsSection(),

        // Stores Section Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _searchQuery.isNotEmpty
                  ? 'Resultados para "$_searchQuery" (${filteredStores.length})'
                  : (_selectedCategory == 'Todos'
                      ? 'Locales y Marcas Destacadas (${filteredStores.length})'
                      : '$_selectedCategory (${filteredStores.length})'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            if (_searchQuery.isNotEmpty || _selectedCategory != 'Todos' || _sortBy != 'relevance')
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _selectedCategory = 'Todos';
                    _sortBy = 'relevance';
                  });
                  _fetchApiProducts();
                },
                child: const Text('Limpiar filtros', style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Store Cards or Empty State
        if (filteredStores.isEmpty)
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 20),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.search_off, size: 40, color: Colors.orange),
                ),
                const SizedBox(height: 16),
                Text(
                  'No encontramos resultados para "$_searchQuery"',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Prueba buscando "pollo", "hamburguesa", "pizza", "chifa", "frappuccino" o "cerveza".',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedCategory = 'Todos';
                    });
                  },
                  icon: const Icon(Icons.refresh, size: 18, color: Colors.orange),
                  label: const Text('Ver todo el catálogo', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredStores.map((store) => _buildStoreCard(store)),
      ],
    );
  }

  Widget _buildStoreCard(DemoStore store) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store Header
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: (store.logoUrl != null && store.logoUrl!.isNotEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Image.network(
                            store.logoUrl!,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(store.emoji, style: const TextStyle(fontSize: 28)),
                          ),
                        )
                      : Text(store.emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              store.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (store.promoBadge.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFF59E0B)),
                              ),
                              child: Text(
                                store.promoBadge,
                                style: const TextStyle(color: Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.w900),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(store.rating, style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Text('• ${store.deliveryTime}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          const SizedBox(width: 8),
                          Text('• ${store.distance}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        store.deliveryFee == 0 ? '🛵 Envío Gratis con Andafast' : 'Costo de envío: S/ ${store.deliveryFee.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: store.deliveryFee == 0 ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                          fontWeight: store.deliveryFee == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 1),

          // Dishes / Products horizontal list
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: store.products.map((product) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: Image.network(
                                  product.imageUrl!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Text(product.imageEmoji, style: const TextStyle(fontSize: 22)),
                                ),
                              )
                            : Text(product.imageEmoji, style: const TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    product.name,
                                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 13.5),
                                  ),
                                ),
                                if (product.isBestseller) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEDD5),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('🔥 Top', style: TextStyle(color: Color(0xFFEA580C), fontSize: 9.5, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              product.description,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.2),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  'S/ ${product.price.toStringAsFixed(2)}',
                                  style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 14),
                                ),
                                if (product.originalPrice != null) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    'S/ ${product.originalPrice!.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 11.5,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => widget.onAddToCart(product),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: const Size(36, 32),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: const Text('+', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label, String sortValue) {
    final isSelected = _sortBy == sortValue;
    return GestureDetector(
      onTap: () {
        setState(() {
          _sortBy = sortValue;
        });
        _fetchApiProducts();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.orange : const Color(0xFFCBD5E1),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.orange : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildApiProductsSection() {
    if (_apiProducts.isEmpty && !_isLoadingApi) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF7ED),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.restaurant_menu, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Menú en BD (${_apiProducts.length} platos)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF16A34A)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.fiber_manual_record, color: Color(0xFF16A34A), size: 8),
                      SizedBox(width: 4),
                      Text('EN VIVO API', style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoadingApi)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: _apiProducts.map((product) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: Image.network(
                                    product.imageUrl!,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Text(product.imageEmoji, style: const TextStyle(fontSize: 24)),
                                  ),
                                )
                              : Text(product.imageEmoji, style: const TextStyle(fontSize: 24)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      product.name,
                                      style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 13.5),
                                    ),
                                  ),
                                  if (product.isBestseller) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFEDD5),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('🔥 Top', style: TextStyle(color: Color(0xFFEA580C), fontSize: 9.5, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                product.description,
                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.2),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'S/ ${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 14),
                                  ),
                                  if (product.originalPrice != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      'S/ ${product.originalPrice!.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11.5,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => widget.onAddToCart(product),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: const Size(36, 32),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: const Text('+', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// CUSTOMER ORDERS SCREEN (Live Step Tracking)
// ------------------------------------------
