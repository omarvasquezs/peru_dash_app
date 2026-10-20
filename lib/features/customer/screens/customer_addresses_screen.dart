import 'package:flutter/material.dart';

class CustomerAddressesScreen extends StatefulWidget {
  const CustomerAddressesScreen({super.key});

  @override
  State<CustomerAddressesScreen> createState() => _CustomerAddressesScreenState();
}

class _CustomerAddressesScreenState extends State<CustomerAddressesScreen> {
  final List<Map<String, dynamic>> _addresses = [
    {
      'id': 'addr_1',
      'alias': 'Casa',
      'icon': Icons.home_outlined,
      'street': 'Av. Javier Prado Este 2450, Dpto 1201',
      'district': 'San Borja',
      'reference': 'Frente a la Rambla, torre B timbre 1201',
      'isDefault': true,
    },
    {
      'id': 'addr_2',
      'alias': 'Trabajo / Oficina',
      'icon': Icons.business_outlined,
      'street': 'Av. Víctor Andrés Belaúnde 147, Torre Real 2, Piso 8',
      'district': 'San Isidro',
      'reference': 'Dejar en recepción con seguridad',
      'isDefault': false,
    },
    {
      'id': 'addr_3',
      'alias': 'Casa de Playa',
      'icon': Icons.beach_access_outlined,
      'street': 'Km 43 Panamericana Sur, Condominio El Silencio, Casa 14',
      'district': 'Punta Hermosa',
      'reference': 'Tranca principal, condominio con portón blanco',
      'isDefault': false,
    },
  ];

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
  ];

  void _setDefaultAddress(String id) {
    setState(() {
      for (var a in _addresses) {
        a['isDefault'] = (a['id'] == id);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dirección predeterminada actualizada'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _deleteAddress(String id, String alias) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('¿Eliminar dirección?'),
        content: Text('¿Estás seguro de que deseas eliminar "$alias"?'),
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
                _addresses.removeWhere((a) => a['id'] == id);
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
    String selectedDistrict = isEditing ? addressToEdit['district'] : _districts.first;
    bool isDefault = isEditing ? (addressToEdit['isDefault'] ?? false) : false;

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

                    // Alias (Casa, Trabajo, Pareja, etc.)
                    TextField(
                      controller: aliasController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre / Alias de la dirección *',
                        hintText: 'Ej. Casa, Trabajo, Casa de Padres',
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
                        hintText: 'Ej. Av. Larco 743, Dpto 402',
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
                        hintText: 'Ej. Cerca a Parque Kennedy, portón gris',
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
                            addressToEdit['alias'] = alias;
                            addressToEdit['street'] = street;
                            addressToEdit['district'] = selectedDistrict;
                            addressToEdit['reference'] = referenceController.text.trim();
                            if (isDefault) {
                              for (var a in _addresses) {
                                a['isDefault'] = false;
                              }
                              addressToEdit['isDefault'] = true;
                            }
                          } else {
                            final newId = 'addr_${DateTime.now().millisecondsSinceEpoch}';
                            if (isDefault) {
                              for (var a in _addresses) {
                                a['isDefault'] = false;
                              }
                            }
                            _addresses.add({
                              'id': newId,
                              'alias': alias,
                              'icon': alias.toLowerCase().contains('trabajo')
                                  ? Icons.business_outlined
                                  : (alias.toLowerCase().contains('playa')
                                      ? Icons.beach_access_outlined
                                      : Icons.home_outlined),
                              'street': street,
                              'district': selectedDistrict,
                              'reference': referenceController.text.trim(),
                              'isDefault': isDefault || _addresses.isEmpty,
                            });
                          }
                        });

                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isEditing ? 'Dirección actualizada con éxito' : 'Nueva dirección agregada'),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Direcciones Guardadas', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: const Color(0xFF0F172A),
      ),
      body: _addresses.isEmpty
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
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                final addr = _addresses[index];
                final isDef = addr['isDefault'] == true;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDef ? Colors.orange : const Color(0xFFE2E8F0),
                      width: isDef ? 1.8 : 1.0,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDef ? const Color(0xFFFFEDD5) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(addr['icon'] as IconData, color: isDef ? Colors.orange : const Color(0xFF64748B), size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Row(
                                children: [
                                  Text(
                                    addr['alias'],
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                                  ),
                                  if (isDef) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('PRINCIPAL', style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, color: Color(0xFF64748B), size: 20),
                              onSelected: (val) {
                                if (val == 'default') {
                                  _setDefaultAddress(addr['id']);
                                } else if (val == 'edit') {
                                  _openAddressForm(addressToEdit: addr);
                                } else if (val == 'delete') {
                                  _deleteAddress(addr['id'], addr['alias']);
                                }
                              },
                              itemBuilder: (ctx) => [
                                if (!isDef)
                                  const PopupMenuItem(
                                    value: 'default',
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                                        SizedBox(width: 8),
                                        Text('Marcar principal'),
                                      ],
                                    ),
                                  ),
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined, color: Colors.orange, size: 18),
                                      SizedBox(width: 8),
                                      Text('Editar'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                      SizedBox(width: 8),
                                      Text('Eliminar', style: TextStyle(color: Colors.redAccent)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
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
                          const SizedBox(height: 6),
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
                                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: ElevatedButton.icon(
          onPressed: () => _openAddressForm(),
          icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
          label: const Text('Agregar Nueva Dirección', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}

