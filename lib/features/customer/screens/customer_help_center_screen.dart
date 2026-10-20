import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomerHelpCenterScreen extends StatefulWidget {
  const CustomerHelpCenterScreen({super.key});

  @override
  State<CustomerHelpCenterScreen> createState() => _CustomerHelpCenterScreenState();
}

class _CustomerHelpCenterScreenState extends State<CustomerHelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchFilter = '';

  final List<Map<String, dynamic>> _faqs = [
    {
      'category': 'Pedidos & Envíos',
      'question': '¿Cómo puedo rastrear mi pedido y ver la ubicación de mi repartidor?',
      'answer':
          'Puedes ver el estado en tiempo real desde la pestaña "Mis Pedidos". Una vez que el restaurante o comercio entrega la orden al repartidor, se activa el mapa satelital interactivo con la ruta en vivo y el tiempo estimado de entrega (ETA).',
    },
    {
      'category': 'Pedidos & Envíos',
      'question': '¿Qué hago si mi pedido llega incompleto, dañado o frío?',
      'answer':
          'Lamentamos mucho el inconveniente. Puedes usar la opción "Reportar problema con un pedido" ubicada arriba en esta misma pantalla, seleccionando la orden afectada. Nuestro equipo validará el caso y gestionará el reembolso automático a tu billetera o tarjeta en menos de 15 minutos.',
    },
    {
      'category': 'Pedidos & Envíos',
      'question': '¿Puedo cambiar la dirección de entrega después de confirmar el pedido?',
      'answer':
          'Si el repartidor aún no ha recogido el paquete, puedes comunicarte por el chat en vivo o llamar a la Central Telefónica ((01) 700-8090) para solicitar la corrección de dirección dentro de la misma zona de cobertura.',
    },
    {
      'category': 'Pagos & Billeteras',
      'question': '¿Qué métodos de pago son aceptados en la plataforma?',
      'answer':
          'Aceptamos Yape BCP, Plin (BBVA, Interbank, Scotiabank), tarjetas de crédito y débito Visa, Mastercard y American Express con encriptación PCI-DSS, además de pago en efectivo contra entrega.',
    },
    {
      'category': 'Pagos & Billeteras',
      'question': '¿Cómo solicito factura electrónica con RUC?',
      'answer':
          'En el paso de confirmación de tu carrito de compras, activa el interruptor "Solicitar Factura Electrónica" e ingresa el número de RUC de 11 dígitos y la Razón Social. El comprobante XML y PDF llegará a tu correo registrado.',
    },
    {
      'category': 'Cupones & Promos',
      'question': '¿Cómo se aplican los cupones de descuento?',
      'answer':
          'Ingresa a la sección "Cupones & Promociones" de tu perfil para copiar tu código activo, o ingrésalo directamente en la casilla de cupón dentro del resumen de tu orden antes de presionar "Confirmar y Pagar".',
    },
    {
      'category': 'Conductores & Repartidores',
      'question': '¿Cómo puedo comunicarme con el repartidor asignado?',
      'answer':
          'En la pantalla de seguimiento del pedido activo encontrarás los botones directos para llamar al conductor o escribirle por el chat integrado de la aplicación.',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLiveChatModal() {
    final chatMessages = <Map<String, String>>[
      {
        'sender': 'bot',
        'text': '¡Hola Omar! 👋 Bienvenido al soporte Andafast Perú. ¿En qué podemos ayudarte el día de hoy?',
        'time': 'Justo ahora',
      },
    ];

    final messageInputController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void sendMessage(String text) {
              if (text.trim().isEmpty) return;
              setModalState(() {
                chatMessages.add({
                  'sender': 'user',
                  'text': text.trim(),
                  'time': 'Ahora',
                });
              });
              messageInputController.clear();

              // Bot reply simulation
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!context.mounted) return;
                String botResponse = 'Entendido. Un asesor del equipo de soporte Andafast está revisando tu consulta para atenderte de inmediato.';
                final lower = text.toLowerCase();
                if (lower.contains('pedido') || lower.contains('demor') || lower.contains('repartidor')) {
                  botResponse = 'Tu pedido en curso #PD-9842 se encuentra en camino con el repartidor Carlos Mendoza. Su tiempo estimado de arribo es de aproximadamente 8 minutos.';
                } else if (lower.contains('cupón') || lower.contains('descuento')) {
                  botResponse = 'Recuerda que puedes utilizar el cupón ANDAFAST20 para un 20% de descuento en pedidos mayores a S/ 35.';
                } else if (lower.contains('reembolso') || lower.contains('devolucion') || lower.contains('plata')) {
                  botResponse = 'Para solicitar un reembolso por un pedido con problemas, pulsa la opción "Reportar Problema" en el menú de ayuda o envíanos el número de orden.';
                }

                setModalState(() {
                  chatMessages.add({
                    'sender': 'bot',
                    'text': botResponse,
                    'time': 'Ahora',
                  });
                });
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    // Handle & Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.support_agent, color: Colors.orange),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Chat de Soporte Andafast',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                                    ),
                                    Text(
                                      '🟢 En línea • Respuesta promedio < 1 min',
                                      style: TextStyle(fontSize: 12, color: Colors.green),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // Quick suggestion chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          ActionChip(
                            label: const Text('¿Dónde está mi pedido?', style: TextStyle(fontSize: 12)),
                            onPressed: () => sendMessage('¿Dónde está mi pedido?'),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Solicitar reembolso', style: TextStyle(fontSize: 12)),
                            onPressed: () => sendMessage('Quiero solicitar un reembolso'),
                          ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: const Text('Mi cupón no aplica', style: TextStyle(fontSize: 12)),
                            onPressed: () => sendMessage('Tengo problemas con un cupón'),
                          ),
                        ],
                      ),
                    ),

                    // Messages List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: chatMessages.length,
                        itemBuilder: (context, idx) {
                          final msg = chatMessages[idx];
                          final isUser = msg['sender'] == 'user';

                          return Align(
                            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.78,
                              ),
                              decoration: BoxDecoration(
                                color: isUser ? Colors.orange : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(16).copyWith(
                                  bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
                                  bottomLeft: !isUser ? const Radius.circular(0) : const Radius.circular(16),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg['text']!,
                                    style: TextStyle(
                                      color: isUser ? Colors.white : const Color(0xFF0F172A),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    msg['time']!,
                                    style: TextStyle(
                                      color: isUser ? Colors.white70 : const Color(0xFF94A3B8),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Input Row
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: messageInputController,
                              decoration: InputDecoration(
                                hintText: 'Escribe tu mensaje...',
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                              ),
                              onSubmitted: (txt) => sendMessage(txt),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: Colors.orange,
                            child: IconButton(
                              icon: const Icon(Icons.send, color: Colors.white, size: 18),
                              onPressed: () => sendMessage(messageInputController.text),
                            ),
                          ),
                        ],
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

  void _showReportProblemDialog() {
    String selectedOrder = '#PD-9842 - Pollería Roky\'s (S/ 58.50)';
    String selectedReason = 'Pedido demorado más de 40 min';
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                          'Reportar Problema con Pedido',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Selector de orden
                    const Text('Selecciona el pedido afectado:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedOrder,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      items: const [
                        DropdownMenuItem(value: '#PD-9842 - Pollería Roky\'s (S/ 58.50)', child: Text('#PD-9842 - Pollería Roky\'s (S/ 58.50)')),
                        DropdownMenuItem(value: '#PD-9710 - Chifa Madam Tusan (S/ 72.00)', child: Text('#PD-9710 - Chifa Madam Tusan (S/ 72.00)')),
                        DropdownMenuItem(value: '#PD-9640 - Bembos Miraflores (S/ 39.90)', child: Text('#PD-9640 - Bembos Miraflores (S/ 39.90)')),
                      ],
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedOrder = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Selector de motivo
                    const Text('¿Cuál fue el inconveniente?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedReason,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Pedido demorado más de 40 min', child: Text('Pedido demorado más de 40 min')),
                        DropdownMenuItem(value: 'Faltan productos o bebidas', child: Text('Faltan productos o bebidas')),
                        DropdownMenuItem(value: 'Empaque dañado o comida fría', child: Text('Empaque dañado o comida fría')),
                        DropdownMenuItem(value: 'Cobro indebido o duplicado', child: Text('Cobro indebido o duplicado')),
                        DropdownMenuItem(value: 'Problema con la actitud del repartidor', child: Text('Problema con la actitud del repartidor')),
                      ],
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedReason = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Detalles
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Describe brevemente lo ocurrido (opcional)',
                        hintText: 'Ej. No enviaron la gaseosa Inka Kola de 1.5L que pagué en el combo...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          final ticketId = 'TCK-${DateTime.now().millisecondsSinceEpoch % 10000}';
                          showDialog(
                            context: context,
                            builder: (dialogCtx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              title: const Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                                  SizedBox(width: 8),
                                  Text('Reporte Ingresado'),
                                ],
                              ),
                              content: Text(
                                'Tu reporte con código #$ticketId para la orden $selectedOrder ha sido recibido.\n\nUn especialista de calidad te contactará vía WhatsApp o notificación en los próximos 10 minutos.',
                              ),
                              actions: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                  onPressed: () => Navigator.pop(dialogCtx),
                                  child: const Text('Entendido', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Enviar Reporte de Reclamo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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

  void _showWhatsAppInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.phone_android, color: Colors.green),
            SizedBox(width: 8),
            Text('WhatsApp Oficial'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Número de atención al cliente:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            SizedBox(height: 6),
            Text(
              '+51 987 654 321',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            SizedBox(height: 8),
            Text(
              'Horario de atención: Lunes a Domingo de 8:00 AM a 11:30 PM.',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            icon: const Icon(Icons.copy, size: 16, color: Colors.white),
            label: const Text('Copiar Número', style: TextStyle(color: Colors.white)),
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: '+51987654321'));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Número de WhatsApp copiado al portapapeles (+51 987 654 321)'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showPhoneCallInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.call, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('Central Telefónica'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Central de emergencias Andafast Lima:', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            SizedBox(height: 6),
            Text(
              '(01) 700-8090',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            SizedBox(height: 8),
            Text(
              'Atención 24 horas para incidencias y pedidos activos en curso.',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            icon: const Icon(Icons.copy, size: 16, color: Colors.white),
            label: const Text('Copiar Número', style: TextStyle(color: Colors.white)),
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: '017008090'));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Número telefónico copiado al portapapeles: (01) 700-8090'),
                  backgroundColor: Colors.blueAccent,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredFaqs = _faqs.where((faq) {
      if (_searchFilter.isEmpty) return true;
      final q = faq['question']!.toLowerCase();
      final a = faq['answer']!.toLowerCase();
      final f = _searchFilter.toLowerCase();
      return q.contains(f) || a.contains(f);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Centro de Ayuda Andafast', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Barra de búsqueda
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchFilter = val),
            decoration: InputDecoration(
              hintText: '¿Cómo podemos ayudarte hoy? (ej. reembolso, pedido...)',
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              prefixIcon: const Icon(Icons.search, color: Colors.orange),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Tarjetas de Atención Rápida
          const Text('Canales de Atención Directa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Chat en Vivo',
                  subtitle: 'Respuesta < 1 min',
                  color: Colors.orange,
                  onTap: _openLiveChatModal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.phone_android_rounded,
                  title: 'WhatsApp',
                  subtitle: '+51 987 654 321',
                  color: Colors.green,
                  onTap: _showWhatsAppInfo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  icon: Icons.call_outlined,
                  title: 'Línea 24/7',
                  subtitle: '(01) 700-8090',
                  color: Colors.blueAccent,
                  onTap: _showPhoneCallInfo,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildContactCard(
                  icon: Icons.report_problem_outlined,
                  title: 'Reclamar Orden',
                  subtitle: 'Reembolsos rápidos',
                  color: Colors.redAccent,
                  onTap: _showReportProblemDialog,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Preguntas frecuentes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Preguntas Frecuentes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              Text('${filteredFaqs.length} temas', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),

          if (filteredFaqs.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: const Column(
                children: [
                  Icon(Icons.search_off, size: 48, color: Color(0xFF94A3B8)),
                  SizedBox(height: 8),
                  Text('No encontramos respuestas para tu búsqueda', style: TextStyle(color: Color(0xFF64748B))),
                ],
              ),
            )
          else
            ...filteredFaqs.map((faq) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const Icon(Icons.help_outline, color: Colors.orange, size: 22),
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0F172A)),
                  ),
                  subtitle: Text(
                    faq['category']!,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(
                        faq['answer']!,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(color: Color(0x04000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

