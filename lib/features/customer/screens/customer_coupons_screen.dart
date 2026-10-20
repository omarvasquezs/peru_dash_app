import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomerCouponsScreen extends StatefulWidget {
  const CustomerCouponsScreen({super.key});

  @override
  State<CustomerCouponsScreen> createState() => _CustomerCouponsScreenState();
}

class _CustomerCouponsScreenState extends State<CustomerCouponsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _codeController = TextEditingController();

  final List<Map<String, dynamic>> _activeCoupons = [
    {
      'code': 'ANDAFAST20',
      'title': '20% de Descuento en tu Primer Pedido',
      'discount': '20% OFF',
      'minAmount': 35.00,
      'maxDiscount': 20.00,
      'expiry': '31 Oct 2026',
      'description': 'Aplica para restaurantes seleccionados en Lima Metropolitana.',
      'tag': 'Bienvenida',
      'tagColor': 0xFFEA580C,
    },
    {
      'code': 'ENVIOGRATIS',
      'title': 'Delivery Gratis en Restaurantes y Farmacias',
      'discount': 'ENVÍO S/ 0',
      'minAmount': 40.00,
      'maxDiscount': 7.50,
      'expiry': '25 Oct 2026',
      'description': 'Válido para pedidos pagados con Yape, Plin o Tarjeta.',
      'tag': 'Envío Gratis',
      'tagColor': 0xFF16A34A,
    },
    {
      'code': 'CHIFALOVER',
      'title': 'S/ 15 de Descuento en Chifas y Comida Oriental',
      'discount': 'S/ 15 DTO',
      'minAmount': 50.00,
      'maxDiscount': 15.00,
      'expiry': '15 Nov 2026',
      'description': 'Aplica en locales Madam Tusan, Chifa Titanka y Chifa Express.',
      'tag': 'Especial',
      'tagColor': 0xFFDC2626,
    },
    {
      'code': 'BURGERWEEK',
      'title': '2x1 en Combos de Hamburguesas',
      'discount': '2x1 COMBO',
      'minAmount': 30.00,
      'maxDiscount': 25.00,
      'expiry': '30 Oct 2026',
      'description': 'Válido de jueves a domingo en Bembos, Juicy Lucy y Street Burger.',
      'tag': 'Fin de Semana',
      'tagColor': 0xFF7C3AED,
    },
  ];

  final List<Map<String, dynamic>> _usedCoupons = [
    {
      'code': 'CYBERPERU',
      'title': 'S/ 25 OFF Cyber Days',
      'discount': 'S/ 25 DTO',
      'usedDate': 'Utilizado el 12 Oct 2026',
      'store': "Pollería Roky's",
    },
    {
      'code': 'BIENVENIDO10',
      'title': 'S/ 10 de Descuento Registro',
      'discount': 'S/ 10 DTO',
      'usedDate': 'Utilizado el 05 Oct 2026',
      'store': 'Bembos Miraflores',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _redeemCoupon() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un código de cupón válido'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check if already active
    final alreadyActive = _activeCoupons.any((c) => c['code'] == code);
    if (alreadyActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El cupón "$code" ya está en tu lista de cupones activos'),
          backgroundColor: Colors.blueGrey,
        ),
      );
      return;
    }

    // Check if already used
    final alreadyUsed = _usedCoupons.any((c) => c['code'] == code);
    if (alreadyUsed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El cupón "$code" ya fue canjeado anteriormente'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // Dynamic valid coupon codes
    Map<String, dynamic>? newCoupon;
    if (code == 'FESTIPERU' || code == 'VERANO2026' || code == 'ANDAPROMO') {
      newCoupon = {
        'code': code,
        'title': 'S/ 20 de Descuento Especial Promocional',
        'discount': 'S/ 20 DTO',
        'minAmount': 45.00,
        'maxDiscount': 20.00,
        'expiry': '30 Nov 2026',
        'description': 'Cupón especial activado por campaña exclusiva Andafast.',
        'tag': 'Promocional',
        'tagColor': 0xFF2563EB,
      };
    } else {
      // Default auto-generated promo code for test flexibility
      newCoupon = {
        'code': code,
        'title': 'Cupón Promocional $code Activado',
        'discount': '15% DTO',
        'minAmount': 35.00,
        'maxDiscount': 15.00,
        'expiry': '30 Nov 2026',
        'description': 'Aplica a todas las órdenes en restaurantes participantes.',
        'tag': 'Canjeado',
        'tagColor': 0xFF16A34A,
      };
    }

    setState(() {
      _activeCoupons.insert(0, newCoupon!);
      _codeController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 ¡Cupón "$code" canjeado exitosamente! Ya está listo para usarse.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _copyToClipboard(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('¡Cupón "$code" copiado al portapapeles!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showCouponDetails(Map<String, dynamic> coupon) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(coupon['tagColor'] as int).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    coupon['tag'] as String,
                    style: TextStyle(
                      color: Color(coupon['tagColor'] as int),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              coupon['title'] as String,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 12),
            Text(
              coupon['description'] as String,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow('Código', coupon['code'] as String),
            _buildDetailRow('Descuento', coupon['discount'] as String),
            _buildDetailRow('Consumo Mínimo', 'S/ ${(coupon['minAmount'] as double).toStringAsFixed(2)}'),
            _buildDetailRow('Tope Máximo', 'S/ ${(coupon['maxDiscount'] as double).toStringAsFixed(2)}'),
            _buildDetailRow('Vigencia hasta', coupon['expiry'] as String),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copiar Código y Usar en Mi Pedido'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _copyToClipboard(coupon['code'] as String);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Cupones y Promociones', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.orange,
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: Colors.orange,
          indicatorWeight: 3,
          tabs: [
            Tab(text: 'Disponibles (${_activeCoupons.length})'),
            Tab(text: 'Historial (${_usedCoupons.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Input para canjear nuevo cupón
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Ingresa código de cupón (ej: FESTIPERU)',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.confirmation_number_outlined, color: Colors.orange),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.orange, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _redeemCoupon,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Canjear', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // Contenido de las Tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: Cupones Activos
                _buildActiveCouponsList(),

                // TAB 2: Historial / Canjeados
                _buildUsedCouponsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCouponsList() {
    if (_activeCoupons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer_outlined, size: 64, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Text('No tienes cupones disponibles', style: TextStyle(color: Color(0xFF64748B), fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _activeCoupons.length,
      itemBuilder: (context, index) {
        final coupon = _activeCoupons[index];
        final tagColor = Color(coupon['tagColor'] as int);

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Parte superior con badge de descuento
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.stars, color: tagColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          coupon['discount'] as String,
                          style: TextStyle(
                            color: tagColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: tagColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        coupon['tag'] as String,
                        style: TextStyle(color: tagColor, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              // Cuerpo con información del cupón
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coupon['title'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      coupon['description'] as String,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 12),

                    // Código de Cupón con botón de copiar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.vpn_key_outlined, size: 16, color: Colors.orange),
                              const SizedBox(width: 8),
                              Text(
                                coupon['code'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.2,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () => _copyToClipboard(coupon['code'] as String),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.copy, size: 14, color: Colors.orange),
                                  SizedBox(width: 4),
                                  Text(
                                    'Copiar',
                                    style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Detalles y términos
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mínimo: S/ ${(coupon['minAmount'] as double).toStringAsFixed(2)} • Vence: ${coupon['expiry']}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                        InkWell(
                          onTap: () => _showCouponDetails(coupon),
                          child: const Text(
                            'Condiciones',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 11,
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
    );
  }

  Widget _buildUsedCouponsList() {
    if (_usedCoupons.isEmpty) {
      return const Center(
        child: Text('No tienes cupones canjeados en tu historial', style: TextStyle(color: Color(0xFF64748B))),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _usedCoupons.length,
      itemBuilder: (context, index) {
        final coupon = _usedCoupons[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.check_circle_outline, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coupon['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Código: ${coupon['code']} • ${coupon['store']}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coupon['usedDate'] as String,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('USADO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
              ),
            ],
          ),
        );
      },
    );
  }
}

