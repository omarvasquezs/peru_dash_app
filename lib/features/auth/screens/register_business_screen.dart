import 'package:flutter/material.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/shared_widgets/dialog_picker_form_field.dart';

class RegisterBusinessScreen extends StatefulWidget {
  const RegisterBusinessScreen({super.key});

  @override
  State<RegisterBusinessScreen> createState() => _RegisterBusinessScreenState();
}

class _RegisterBusinessScreenState extends State<RegisterBusinessScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final _businessNameController = TextEditingController();
  final _rucController = TextEditingController();
  String? _selectedBusinessType = 'Restaurante';
  final _businessDescriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _departamentoController = TextEditingController(text: 'Lima');
  final _provinciaController = TextEditingController(text: 'Lima');
  final _distritoController = TextEditingController(text: 'San Isidro');
  final _locationReferenceController = TextEditingController();
  final _legalRepController = TextEditingController();
  final _legalRepDniController = TextEditingController();
  bool _agreedToTerms = false;
  bool _agreedToPrivacy = false;

  bool _isLoading = false;

  final List<String> _businessTypes = ['Restaurante', 'Farmacia', 'Supermercado', 'Tienda', 'Otro'];

  @override
  void dispose() {
    _businessNameController.dispose();
    _rucController.dispose();
    _businessDescriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _addressController.dispose();
    _departamentoController.dispose();
    _provinciaController.dispose();
    _distritoController.dispose();
    _locationReferenceController.dispose();
    _legalRepController.dispose();
    _legalRepDniController.dispose();
    super.dispose();
  }

  Future<void> _submitBusinessApplication() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_agreedToTerms || !_agreedToPrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe aceptar los términos y políticas para continuar.'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final operatingHours = {
        'monday': {'open': '08:00', 'close': '22:00'},
        'tuesday': {'open': '08:00', 'close': '22:00'},
        'wednesday': {'open': '08:00', 'close': '22:00'},
        'thursday': {'open': '08:00', 'close': '22:00'},
        'friday': {'open': '08:00', 'close': '23:00'},
        'saturday': {'open': '08:00', 'close': '23:00'},
        'sunday': {'open': '09:00', 'close': '21:00'},
      };

      final result = await ApiService.registerBusiness(
        businessName: _businessNameController.text.trim(),
        ruc: _rucController.text.trim(),
        businessType: _selectedBusinessType ?? 'Restaurante',
        legalRepresentativeName: _legalRepController.text.trim(),
        legalRepresentativeDni: _legalRepDniController.text.trim(),
        addressStreet: _addressController.text.trim(),
        addressDistrict: _distritoController.text.trim(),
        addressProvince: _provinciaController.text.trim(),
        addressDepartment: _departamentoController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        corporateEmail: _emailController.text.trim(),
        password: _passwordController.text.trim().isNotEmpty ? _passwordController.text.trim() : 'Password123!',
        operatingHours: operatingHours,
        agreedToTerms: _agreedToTerms,
        agreedToPrivacy: _agreedToPrivacy,
      );

      if (!mounted) return;

      if (result['success']) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            title: const Row(
              children: [
                Icon(Icons.storefront, color: Colors.greenAccent),
                SizedBox(width: 10),
                Text('¡Negocio Registrado!', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              result['message'] ?? 'Tu comercio aliado ha sido registrado para revisión con éxito.',
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      } else {
        final errorMsg = result['errors'] is Map && (result['errors'] as Map).isNotEmpty
            ? (result['errors'] as Map).values.map((v) => v is List ? v.join('\n') : v.toString()).join('\n')
            : (result['message'] ?? 'Error desconocido al afiliar el negocio.');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Afiliar mi Negocio - Perú Dash'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFF1A202C),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildSectionTitle('Información del Negocio'),
              _buildTextFormField(_businessNameController, 'Nombre Comercial', icon: Icons.store, hintText: 'Ej. Pollería El Sabrosón'),
              _buildTextFormField(
                _rucController,
                'RUC',
                keyboardType: TextInputType.number,
                maxLength: 11,
                icon: Icons.confirmation_number,
                hintText: '11 dígitos numéricos',
                validator: (val) {
                  if (val == null || val.isEmpty) return 'El RUC es obligatorio';
                  if (val.length != 11 || int.tryParse(val) == null) return 'El RUC debe tener 11 dígitos numéricos';
                  return null;
                },
              ),
              DialogPickerFormField(
                label: 'Tipo de Negocio',
                value: _selectedBusinessType,
                items: _businessTypes,
                icon: Icons.category,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedBusinessType = newValue;
                  });
                },
              ),
              _buildTextFormField(_businessDescriptionController, 'Descripción del Negocio', isOptional: true, maxLines: 3, icon: Icons.description, hintText: 'Breve reseña de productos o especialidad'),

              _buildSectionTitle('Representante Legal'),
              _buildTextFormField(_legalRepController, 'Nombre del Representante', icon: Icons.person_outline, hintText: 'Nombres y Apellidos'),
              _buildTextFormField(
                _legalRepDniController,
                'DNI del Representante Legal',
                keyboardType: TextInputType.number,
                maxLength: 8,
                icon: Icons.badge,
                hintText: '8 dígitos',
                validator: (val) {
                  if (val == null || val.isEmpty) return 'El DNI del representante es obligatorio';
                  if (val.length != 8 || int.tryParse(val) == null) return 'El DNI debe tener 8 dígitos';
                  return null;
                },
              ),

              _buildSectionTitle('Datos de Contacto & Acceso'),
              _buildTextFormField(_phoneController, 'Teléfono del Negocio', keyboardType: TextInputType.phone, icon: Icons.phone, hintText: 'Ej. 987654321 o 014567890'),
              _buildTextFormField(_emailController, 'Correo Corporativo', keyboardType: TextInputType.emailAddress, icon: Icons.email, hintText: 'contacto@tucomercio.pe'),
              _buildTextFormField(_passwordController, 'Contraseña para la Cuenta', obscureText: true, icon: Icons.lock, hintText: 'Mínimo 8 caracteres, con letras y números'),

              _buildSectionTitle('Ubicación del Local'),
              _buildTextFormField(_addressController, 'Dirección (Calle y Número)', icon: Icons.location_on, hintText: 'Ej. Av. Larco 1234'),
              _buildTextFormField(_departamentoController, 'Departamento', icon: Icons.map, hintText: 'Ej. Lima'),
              _buildTextFormField(_provinciaController, 'Provincia', icon: Icons.location_city, hintText: 'Ej. Lima'),
              _buildTextFormField(_distritoController, 'Distrito', icon: Icons.navigation, hintText: 'Ej. San Isidro'),
              _buildTextFormField(_locationReferenceController, 'Referencia', isOptional: true, icon: Icons.bookmark_border, hintText: 'Cerca a Ovalo Gutiérrez'),

              _buildSectionTitle('Términos y Condiciones'),
              _buildCheckboxFormField('Acepto los Términos y Condiciones Comerciales', _agreedToTerms, (value) {
                setState(() => _agreedToTerms = value ?? false);
              }, isRequired: true),
              _buildCheckboxFormField('Acepto la Política de Privacidad y Tratamiento de Datos', _agreedToPrivacy, (value) {
                setState(() => _agreedToPrivacy = value ?? false);
              }, isRequired: true),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitBusinessApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Enviar Solicitud de Negocio', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Text(
        title,
        style: const TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextFormField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    bool isOptional = false,
    int? maxLength,
    IconData? icon,
    String? hintText,
    int maxLines = 1,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label + (isOptional ? ' (Opcional)' : ''),
            style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 15),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            maxLines: maxLines,
            obscureText: obscureText,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.grey[500]),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Colors.orange),
              ),
              prefixIcon: icon != null ? Icon(icon, color: Colors.grey[400]) : null,
              counterText: maxLength != null ? '' : null,
            ),
            validator: validator ?? (value) {
              if (!isOptional && (value == null || value.isEmpty)) {
                return 'Este campo es obligatorio';
              }
              if (label == 'Correo Corporativo' && value != null && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Por favor ingresa un correo válido';
              }
              if (label == 'Contraseña para la Cuenta' && value != null && (value.length < 8 || !RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value))) {
                return 'Mínimo 8 caracteres, con letras y números';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxFormField(String title, bool value, ValueChanged<bool?> onChanged, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: FormField<bool>(
        initialValue: value,
        validator: (val) {
          if (isRequired && (val == null || !val)) {
            return 'Debe seleccionar esta opción';
          }
          return null;
        },
        builder: (FormFieldState<bool> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckboxListTile(
                title: Text(title, style: const TextStyle(color: Colors.white70)),
                value: value,
                onChanged: (newValue) {
                  onChanged(newValue);
                  field.didChange(newValue);
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Colors.orange,
                checkColor: Colors.white,
                tileColor: Colors.transparent,
                contentPadding: EdgeInsets.zero,
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Text(
                    field.errorText!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
