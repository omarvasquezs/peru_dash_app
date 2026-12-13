import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peru_dash_app/models/demo_product.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/services/session_service.dart';
import 'package:peru_dash_app/services/shared_order_sync_service.dart';

class VendorProductsScreen extends StatefulWidget {
  final String businessName;
  final String? token;

  const VendorProductsScreen({
    super.key,
    this.businessName = "Pollería Roky's - Local San Borja",
    this.token,
  });

  @override
  State<VendorProductsScreen> createState() => _VendorProductsScreenState();
}

class _VendorProductsScreenState extends State<VendorProductsScreen> {
  final List<DemoProduct> _products = [
    const DemoProduct(
      id: "p1",
      name: "1/4 Pollo a la Brasa con Papas",
      description: "Papas fritas crocantes, ensalada fresca y cremas tradicionales.",
      price: 24.90,
      originalPrice: 28.00,
      imageEmoji: "🍗",
      category: "Pollerías",
      isBestseller: true,
    ),
    const DemoProduct(
      id: "p2",
      name: "1/2 Pollo a la Brasa + Papas",
      description: "Porción generosa con papas familiares y ají pollero.",
      price: 45.90,
      originalPrice: 52.00,
      imageEmoji: "🍗",
      category: "Pollerías",
      isBestseller: true,
    ),
    const DemoProduct(
      id: "p3",
      name: "1 Pollo Entero Familiar + Gaseosa 1.5L",
      description: "Pollo entero dorado a la leña con Inca Kola de 1.5L.",
      price: 79.90,
      originalPrice: 89.00,
      imageEmoji: "👑",
      category: "Pollerías",
      isBestseller: true,
    ),
    const DemoProduct(
      id: "p4",
      name: "Jarra Chicha Morada Casera 1L",
      description: "Chicha natural de maíz morado con fruta fresca y limón.",
      price: 8.50,
      imageEmoji: "🥤",
      category: "Bebidas",
      isBestseller: false,
    ),
  ];

  final Map<String, bool> _availabilityMap = {
    "p1": true,
    "p2": true,
    "p3": true,
    "p4": true,
  };

