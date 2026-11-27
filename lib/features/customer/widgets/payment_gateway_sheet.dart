import 'package:flutter/material.dart';
import 'package:peru_dash_app/models/active_order.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/services/session_service.dart';

class PaymentGatewaySheet extends StatefulWidget {
  final double subtotal;
  final double deliveryFee;
  final List<Map<String, dynamic>> items;
  final String deliveryAddress;
  final Function(ActiveOrder newOrder) onPaymentSuccess;

  const PaymentGatewaySheet({
    super.key,
    required this.subtotal,
    this.deliveryFee = 5.00,
    required this.items,
    required this.deliveryAddress,
    required this.onPaymentSuccess,
  });

  @override
  State<PaymentGatewaySheet> createState() => _PaymentGatewaySheetState();
}

class _PaymentGatewaySheetState extends State<PaymentGatewaySheet> {
  String _selectedMethod = 'yape'; // 'yape', 'plin', 'card', 'cash'

  // Yape controllers
  final _yapePhoneController = TextEditingController();
  final _yapeCodeController = TextEditingController();

  // Plin controllers
  final _plinPhoneController = TextEditingController();
  final _plinCodeController = TextEditingController();

  // Card controllers
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  final _cardHolderController = TextEditingController();

  // Cash controllers
  double _cashAmount = 100.00;

  bool _isProcessing = false;

  double get _total => widget.subtotal + widget.deliveryFee;

  @override
  void dispose() {
    _yapePhoneController.dispose();
    _yapeCodeController.dispose();
    _plinPhoneController.dispose();
    _plinCodeController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);

    try {
      final token = await SessionService.getToken();
      if (token == null || token.isEmpty) {
        if (mounted) {
          setState(() => _isProcessing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Debes iniciar sesión para confirmar tu pedido.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }

      final digitsOnly = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
      final cardLast4 = digitsOnly.length >= 4 ? digitsOnly.substring(digitsOnly.length - 4) : null;

      final response = await ApiService.checkout(
        token: token,
        items: widget.items,
        deliveryAddress: widget.deliveryAddress,
        paymentMethod: _selectedMethod,
        yapePhone: _selectedMethod == 'yape' ? _yapePhoneController.text.trim() : null,
        yapeCode: _selectedMethod == 'yape' ? _yapeCodeController.text.trim() : null,
        cardLast4: _selectedMethod == 'card' ? cardLast4 : null,
      );

      if (!mounted) return;

      if (response['success'] != true || response['data'] is! Map<String, dynamic>) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message']?.toString() ?? 'No se pudo procesar el pago.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      final orderData = response['data'] as Map<String, dynamic>;
      final createdOrder = ActiveOrder.fromJson(orderData);
      final orderCode = createdOrder.orderId;

      Navigator.pop(context); // Cierra pasarela

      // Diálogo de comprobante de pago exitoso
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 48),
              ),
              const SizedBox(height: 12),
              const Text(
                '¡Pago Confirmado!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Orden $orderCode registrada en cocina.',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Método:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        Text(
                          _selectedMethod.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pagado:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        Text(
                          'S/ ${_total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.orange, fontSize: 15),
                        ),
                      ],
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
                widget.onPaymentSuccess(createdOrder);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Ver Seguimiento GPS en Vivo', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
                const Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Pasarela de Pagos Segura',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(color: Color(0xFFE2E8F0)),
            const SizedBox(height: 10),

            // Resumen de Montos
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal productos:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                      Text('S/ ${widget.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tarifa de delivery:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                      Text('S/ ${widget.deliveryFee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 14, color: Color(0xFFFFD8A8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total a pagar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                      Text(
                        'S/ ${_total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: Colors.orange),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Selector de Métodos de Pago
            const Text('Selecciona tu método de pago:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildMethodPill('yape', 'Yape', '🟣', const Color(0xFF732282)),
                const SizedBox(width: 8),
                _buildMethodPill('plin', 'Plin', '🔵', const Color(0xFF00A3FF)),
                const SizedBox(width: 8),
                _buildMethodPill('card', 'Tarjeta', '💳', Colors.blueGrey),
                const SizedBox(width: 8),
                _buildMethodPill('cash', 'Efectivo', '💵', Colors.green),
              ],
            ),
            const SizedBox(height: 16),

            // Contenido dinámico según el método
            if (_selectedMethod == 'yape') _buildYapeView(),
            if (_selectedMethod == 'plin') _buildPlinView(),
            if (_selectedMethod == 'card') _buildCardView(),
            if (_selectedMethod == 'cash') _buildCashView(),

            const SizedBox(height: 20),

            // Botón de Pago
            ElevatedButton(
              onPressed: _isProcessing ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedMethod == 'yape' ? const Color(0xFF732282) : Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isProcessing
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Text(
                      _selectedMethod == 'yape'
                          ? 'Yapear S/ ${_total.toStringAsFixed(2)}'
                          : 'Confirmar y Pagar S/ ${_total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodPill(String id, String label, String emoji, Color accentColor) {
    final isSel = _selectedMethod == id;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = id),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSel ? accentColor.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSel ? accentColor : const Color(0xFFE2E8F0), width: isSel ? 2 : 1),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isSel ? accentColor : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYapeView() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF3E8FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: const Color(0xFF732282), borderRadius: BorderRadius.circular(6)),
                child: const Text('YAPE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
              const SizedBox(width: 8),
              const Text('Pago instantáneo con QR o Número', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _yapePhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Número celular afiliado a Yape',
              prefixIcon: Icon(Icons.phone_android, color: Color(0xFF732282)),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _yapeCodeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Código de Aprobación Yape (6 dígitos)',
              hintText: 'Ej. 481923',
              prefixIcon: Icon(Icons.vpn_key_outlined, color: Color(0xFF732282)),
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlinView() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0F2FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pago con Plin (Interbank, BBVA, Scotiabank, BanBif)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          TextField(
            controller: _plinPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Número celular Plin',
              prefixIcon: Icon(Icons.phone_android, color: Color(0xFF00A3FF)),
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardView() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Número de Tarjeta (Visa / Mastercard)',
              prefixIcon: Icon(Icons.credit_card, color: Colors.blueAccent),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cardExpiryController,
                  decoration: const InputDecoration(
                    labelText: 'MM/AA',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _cardCvvController,
                  obscureText: true,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'CVV',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _cardHolderController,
            decoration: const InputDecoration(
              labelText: 'Nombre del Titular de la Tarjeta',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashView() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pago en Efectivo al Repartidor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          const Text('¿Con cuánto dinero vas a pagar? (Para que el repartidor lleve vuelto exacto):', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 10),
          Row(
            children: [50.0, 100.0, _total].map((monto) {
              final isExact = monto == _total;
              final isSel = _cashAmount == monto;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(isExact ? 'Monto Exacto' : 'S/ ${monto.toInt()}'),
                  selected: isSel,
                  selectedColor: Colors.green.withValues(alpha: 0.2),
                  onSelected: (val) => setState(() => _cashAmount = monto),
                ),
              );
            }).toList(),
          ),
          if (_cashAmount > _total)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Tu vuelto será de: S/ ${(_cashAmount - _total).toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

