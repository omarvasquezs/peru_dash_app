import 'package:flutter/material.dart';
import 'package:peru_dash_app/models/demo_product.dart';
import 'package:peru_dash_app/services/api_service.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final originalPriceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCat = _categories.first;
    String selectedEmoji = _emojiOptions.first;
    bool isBestseller = false;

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

                    // Selector de Icono / Emoji
                    const Text('Icono representativo:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF64748B))),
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
                      initialValue: selectedCat,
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
                      activeThumbColor: Colors.orange,
                      onChanged: (val) => setModalState(() => isBestseller = val),
                    ),
                    const SizedBox(height: 18),

                    // Botón Guardar
                    ElevatedButton.icon(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final price = double.tryParse(priceCtrl.text.trim());
                        if (name.isEmpty || price == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Por favor ingresa un nombre y precio válido.')),
                          );
                          return;
                        }

                        final newId = "prod_${DateTime.now().millisecondsSinceEpoch}";
                        final newProduct = DemoProduct(
                          id: newId,
                          name: name,
                          description: descCtrl.text.trim(),
                          price: price,
                          originalPrice: double.tryParse(originalPriceCtrl.text.trim()),
                          category: selectedCat,
                          imageEmoji: selectedEmoji,
                          isBestseller: isBestseller,
                        );

                        if (widget.token != null && widget.token!.isNotEmpty) {
                          ApiService.publishProduct(
                            token: widget.token!,
                            name: name,
                            price: price,
                            originalPrice: double.tryParse(originalPriceCtrl.text.trim()),
                            category: selectedCat,
                            description: descCtrl.text.trim(),
                            imageEmoji: selectedEmoji,
                          );
                        }

                        setState(() {
                          _products.insert(0, newProduct);
                          _availabilityMap[newId] = true;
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestión de Menú y Catálogo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.orange, size: 28),
            tooltip: 'Nuevo Producto',
            onPressed: _openCreateProductDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner de métricas del comercio
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    label: 'Productos Activos',
                    value: '${_products.length}',
                    color: Colors.blue,
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Disponibles Hoy',
                    value: '${_availabilityMap.values.where((v) => v).length}',
                    color: Colors.green,
                    icon: Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Rating Comercio',
                    value: '4.85 ⭐',
                    color: Colors.amber,
                    icon: Icons.star_outline,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Buscador de productos del comercio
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

          // Lista de productos
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 54, color: Color(0xFF94A3B8)),
                        const SizedBox(height: 12),
                        const Text(
                          'No se encontraron productos coincidentes',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _openCreateProductDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Publicar Primer Producto'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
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
                            // Emoji / Imagen
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              alignment: Alignment.center,
                              child: Text(p.imageEmoji, style: const TextStyle(fontSize: 30)),
                            ),
                            const SizedBox(width: 14),

                            // Info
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
                                      if (p.isBestseller)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text('Top Ventas 🔥', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                  ),
                                  const SizedBox(height: 8),

                                  // Precio y Categoría
                                  Row(
                                    children: [
                                      Text(
                                        'S/ ${p.price.toStringAsFixed(2)}',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.orange),
                                      ),
                                      if (p.originalPrice != null) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          'S/ ${p.originalPrice!.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF94A3B8),
                                            decoration: TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                      const Spacer(),

                                      // Switch de Disponibilidad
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
                                              activeThumbColor: Colors.green,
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateProductDialog,
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Publicar Producto', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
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