  String _searchFilter = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Pollerías',
    'Hamburguesas',
    'Pizzas',
    'Chifa & Sushi',
    'Bebidas',
    'Postres & Dulces',
    'Entradas & Piques',
  ];

  final List<String> _emojiOptions = ['🍗', '🍔', '🍕', '🍚', '🥟', '🥤', '🍟', '🍰', '🍣', '🥩'];

  int _selectedTabIndex = 0; // 0: Pedidos, 1: Productos/Precios, 2: Horarios
  bool _isStoreOpen = true;
  String _prepTime = '20 - 30 min';
  final Map<String, Map<String, dynamic>> _storeSchedule = {
    'Lunes a Jueves': {'open': '11:30 AM', 'close': '10:30 PM', 'active': true},
    'Viernes y Sábados': {'open': '11:30 AM', 'close': '11:45 PM', 'active': true},
    'Domingos y Feriados': {'open': '12:00 PM', 'close': '10:00 PM', 'active': true},
  };

  String? _businessLogoUrl;
  bool _isUploadingLogo = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    SharedOrderSyncService.instance.storeOrdersNotifier.addListener(_onStoreOrdersChanged);
    SharedOrderSyncService.instance.activeOrderNotifier.addListener(_onStoreOrdersChanged);
    _loadVendorData();
  }

  Future<String?> _resolveToken() async {
    if (widget.token != null && widget.token!.isNotEmpty) return widget.token;
    return SessionService.getToken();
  }

  Future<void> _loadVendorData() async {
    final token = await _resolveToken();
    if (token == null || token.isEmpty) return;

    final profileRes = await ApiService.getBusinessProfile(token);
    if (mounted && profileRes['success'] == true && profileRes['data'] is Map) {
      final userData = profileRes['data'] as Map;
      final biz = userData['business'] is Map ? userData['business'] as Map : null;
      if (biz != null && biz['logo_url'] != null) {
        setState(() => _businessLogoUrl = biz['logo_url'].toString());
      }
    }

    final prodRes = await ApiService.getBusinessProducts(token);
    if (mounted && prodRes['success'] == true && prodRes['data'] is List) {
      final list = (prodRes['data'] as List)
          .whereType<Map>()
          .map((e) => DemoProduct.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (list.isNotEmpty) {
        setState(() {
          _products
            ..clear()
            ..addAll(list);
          for (final p in list) {
            _availabilityMap[p.id] = true;
          }
        });
      }
    }
  }

  Future<void> _pickAndUploadBusinessLogo() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (picked == null) return;
    final token = await _resolveToken();
    if (token == null || token.isEmpty) return;

    setState(() => _isUploadingLogo = true);
    final bytes = await picked.readAsBytes();
    final res = await ApiService.uploadBusinessLogo(
      token: token,
      bytes: bytes,
      filename: picked.name,
    );
    if (!mounted) return;
    setState(() => _isUploadingLogo = false);

    if (res['success'] == true && res['data'] is Map) {
      setState(() {
        _businessLogoUrl = res['data']['logo_url']?.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logo del restaurante actualizado'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'Error al subir logo'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _pickAndUploadProductImage(int index, DemoProduct product) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 85);
    if (picked == null) return;
    final token = await _resolveToken();
    if (token == null || token.isEmpty) return;

    final bytes = await picked.readAsBytes();
    final res = await ApiService.uploadProductImage(
      token: token,
      productId: product.id,
      bytes: bytes,
      filename: picked.name,
    );
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final updated = DemoProduct.fromJson(Map<String, dynamic>.from(res['data'] as Map));
      setState(() {
        _products[index] = updated;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto del plato actualizada'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'No se pudo subir la foto'), backgroundColor: Colors.red),
      );
    }
  }

  void _onStoreOrdersChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    SharedOrderSyncService.instance.storeOrdersNotifier.removeListener(_onStoreOrdersChanged);
    SharedOrderSyncService.instance.activeOrderNotifier.removeListener(_onStoreOrdersChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _openEditPriceDialog(int index, DemoProduct product) {
    final priceCtrl = TextEditingController(text: product.price.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('Editar Precio: ${product.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Nuevo Precio (S/)',
            prefixText: 'S/ ',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            onPressed: () {
              final newPrice = double.tryParse(priceCtrl.text.trim());
              if (newPrice != null && newPrice > 0) {
                setState(() {
                  _products[index] = DemoProduct(
                    id: product.id,
                    name: product.name,
                    description: product.description,
                    price: newPrice,
                    originalPrice: product.originalPrice,
                    imageEmoji: product.imageEmoji,
                    category: product.category,
                    isBestseller: product.isBestseller,
                  );
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('✅ Precio actualizado a S/ ${newPrice.toStringAsFixed(2)}'), backgroundColor: Colors.green[700]),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _openCreateProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final originalPriceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCat = _categories.first;
    String selectedEmoji = _emojiOptions.first;
    bool isBestseller = false;
    Uint8List? selectedImageBytes;
    String? selectedImageName;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Publicar Nuevo Plato / Producto',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 10),

                    // Foto real del plato (opcional)
                    const Text('Foto real del plato:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF64748B))),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 85);
                        if (picked != null) {
                          final bytes = await picked.readAsBytes();
                          setModalState(() {
                            selectedImageBytes = bytes;
                            selectedImageName = picked.name;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 110,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: selectedImageBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: Image.memory(selectedImageBytes!, fit: BoxFit.cover, width: double.infinity),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, color: Colors.orange, size: 28),
                                  SizedBox(height: 6),
                                  Text('Toca para subir foto del plato', style: TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Selector de Icono / Emoji (respaldo)
                    const Text('Icono de respaldo:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF64748B))),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _emojiOptions.length,
                        separatorBuilder: (_, index) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final em = _emojiOptions[i];
                          final isSel = em == selectedEmoji;
                          return InkWell(
                            onTap: () => setModalState(() => selectedEmoji = em),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isSel ? Colors.orange.withValues(alpha: 0.15) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: isSel ? Colors.orange : const Color(0xFFE2E8F0), width: isSel ? 2 : 1),
                              ),
                              alignment: Alignment.center,
                              child: Text(em, style: const TextStyle(fontSize: 22)),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Nombre
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Plato o Producto *',
                        hintText: 'Ej. Mostrito Broaster Especial',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.fastfood, color: Colors.orange),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Categoría
                    DropdownButtonFormField<String>(
                      value: selectedCat,
                      decoration: const InputDecoration(
                        labelText: 'Categoría en el Menú *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category, color: Colors.orange),
                      ),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedCat = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Precios
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Precio de Venta (S/) *',
                              hintText: '24.90',
                              border: OutlineInputBorder(),
                              prefixText: 'S/ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: originalPriceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Precio Anterior (Oferta)',
                              hintText: '29.00',
                              border: OutlineInputBorder(),
                              prefixText: 'S/ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Descripción
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción de ingredientes y guarniciones',
                        hintText: 'Ej. Incluye papas nativas fritas, tártara y ensalada fresca.',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Bestseller switch
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Destacar como "Más Vendido"', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Aparecerá en la parte superior del catálogo del cliente', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      value: isBestseller,
                      activeColor: Colors.orange,
                      onChanged: (val) => setModalState(() => isBestseller = val),
                    ),
                    const SizedBox(height: 18),

                    // Botón Guardar
                    ElevatedButton.icon(
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        final price = double.tryParse(priceCtrl.text.trim());
                        if (name.isEmpty || price == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Por favor ingresa un nombre y precio válido.')),
                          );
                          return;
                        }

                        final token = await _resolveToken();
                        DemoProduct created = DemoProduct(
                          id: "prod_${DateTime.now().millisecondsSinceEpoch}",
                          name: name,
                          description: descCtrl.text.trim(),
                          price: price,
                          originalPrice: double.tryParse(originalPriceCtrl.text.trim()),
                          category: selectedCat,
                          imageEmoji: selectedEmoji,
                          isBestseller: isBestseller,
                        );

                        if (token != null && token.isNotEmpty) {
                          final res = await ApiService.publishProduct(
                            token: token,
                            name: name,
                            price: price,
                            originalPrice: double.tryParse(originalPriceCtrl.text.trim()),
                            category: selectedCat,
                            description: descCtrl.text.trim(),
                            imageEmoji: selectedEmoji,
                            imageBytes: selectedImageBytes,
                            imageFilename: selectedImageName,
                          );
                          if (res['success'] == true && res['data'] is Map) {
                            created = DemoProduct.fromJson(Map<String, dynamic>.from(res['data'] as Map));
                          }
                        }

                        if (!context.mounted) return;
                        setState(() {
                          _products.insert(0, created);
                          _availabilityMap[created.id] = true;
                        });

                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡"$name" publicado exitosamente en tu catálogo!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Publicar Producto en Menú'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _products.where((p) {
      if (_searchFilter.isEmpty) return true;
      return p.name.toLowerCase().contains(_searchFilter.toLowerCase()) ||
          p.category.toLowerCase().contains(_searchFilter.toLowerCase());
    }).toList();

    final storeOrders = SharedOrderSyncService.instance.storeOrdersNotifier.value;
    final pendingCount = storeOrders.where((o) => o['status'] == 'pending').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Panel / App del Comercio 🏪',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            Text(
              widget.businessName,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _isStoreOpen ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _isStoreOpen ? const Color(0xFF22C55E) : const Color(0xFFEF4444)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: _isStoreOpen ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                const SizedBox(width: 5),
                Text(
                  _isStoreOpen ? 'ABIERTO' : 'CERRADO',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _isStoreOpen ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.orange, size: 26),
            tooltip: 'Nuevo Producto',
            onPressed: _openCreateProductDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner de métricas del comercio
          Container(
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    label: 'Pedidos Hoy',
                    value: '${storeOrders.length}',
                    color: Colors.orange,
                    icon: Icons.receipt_long,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Productos Activos',
                    value: '${_products.length}',
                    color: Colors.blue,
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Prep. Estimada',
                    value: _prepTime,
                    color: Colors.green,
                    icon: Icons.schedule,
                  ),
                ),
              ],
            ),
          ),
          // Selector de las 3 secciones del Comercio
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildSectionTab(
                    index: 0,
                    title: 'Pedidos ($pendingCount)',
                    icon: Icons.notifications_active_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSectionTab(
                    index: 1,
                    title: 'Productos',
                    icon: Icons.restaurant_menu,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSectionTab(
                    index: 2,
                    title: 'Horarios',
                    icon: Icons.access_time,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          Expanded(
            child: _selectedTabIndex == 0
                ? _buildStoreOrdersTab(storeOrders)
                : (_selectedTabIndex == 1
                    ? _buildProductsCatalogTab(filtered)
                    : _buildStoreScheduleTab()),
          ),
        ],
      ),
      floatingActionButton: _selectedTabIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _openCreateProductDialog,
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Publicar Producto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildSectionTab({required int index, required String title, required IconData icon}) {
    final isSelected = _selectedTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedTabIndex = index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: isSelected ? Colors.white : const Color(0xFF475569)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreOrdersTab(List<Map<String, dynamic>> orders) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pedidos Recibidos en Tienda',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            TextButton.icon(
              onPressed: () {
                SharedOrderSyncService.instance.reloadStoreOrders();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('🔄 Pedidos del comercio actualizados.'), duration: Duration(seconds: 1)),
                );
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Recargar', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...orders.map((order) {
          final status = order['status'] as String;
          Color badgeColor;
          String badgeText;
          if (status == 'pending') {
            badgeColor = Colors.orange;
            badgeText = 'NUEVO • POR ACEPTAR';
          } else if (status == 'preparing') {
            badgeColor = const Color(0xFF2563EB);
            badgeText = 'EN COCINA / PREPARACIÓN';
          } else if (status == 'ready') {
            badgeColor = const Color(0xFF16A34A);
            badgeText = 'LISTO PARA RECOGER ✅';
          } else {
            badgeColor = const Color(0xFFDC2626);
            badgeText = 'RECHAZADO';
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: status == 'pending' ? Colors.orange : const Color(0xFFE2E8F0),
                width: status == 'pending' ? 1.5 : 1.0,
              ),
              boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pedido ${order['id']}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Cliente: ${order['customer']} • ${order['timeAgo']}',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Detalle: ${order['items']}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Repartidor: ${order['driver']}',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                      ),
                    ),
                    Text(
                      'Total: S/ ${(order['total'] as num).toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF16A34A)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (status == 'pending')
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            SharedOrderSyncService.instance.rejectOrderAsStore(order['id'] as String);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('❌ Pedido ${order['id']} rechazado por el comercio.'),
                                backgroundColor: Colors.red[700],
                              ),
                            );
                          },
                          icon: const Icon(Icons.close, size: 15, color: Color(0xFFDC2626)),
                          label: const Text('Rechazar', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            SharedOrderSyncService.instance.acceptOrderAsStore(order['id'] as String);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('🍳 Pedido ${order['id']} aceptado. En preparación.'),
                                backgroundColor: Colors.blue[700],
                              ),
                            );
                          },
                          icon: const Icon(Icons.check, size: 16),
                          label: const Text('Aceptar Pedido'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                else if (status == 'preparing')
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        SharedOrderSyncService.instance.markOrderReadyAsStore(order['id'] as String);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✅ ¡Pedido ${order['id']} marcado LISTO! El repartidor ya puede recogerlo.'),
                            backgroundColor: Colors.green[700],
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Indicar que el Pedido está LISTO para recoger ✅'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  )
                else if (status == 'ready')
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.delivery_dining, color: Color(0xFF15803D), size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pedido listo en mostrador • Sincronizado con App Repartidor y Cliente',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildProductsCatalogTab(List<DemoProduct> filtered) {
    return Column(
      children: [
        // Tarjeta de Logo del Restaurante / Empresa
        Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: _businessLogoUrl != null && _businessLogoUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Image.network(
                          _businessLogoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.storefront, color: Colors.orange, size: 28),
                        ),
                      )
                    : const Icon(Icons.storefront, color: Colors.orange, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.businessName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                    const Text('Logo visible para clientes', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _isUploadingLogo ? null : _pickAndUploadBusinessLogo,
                icon: _isUploadingLogo
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.photo_camera, size: 16),
                label: Text(_businessLogoUrl != null ? 'Cambiar Logo' : 'Subir Logo', style: const TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchFilter = val),
            decoration: InputDecoration(
              hintText: 'Buscar en mi lista de platos o productos...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
              suffixIcon: _searchFilter.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchFilter = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final p = filtered[index];
              final isAvailable = _availabilityMap[p.id] ?? true;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => _pickAndUploadProductImage(_products.indexOf(p), p),
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            alignment: Alignment.center,
                            child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(11),
                                    child: Image.network(
                                      p.imageUrl!,
                                      width: 62,
                                      height: 62,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Text(p.imageEmoji, style: const TextStyle(fontSize: 30)),
                                    ),
                                  )
                                : Text(p.imageEmoji, style: const TextStyle(fontSize: 30)),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, size: 11, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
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
                                  p.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: isAvailable ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                                    decoration: isAvailable ? null : TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF6366F1)),
                                tooltip: 'Editar precio',
                                onPressed: () => _openEditPriceDialog(_products.indexOf(p), p),
                              ),
                            ],
                          ),
                          Text(
                            p.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              InkWell(
                                onTap: () => _openEditPriceDialog(_products.indexOf(p), p),
                                child: Row(
                                  children: [
                                    Text(
                                      'S/ ${p.price.toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.orange),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.edit, size: 12, color: Colors.orange),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Text(
                                    isAvailable ? 'Disponible' : 'Agotado',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isAvailable ? Colors.green : Colors.red,
                                    ),
                                  ),
                                  Transform.scale(
                                    scale: 0.8,
                                    child: Switch(
                                      value: isAvailable,
                                      activeColor: Colors.green,
                                      onChanged: (val) {
                                        setState(() {
                                          _availabilityMap[p.id] = val;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStoreScheduleTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estado del Comercio en la App', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('Recibir pedidos de clientes ahora mismo', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                  Switch(
                    value: _isStoreOpen,
                    activeColor: const Color(0xFF16A34A),
                    onChanged: (val) => setState(() => _isStoreOpen = val),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Text('Tiempo Estimado de Preparación:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['15 - 20 min', '20 - 30 min', '30 - 45 min'].map((time) {
                  final selected = _prepTime == time;
                  return ChoiceChip(
                    label: Text(time),
                    selected: selected,
                    selectedColor: Colors.orange.withValues(alpha: 0.2),
                    onSelected: (_) => setState(() => _prepTime = time),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Horarios de Atención del Comercio',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 10),
        ..._storeSchedule.entries.map((entry) {
          final dayGroup = entry.key;
          final data = entry.value;
          final isActive = data['active'] as bool;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dayGroup, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(
                      isActive ? '🕒 ${data['open']} - ${data['close']}' : 'Cerrado',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isActive ? const Color(0xFF16A34A) : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: isActive,
                  activeColor: const Color(0xFF6366F1),
                  onChanged: (val) => setState(() => data['active'] = val),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Horarios y configuración del comercio guardados exitosamente.'),
                backgroundColor: Colors.green,
              ),
            );
          },
          icon: const Icon(Icons.save_outlined),
          label: const Text('Guardar Horarios de Atención'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

