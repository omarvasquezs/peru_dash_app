import 'package:flutter/material.dart';
import 'package:peru_dash_app/services/customer_address_service.dart';

class CustomerAddressesScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onSelectAddress;

  const CustomerAddressesScreen({
    super.key,
    this.onSelectAddress,
  });

  @override
  State<CustomerAddressesScreen> createState() => _CustomerAddressesScreenState();
}

class _CustomerAddressesScreenState extends State<CustomerAddressesScreen> {
  final List<String> _districts = [
    'San Borja',
    'San Isidro',
    'Miraflores',
    'Santiago de Surco',
    'La Molina',
    'Barranco',
    'Magdalena del Mar',
    'Jesús María',
    'Lince',
    'San Miguel',
    'Pueblo Libre',
    'Punta Hermosa',
    'Surquillo',
    'San Juan de Miraflores',
    'Chorrillos',
  ];

  void _confirmAndChangeAddress(Map<String, dynamic> targetAddress) {
    if (targetAddress['isDefault'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${targetAddress['alias']} ya es tu dirección activa de entrega.'),
          backgroundColor: Colors.blueGrey,
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    // Modal de confirmación: "¿Deseas cambiar de dirección?"
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.swap_horiz_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Text('¿Cambiar dirección?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Deseas cambiar tu dirección de entrega activa a la siguiente ubicación?',
              style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFEDD5)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(targetAddress['icon'] as IconData? ?? Icons.location_on, color: Colors.orange, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          targetAddress['alias'],
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          targetAddress['street'],
                          style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
                        ),
                        Text(
                          '${targetAddress['district']}, Lima',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tus próximos pedidos y restaurantes disponibles se actualizarán para esta nueva zona.',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                CustomerAddressService.setActiveAddress(targetAddress['id']);
              });

              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '¡Dirección cambiada a ${targetAddress['alias']} (${targetAddress['district']}) y guardada!',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFF16A34A),
                  duration: const Duration(seconds: 2),
                ),
              );

              if (widget.onSelectAddress != null) {
                widget.onSelectAddress!(targetAddress);
              }
            },
            child: const Text('Sí, cambiar dirección', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _deleteAddress(String id, String alias) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
            SizedBox(width: 8),
            Text('¿Eliminar dirección?'),
          ],
        ),
        content: Text('¿Estás seguro de que deseas eliminar "$alias"? Esta acción no se puede deshacer.'),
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
                CustomerAddressService.deleteAddress(id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Dirección "$alias" eliminada'),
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

  void _openAddressForm({Map<String, dynamic>? addressToEdit}) {
    final isEditing = addressToEdit != null;
    final aliasController = TextEditingController(text: isEditing ? addressToEdit['alias'] : '');
    final streetController = TextEditingController(text: isEditing ? addressToEdit['street'] : '');
    final referenceController = TextEditingController(text: isEditing ? addressToEdit['reference'] : '');
    String selectedDistrict = isEditing ? (addressToEdit['district'] ?? _districts.first) : _districts.first;
    bool isDefault = isEditing ? (addressToEdit['isDefault'] ?? false) : (CustomerAddressService.addresses.isEmpty);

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Editar Dirección' : 'Nueva Dirección de Entrega',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 10),

                    // Botón para autocompletar ubicación GPS
                    OutlinedButton.icon(
                      onPressed: () {
                        setModalState(() {
                          streetController.text = 'Av. Larco 743, Dpto 402';
                          selectedDistrict = 'Miraflores';
                          referenceController.text = 'A 2 cuadras del Parque Kennedy';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('📍 Ubicación GPS detectada: Miraflores, Lima'),
                            backgroundColor: Colors.blueAccent,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      icon: const Icon(Icons.my_location, size: 16, color: Colors.blueAccent),
                      label: const Text('Usar mi ubicación GPS actual', style: TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.blueAccent),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Alias (Casa, Trabajo, etc.)
                    TextField(
                      controller: aliasController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre / Alias de la dirección *',
                        hintText: 'Ej. Casa, Trabajo, Dpto de Playa',
                        prefixIcon: Icon(Icons.label_outline, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Distrito
                    DropdownButtonFormField<String>(
                      initialValue: selectedDistrict,
                      decoration: const InputDecoration(
                        labelText: 'Distrito de Lima *',
                        prefixIcon: Icon(Icons.map_outlined, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                      items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedDistrict = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Dirección / Calle
                    TextField(
                      controller: streetController,
                      decoration: const InputDecoration(
                        labelText: 'Dirección completa y Número *',
                        hintText: 'Ej. Av. Javier Prado Este 2450, Dpto 1201',
                        prefixIcon: Icon(Icons.location_on_outlined, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Referencia
                    TextField(
                      controller: referenceController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Referencia para el repartidor',
                        hintText: 'Ej. Frente a La Rambla, timbre 1201, portón negro',
                        prefixIcon: Icon(Icons.info_outline, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Switch Predeterminada
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Establecer como dirección principal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      value: isDefault,
                      activeThumbColor: Colors.orange,
                      onChanged: (val) => setModalState(() => isDefault = val),
                    ),
                    const SizedBox(height: 18),

                    // Guardar botón
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        final alias = aliasController.text.trim();
                        final street = streetController.text.trim();

                        if (alias.isEmpty || street.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Por favor completa el alias y la dirección.')),
                          );
                          return;
                        }

                        setState(() {
                          if (isEditing) {
                            CustomerAddressService.updateAddress(
                              id: addressToEdit['id'],
                              alias: alias,
                              street: street,
                              district: selectedDistrict,
                              reference: referenceController.text.trim(),
                              isDefault: isDefault,
                            );
                          } else {
                            CustomerAddressService.addAddress(
                              alias: alias,
                              street: street,
                              district: selectedDistrict,
                              reference: referenceController.text.trim(),
                              isDefault: isDefault,
                            );
                          }
                        });

                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isEditing ? '¡Dirección actualizada y guardada!' : '¡Nueva dirección agregada y guardada!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      child: Text(
                        isEditing ? 'Guardar Cambios' : 'Guardar Dirección',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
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
    final addresses = CustomerAddressService.addresses;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Direcciones Guardadas', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: const Color(0xFF0F172A),
      ),
      body: Column(
        children: [
          // Banner informativo para el usuario
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF7ED),
              border: Border(bottom: BorderSide(color: Color(0xFFFFEDD5))),
            ),
            child: const Row(
              children: [
                Icon(Icons.touch_app, color: Colors.orange, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Toca cualquier dirección o pulsa "Cambiar a esta dirección" para confirmar tu nueva ubicación de entrega.',
                    style: TextStyle(color: Color(0xFF9A3412), fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          // Lista de direcciones
          Expanded(
            child: addresses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.location_off_outlined, size: 48, color: Colors.orange),
                        ),
                        const SizedBox(height: 16),
                        const Text('No tienes direcciones guardadas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        const SizedBox(height: 6),
                        const Text('Agrega una para pedir más rápido', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () => _openAddressForm(),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Agregar Dirección', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final addr = addresses[index];
                      final isDef = addr['isDefault'] == true;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDef ? Colors.orange : const Color(0xFFE2E8F0),
                            width: isDef ? 2.2 : 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isDef ? Colors.orange.withValues(alpha: 0.1) : const Color(0x06000000),
                              blurRadius: isDef ? 10 : 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _confirmAndChangeAddress(addr),
                            splashColor: Colors.orange.withValues(alpha: 0.1),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Encabezado de la tarjeta con Radio indicator, Alias y botones directos
                                  Row(
                                    children: [
                                      // Radio de selección rápida
                                      Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDef ? Colors.orange : const Color(0xFFCBD5E1),
                                            width: 2,
                                          ),
                                          color: isDef ? Colors.orange : Colors.transparent,
                                        ),
                                        child: isDef
                                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                                            : null,
                                      ),
                                      const SizedBox(width: 10),

                                      // Icono tipo de domicilio
                                      Container(
                                        padding: const EdgeInsets.all(7),
                                        decoration: BoxDecoration(
                                          color: isDef ? const Color(0xFFFFEDD5) : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          addr['icon'] as IconData? ?? Icons.location_on,
                                          color: isDef ? Colors.orange : const Color(0xFF64748B),
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),

                                      // Nombre Alias y Badge
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                addr['alias'],
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: isDef ? const Color(0xFF0F172A) : const Color(0xFF334155),
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isDef) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFDCFCE7),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'ACTIVA',
                                                  style: TextStyle(color: Color(0xFF16A34A), fontSize: 9.5, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),

                                      // Botón Editar directo visible
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Colors.orange, size: 20),
                                        tooltip: 'Editar dirección',
                                        onPressed: () => _openAddressForm(addressToEdit: addr),
                                      ),

                                      // Botón Eliminar si no es la única
                                      if (addresses.length > 1)
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8), size: 20),
                                          tooltip: 'Eliminar',
                                          onPressed: () => _deleteAddress(addr['id'], addr['alias']),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Dirección
                                  Text(
                                    addr['street'],
                                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155), fontSize: 13.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${addr['district']}, Lima',
                                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                  ),

                                  if (addr['reference'] != null && addr['reference'].toString().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.info_outline, size: 14, color: Color(0xFF94A3B8)),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              'Ref: ${addr['reference']}',
                                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],

                                  // Barra inferior de acción directa
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      if (!isDef)
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => _confirmAndChangeAddress(addr),
                                            icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.orange),
                                            label: const Text('Cambiar a esta dirección', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.orange)),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(color: Colors.orange),
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                        )
                                      else
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF7ED),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.check_circle, size: 16, color: Colors.orange),
                                                SizedBox(width: 6),
                                                Text(
                                                  'Dirección seleccionada para tus pedidos',
                                                  style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 8),
                                      OutlinedButton.icon(
                                        onPressed: () => _openAddressForm(addressToEdit: addr),
                                        icon: const Icon(Icons.edit, size: 14, color: Color(0xFF64748B)),
                                        label: const Text('Editar', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, -2)),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () => _openAddressForm(),
            icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white, size: 20),
            label: const Text(
              'Agregar Nueva Dirección',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ),
    );
  }
}
