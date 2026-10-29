import 'package:flutter/material.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/shared_widgets/dialog_picker_form_field.dart';

class BecomeCourierScreen extends StatefulWidget {
  const BecomeCourierScreen({super.key});

  @override
  State<BecomeCourierScreen> createState() => _BecomeCourierScreenState();
}

class _BecomeCourierScreenState extends State<BecomeCourierScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers & variables for form fields
  final _fullNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _dobController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _departamentoController = TextEditingController(text: 'Lima');
  final _provinciaController = TextEditingController(text: 'Lima');
  final _distritoController = TextEditingController(text: 'Miraflores');
  String? _selectedVehicleType = 'Moto';
  final _licensePlateController = TextEditingController();
  final _driverLicenseController = TextEditingController();
  bool _hasHelmet = true;
  bool _hasThermalBag = true;
  String? _selectedWorkSchedule = 'Tiempo Completo';
  bool _agreedToTerms = false;
  bool _agreedToPrivacy = false;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  final List<String> _vehicleTypes = ['Moto', 'Bicicleta', 'Auto'];
  final List<String> _workSchedules = ['Tiempo Completo', 'Medio Tiempo', 'Fines de Semana'];

  @override
  void dispose() {
    _fullNameController.dispose();
    _dniController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _departamentoController.dispose();
    _provinciaController.dispose();
    _distritoController.dispose();
    _licensePlateController.dispose();
    _driverLicenseController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.white,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _submitCourierApplication() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden'), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_agreedToTerms || !_agreedToPrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe aceptar los términos y políticas para continuar.'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (!_hasThermalBag) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe contar con mochila térmica para repartos.'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.registerDriver(
        fullName: _fullNameController.text.trim(),
        dni: _dniController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        password: _passwordController.text,
        address: _addressController.text.trim(),
        distrito: _distritoController.text.trim(),
        provincia: _provinciaController.text.trim(),
        departamento: _departamentoController.text.trim(),
        vehicleType: _selectedVehicleType ?? 'Moto',
        licensePlate: _licensePlateController.text.trim().isNotEmpty ? _licensePlateController.text.trim() : null,
        hasHelmet: _hasHelmet,
        hasThermalBag: _hasThermalBag,
        workSchedule: _selectedWorkSchedule ?? 'Tiempo Completo',
        workZones: 'Lima Metropolitana (Miraflores, San Isidro, Surco, San Borja)',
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
                Icon(Icons.check_circle, color: Colors.greenAccent),
                SizedBox(width: 10),
                Text('¡Solicitud Enviada!', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              result['message'] ?? 'Tu solicitud de conductor fue recibida exitosamente.',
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
            : (result['message'] ?? 'Error desconocido al registrar conductor.');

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
        title: const Text('Ser Repartidor Perú Dash'),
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
              _buildSectionTitle('Información Personal'),
              _buildTextFormField(_fullNameController, 'Nombres completos', icon: Icons.person, hintText: 'Ingresa tu nombre completo'),
              _buildTextFormField(_dniController, 'DNI', keyboardType: TextInputType.number, maxLength: 8, icon: Icons.badge, hintText: 'Ingresa tu DNI (8 dígitos)'),
              _buildTextFormField(
                _dobController,
                'Fecha de nacimiento',
                readOnly: true,
                onTap: () => _selectDate(context),
                suffixIcon: Icons.calendar_today,
                hintText: 'Selecciona tu fecha de nacimiento',
              ),
              _buildTextFormField(_phoneController, 'Teléfono celular', keyboardType: TextInputType.phone, icon: Icons.phone, hintText: 'Ej. 987654321'),
              _buildTextFormField(_emailController, 'Email', isOptional: true, keyboardType: TextInputType.emailAddress, icon: Icons.email, hintText: 'Ingresa tu correo (opcional)'),
              _buildTextFormField(_passwordController, 'Contraseña', obscureText: true, icon: Icons.lock, hintText: 'Mínimo 8 caracteres, con letras y números'),
              _buildTextFormField(_confirmPasswordController, 'Confirmar Contraseña', obscureText: true, icon: Icons.lock_outline, hintText: 'Repite tu contraseña'),

              _buildSectionTitle('Dirección de Residencia'),
              _buildTextFormField(_addressController, 'Dirección', icon: Icons.home, hintText: 'Calle, Avenida, Número'),
              _buildTextFormField(_departamentoController, 'Departamento', icon: Icons.map, hintText: 'Ej. Lima'),
              _buildTextFormField(_provinciaController, 'Provincia', icon: Icons.location_city, hintText: 'Ej. Lima'),
              _buildTextFormField(_distritoController, 'Distrito', icon: Icons.location_on, hintText: 'Ej. Miraflores'),

              _buildSectionTitle('Información del Vehículo'),
              DialogPickerFormField(
                label: 'Tipo de Vehículo',
                value: _selectedVehicleType,
                items: _vehicleTypes,
                icon: Icons.two_wheeler,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedVehicleType = newValue;
                  });
                },
              ),
              if (_selectedVehicleType == 'Moto' || _selectedVehicleType == 'Auto') ...[
                _buildTextFormField(_licensePlateController, 'Número de Placa', icon: Icons.confirmation_number, hintText: 'Ej. 4521-7B'),
                _buildTextFormField(_driverLicenseController, 'Número de Licencia', icon: Icons.credit_card, hintText: 'Número de Brevete', isOptional: true),
              ],
              _buildCheckboxFormField('Cuento con casco reglamentario', _hasHelmet, (value) {
                setState(() => _hasHelmet = value ?? false);
              }),
              _buildCheckboxFormField('Cuento con mochila térmica para repartos', _hasThermalBag, (value) {
                setState(() => _hasThermalBag = value ?? false);
              }, isRequired: true),

              _buildSectionTitle('Disponibilidad'),
              DialogPickerFormField(
                label: 'Horario de Trabajo Deseado',
                value: _selectedWorkSchedule,
                items: _workSchedules,
                icon: Icons.access_time,
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedWorkSchedule = newValue;
                  });
                },
              ),

              _buildSectionTitle('Términos y Condiciones'),
              _buildCheckboxFormField('Acepto los Términos y Condiciones para Repartidores', _agreedToTerms, (value) {
                setState(() => _agreedToTerms = value ?? false);
              }, isRequired: true),
              _buildCheckboxFormField('Acepto la Política de Privacidad y Tratamiento de Datos', _agreedToPrivacy, (value) {
                setState(() => _agreedToPrivacy = value ?? false);
              }, isRequired: true),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitCourierApplication,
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
                    : const Text('Enviar Solicitud de Repartidor', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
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
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? suffixIcon,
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
            readOnly: readOnly,
            onTap: onTap,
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
              suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: Colors.grey[400]) : null,
              counterText: maxLength != null ? '' : null,
            ),
            validator: validator ?? (value) {
              if (!isOptional && (value == null || value.isEmpty)) {
                return 'Este campo es obligatorio';
              }
              if (label == 'Email' && value != null && !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Por favor ingresa un correo válido';
              }
              if (label == 'DNI' && value != null && (value.length != 8 || int.tryParse(value) == null)) {
                return 'El DNI debe tener 8 dígitos numéricos';
              }
              if (label == 'Contraseña' && value != null && (value.length < 8 || !RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value))) {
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
