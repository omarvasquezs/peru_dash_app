import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomerPaymentMethodsScreen extends StatefulWidget {
  const CustomerPaymentMethodsScreen({super.key});

  @override
  State<CustomerPaymentMethodsScreen> createState() => _CustomerPaymentMethodsScreenState();
}

class _CustomerPaymentMethodsScreenState extends State<CustomerPaymentMethodsScreen> {
  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'pay_yape',
      'type': 'yape',
      'title': 'Yape BCP',
      'subtitle': '+51 987 654 321 (Omar Vásquez)',
      'badge': 'Billetera Digital',
      'isDefault': true,
      'icon': Icons.qr_code_2_rounded,
      'color': 0xFF7928CA,
    },
    {
      'id': 'pay_card_1',
      'type': 'card',
      'brand': 'Visa',
      'title': 'Visa Débito **** 4812',
      'subtitle': 'Vence 12/28 • Omar Vásquez',
      'badge': 'Tarjeta',
      'isDefault': false,
      'icon': Icons.credit_card_rounded,
      'color': 0xFF1A1F71,
    },
    {
      'id': 'pay_card_2',
      'type': 'card',
      'brand': 'Mastercard',
      'title': 'Mastercard Crédito **** 9104',
      'subtitle': 'Vence 05/27 • Omar Vásquez',
      'badge': 'Tarjeta',
      'isDefault': false,
      'icon': Icons.credit_card_rounded,
      'color': 0xFFEB001B,
    },
    {
      'id': 'pay_plin',
      'type': 'plin',
      'title': 'Plin BBVA / Interbank',
      'subtitle': '+51 987 654 321',
      'badge': 'Billetera Digital',
      'isDefault': false,
      'icon': Icons.phone_android_rounded,
      'color': 0xFF00A9E0,
    },
  ];

  void _setDefault(String id) {
    setState(() {
      for (var p in _paymentMethods) {
        p['isDefault'] = (p['id'] == id);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Método de pago predeterminado actualizado'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _deleteMethod(String id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('¿Eliminar método de pago?'),
        content: Text('¿Deseas desvincular "$title" de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _paymentMethods.removeWhere((p) => p['id'] == id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"$title" ha sido eliminado'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddCardModal() {
    final formKey = GlobalKey<FormState>();
    final numberController = TextEditingController();
    final holderController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();
    final dniController = TextEditingController();
    String docType = 'DNI';
    bool makeDefault = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String cardBrand = 'Visa';
            final rawNum = numberController.text.replaceAll(' ', '');
            if (rawNum.startsWith('5')) {
              cardBrand = 'Mastercard';
            } else if (rawNum.startsWith('3')) {
              cardBrand = 'Amex';
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Nueva Tarjeta de Débito/Crédito',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Card Preview Widget
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: cardBrand == 'Mastercard'
                                  ? [const Color(0xFFC2410C), const Color(0xFFEA580C)]
                                  : [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(Icons.credit_card, color: Colors.white70, size: 28),
                                  Text(
                                    cardBrand.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                numberController.text.isEmpty
                                    ? '•••• •••• •••• ••••'
                                    : numberController.text,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('TITULAR', style: TextStyle(color: Colors.white70, fontSize: 9)),
                                      Text(
                                        holderController.text.isEmpty
                                            ? 'NOMBRE DEL TITULAR'
                                            : holderController.text.toUpperCase(),
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('VENCE', style: TextStyle(color: Colors.white70, fontSize: 9)),
                                      Text(
                                        expiryController.text.isEmpty ? 'MM/AA' : expiryController.text,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Form fields
                        TextFormField(
                          controller: numberController,
                          keyboardType: TextInputType.number,
                          maxLength: 19,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _CardNumberInputFormatter(),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Número de Tarjeta',
                            hintText: '4557 1234 5678 9012',
                            counterText: '',
                            prefixIcon: const Icon(Icons.credit_card_outlined),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (val) => setModalState(() {}),
                          validator: (v) {
                            if (v == null || v.replaceAll(' ', '').length < 16) {
                              return 'Ingresa los 16 dígitos de tu tarjeta';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: holderController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Nombre y Apellido como figura en la tarjeta',
                            hintText: 'OMAR VASQUEZ',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (val) => setModalState(() {}),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el nombre del titular' : null,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: expiryController,
                                keyboardType: TextInputType.number,
                                maxLength: 5,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  _ExpiryDateInputFormatter(),
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Vencimiento',
                                  hintText: 'MM/AA',
                                  counterText: '',
                                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onChanged: (val) => setModalState(() {}),
                                validator: (v) {
                                  if (v == null || v.length != 5 || !v.contains('/')) {
                                    return 'MM/AA inválido';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: cvvController,
                                keyboardType: TextInputType.number,
                                maxLength: 4,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: 'CVV',
                                  hintText: '123',
                                  counterText: '',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) {
                                  if (v == null || v.length < 3) {
                                    return 'CVV';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            SizedBox(
                              width: 100,
                              child: DropdownButtonFormField<String>(
                                initialValue: docType,
                                decoration: InputDecoration(
                                  labelText: 'Doc',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'DNI', child: Text('DNI')),
                                  DropdownMenuItem(value: 'CE', child: Text('C.E.')),
                                  DropdownMenuItem(value: 'PAS', child: Text('Pas.')),
                                ],
                                onChanged: (v) {
                                  if (v != null) setModalState(() => docType = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: dniController,
                                keyboardType: TextInputType.number,
                                maxLength: 12,
                                decoration: InputDecoration(
                                  labelText: 'Número de Documento',
                                  hintText: '72345678',
                                  counterText: '',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) => (v == null || v.length < 8) ? 'Doc. requerido' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Establecer como método predeterminado', style: TextStyle(fontSize: 14)),
                          value: makeDefault,
                          activeThumbColor: Colors.orange,
                          onChanged: (val) => setModalState(() => makeDefault = val),
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                final cleanNum = numberController.text.replaceAll(' ', '');
                                final last4 = cleanNum.substring(cleanNum.length - 4);

                                setState(() {
                                  if (makeDefault) {
                                    for (var p in _paymentMethods) {
                                      p['isDefault'] = false;
                                    }
                                  }

                                  _paymentMethods.insert(0, {
                                    'id': 'pay_${DateTime.now().millisecondsSinceEpoch}',
                                    'type': 'card',
                                    'brand': cardBrand,
                                    'title': '$cardBrand Débito **** $last4',
                                    'subtitle': 'Vence ${expiryController.text} • ${holderController.text.toUpperCase()}',
                                    'badge': 'Tarjeta',
                                    'isDefault': makeDefault || _paymentMethods.isEmpty,
                                    'icon': Icons.credit_card_rounded,
                                    'color': cardBrand == 'Mastercard' ? 0xFFEB001B : 0xFF1A1F71,
                                  });
                                });

                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Tarjeta $cardBrand **** $last4 agregada con éxito'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                            child: const Text('Guardar Tarjeta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddWalletModal() {
    final phoneController = TextEditingController(text: '987654321');
    final nameController = TextEditingController(text: 'Omar Vásquez');
    String walletType = 'Yape';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isYape = walletType == 'Yape';
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Vincular Billetera Digital',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Selector Yape vs Plin
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() => walletType = 'Yape'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isYape ? const Color(0xFF7928CA).withValues(alpha: 0.1) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isYape ? const Color(0xFF7928CA) : const Color(0xFFE2E8F0),
                                  width: isYape ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.qr_code_2, color: isYape ? const Color(0xFF7928CA) : Colors.grey, size: 28),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Yape BCP',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isYape ? const Color(0xFF7928CA) : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() => walletType = 'Plin'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: !isYape ? const Color(0xFF00A9E0).withValues(alpha: 0.1) : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: !isYape ? const Color(0xFF00A9E0) : const Color(0xFFE2E8F0),
                                  width: !isYape ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.phone_android, color: !isYape ? const Color(0xFF00A9E0) : Colors.grey, size: 28),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Plin',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: !isYape ? const Color(0xFF00A9E0) : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 9,
                      decoration: InputDecoration(
                        labelText: 'Número celular vinculado',
                        prefixText: '+51 ',
                        counterText: '',
                        prefixIcon: const Icon(Icons.phone_iphone),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nombre del titular de la cuenta',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isYape ? const Color(0xFF7928CA) : const Color(0xFF00A9E0),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (phoneController.text.trim().length != 9) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('El número de celular debe tener 9 dígitos'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                            return;
                          }

                          setState(() {
                            _paymentMethods.insert(0, {
                              'id': 'pay_wallet_${DateTime.now().millisecondsSinceEpoch}',
                              'type': walletType.toLowerCase(),
                              'title': '$walletType (+51 ${phoneController.text})',
                              'subtitle': 'Titular: ${nameController.text}',
                              'badge': 'Billetera Digital',
                              'isDefault': false,
                              'icon': isYape ? Icons.qr_code_2_rounded : Icons.phone_android_rounded,
                              'color': isYape ? 0xFF7928CA : 0xFF00A9E0,
                            });
                          });

                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$walletType vinculado exitosamente'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Text(
                          'Vincular $walletType',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Métodos de Pago', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Banner Informativo de Seguridad
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              children: [
                Icon(Icons.security, color: Color(0xFF2563EB), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Transacciones 100% Seguras',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A), fontSize: 13),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Datos encriptados bajo certificación bancaria internacional PCI-DSS y tokenización Niubiz/Culqi.',
                        style: TextStyle(color: Color(0xFF3B82F6), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Header de sección
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Métodos Registrados',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Text(
                '${_paymentMethods.length} activos',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Lista de métodos
          if (_paymentMethods.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: const Column(
                children: [
                  Icon(Icons.credit_card_off_outlined, size: 56, color: Color(0xFF94A3B8)),
                  SizedBox(height: 12),
                  Text('No tienes métodos de pago registrados', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                ],
              ),
            )
          else
            ..._paymentMethods.map((method) {
              final isDefault = method['isDefault'] as bool;
              final iconColor = Color(method['color'] as int);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDefault ? Colors.orange : const Color(0xFFE2E8F0),
                    width: isDefault ? 2 : 1,
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _setDefault(method['id']),
                    splashColor: Colors.orange.withValues(alpha: 0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(method['icon'] as IconData, color: iconColor, size: 28),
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
                                    method['title'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isDefault) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'PREDETERMINADO',
                                      style: TextStyle(color: Colors.orange, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              method['subtitle'],
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                if (!isDefault)
                                  InkWell(
                                    onTap: () => _setDefault(method['id']),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                                      child: Text(
                                        'Usar como principal',
                                        style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8), size: 20),
                        onPressed: () => _deleteMethod(method['id'], method['title']),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
            }),

          const SizedBox(height: 16),

          // Acciones para agregar métodos
          const Text(
            'Agregar Nuevo Método',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _showAddCardModal,
                  icon: const Icon(Icons.credit_card, size: 18),
                  label: const Text('Tarjeta Débito/Crédito', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showAddWalletModal,
                  icon: const Icon(Icons.qr_code_2, color: Color(0xFF7928CA), size: 20),
                  label: const Text('Yape / Plin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF7928CA))),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF7928CA)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Opción Efectivo
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Row(
              children: [
                Icon(Icons.payments_outlined, color: Colors.green, size: 30),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pago en Efectivo contra Entrega', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      SizedBox(height: 2),
                      Text('Disponible en el carrito al confirmar cada orden (puedes indicar con cuánto pagarás para tu vuelto).', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll('/', '');
    if (text.length > 4) text = text.substring(0, 4);

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(text[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

