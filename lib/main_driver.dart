import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:peru_dash_app/features/driver/screens/driver_dashboard_screen.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/shared_widgets/dialog_picker_form_field.dart';
import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';

export 'package:peru_dash_app/features/driver/screens/driver_dashboard_screen.dart';
export 'package:peru_dash_app/features/driver/screens/available_orders_screen.dart';
export 'package:peru_dash_app/features/driver/screens/delivery_history_screen.dart';
export 'package:peru_dash_app/features/driver/screens/driver_profile_screen.dart';

void main() {
  runApp(const DriverApp());
}

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Driver App',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ResponsiveMobileFrame(child: child ?? const SizedBox.shrink()),
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF0F172A),
          elevation: 0.5,
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF0F172A)),
          bodyMedium: TextStyle(color: Color(0xFF334155)),
          headlineLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
          titleLarge: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: const BorderSide(color: Colors.orange),
          ),
        ),
        useMaterial3: true,
      ),
      home: const DriverHomePage(title: 'Bienvenido a Andafast Driver!'), // Updated title, assuming similar for driver
    );
  }
}

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key, required this.title});

  final String title;

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  bool _isLogin = true;
  bool _isLoading = false;

  // Controllers & variables for registration form (copied from become_courier_screen)
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _dniController = TextEditingController();
  final _dobController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _departamentoController = TextEditingController();
  final _provinciaController = TextEditingController();
  final _distritoController = TextEditingController();
  String? _selectedVehicleType;
  final _licensePlateController = TextEditingController();
  bool _hasHelmet = false;
  bool _hasThermalBag = false;
  String? _selectedWorkSchedule;
  bool _agreedToTerms = false;
  bool _agreedToPrivacy = false;
  final List<String> _vehicleTypes = ['Moto', 'Bicicleta', 'Auto'];
  final List<String> _workSchedules = ['Tiempo Completo', 'Medio Tiempo', 'Fines de Semana'];
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Place these at the top of _DriverHomePageState
  final _loginIdentifierController = TextEditingController(text: 'conductor@perudash.pe');
  final _loginPasswordController = TextEditingController(text: '123456');

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.socialLogin(
        provider: 'google',
        providerId: 'google_driver_${DateTime.now().millisecondsSinceEpoch}',
        email: 'conductor.google@perudash.pe',
        name: 'Carlos Mendoza (Google Driver)',
        userType: 'driver',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      final user = res['data']?['user'];
      final driverName = user?['name']?.toString() ?? 'Carlos Mendoza';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Conductor autenticado con Google ($driverName)! Validado en BD'),
          backgroundColor: Colors.green[700],
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DriverDashboardScreen(driverName: driverName),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en login con Google: $e'), backgroundColor: Colors.red[700]),
      );
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.socialLogin(
        provider: 'facebook',
        providerId: 'fb_driver_${DateTime.now().millisecondsSinceEpoch}',
        email: 'conductor.facebook@perudash.pe',
        name: 'Carlos Mendoza (Facebook Driver)',
        userType: 'driver',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      final user = res['data']?['user'];
      final driverName = user?['name']?.toString() ?? 'Carlos Mendoza';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Conductor autenticado con Facebook ($driverName)! Validado en BD'),
          backgroundColor: const Color(0xFF1877F2),
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DriverDashboardScreen(driverName: driverName),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en login con Facebook: $e'), backgroundColor: Colors.red[700]),
      );
    }
  }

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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _loginIdentifierController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.white,
              onSurface: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  void _fillSampleDriverData() {
    setState(() {
      _fullNameController.text = 'Carlos Mendoza Quispe';
      _dniController.text = '47829104';
      _dobController.text = '14/08/1996';
      _phoneController.text = '987123456';
      _emailController.text = 'carlos.mendoza@perudash.pe';
      _passwordController.text = 'password123';
      _confirmPasswordController.text = 'password123';
      _addressController.text = 'Calle Los Pinos 142';
      _distritoController.text = 'Miraflores';
      _provinciaController.text = 'Lima';
      _departamentoController.text = 'Lima';
      _selectedVehicleType = 'Moto';
      _licensePlateController.text = '4521-7B';
      _hasHelmet = true;
      _hasThermalBag = true;
      _selectedWorkSchedule = 'Tiempo Completo';
      _agreedToTerms = true;
      _agreedToPrivacy = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 100,
                margin: const EdgeInsets.symmetric(vertical: 30),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/logo_driver.png',
                  height: 80,
                ),
              ),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                'La super app de delivery ya esta aquí!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _isLogin = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLogin ? Colors.orange : const Color(0xFFE2E8F0),
                        foregroundColor: _isLogin ? Colors.white : const Color(0xFF475569),
                        elevation: _isLogin ? 2 : 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            bottomLeft: Radius.circular(8),
                          ),
                        ),
                      ),
                      child: const Text('Ingresar', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _isLogin = false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: !_isLogin ? Colors.orange : const Color(0xFFE2E8F0),
                        foregroundColor: !_isLogin ? Colors.white : const Color(0xFF475569),
                        elevation: !_isLogin ? 2 : 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                      ),
                      child: const Text('Registrarse', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Botón Demo Directo Conductor
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF059669), Color(0xFF10B981)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const DriverDashboardScreen(
                          driverName: 'Carlos Mendoza (Demo)',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.flash_on, color: Colors.white),
                  label: const Text(
                    '⚡ Acceso Rápido Demo (Repartidor)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              if (_isLogin) _buildDriverLoginForm(context) else _buildDriverRegistrationForm(context),
              const SizedBox(height: 20),
              Text(
                'o continúa con',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              // Social login: Google & Facebook
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _handleGoogleSignIn,
                      icon: const FaIcon(FontAwesomeIcons.google, color: Colors.white, size: 16),
                      label: const Text('Google', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDB4437),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _handleFacebookSignIn,
                      icon: const FaIcon(FontAwesomeIcons.facebookF, color: Colors.white, size: 16),
                      label: const Text('Facebook', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1877F2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriverLoginForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner interactivo con credenciales de prueba listas para usar
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.badge_outlined, color: Colors.orange, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Credenciales de Conductor / Repartidor (BD):',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '• Correo: repartidor@perudash.pe (o conductor@perudash.pe)\n• Teléfono: 987654322 (o 987123456)\n• Contraseña: 123456',
                  style: TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.35),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _loginIdentifierController.text = 'repartidor@perudash.pe';
                          _loginPasswordController.text = '123456';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt, size: 14, color: Colors.orange),
                            SizedBox(width: 4),
                            Text(
                              'Cargar: repartidor@perudash.pe',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _loginIdentifierController.text = 'conductor@perudash.pe';
                          _loginPasswordController.text = '123456';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt, size: 14, color: Colors.orange),
                            SizedBox(width: 4),
                            Text(
                              'Cargar: conductor@perudash.pe',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Text(
            'Número de teléfono o Correo del Conductor',
            style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _loginIdentifierController,
            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15),
            decoration: const InputDecoration(
              hintText: 'repartidor@perudash.pe o 987654322',
              prefixIcon: Icon(Icons.person_pin_circle_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa tu número o correo';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          const Text(
            'Contraseña',
            style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _loginPasswordController,
            obscureText: true,
            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15),
            decoration: const InputDecoration(
              hintText: '••••••••',
              prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa tu contraseña';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus(); // Hide keyboard
                    if (_formKey.currentState!.validate()) {
                      setState(() => _isLoading = true);
                      final result = await ApiService.login(
                        identifier: _loginIdentifierController.text.trim(),
                        password: _loginPasswordController.text,
                        userType: 'driver',
                      );

                      if (!context.mounted) return;
                      setState(() => _isLoading = false);

                      if (result['success'] == true) {
                        final user = result['data']?['user'];
                        String driverName = 'Conductor';
                        if (user is Map) {
                          driverName = user['name']?.toString() ?? user['full_name']?.toString() ?? 'Conductor';
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡Bienvenido Conductor, $driverName! Validado en BD.'),
                            backgroundColor: Colors.green[700],
                          ),
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => DriverDashboardScreen(driverName: driverName),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message'] ?? 'Credenciales no válidas en la base de datos.'),
                            backgroundColor: Colors.red[700],
                            duration: const Duration(seconds: 4),
                            action: SnackBarAction(
                              label: 'Entrar Demo',
                              textColor: Colors.white,
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => const DriverDashboardScreen(driverName: 'Carlos Mendoza (Demo)'),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      }
                    }
                  },
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Ingresar como Conductor'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverRegistrationForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle('Información Personal'),
              TextButton.icon(
                onPressed: _fillSampleDriverData,
                icon: const Icon(Icons.auto_fix_high, size: 16, color: Colors.orange),
                label: const Text('🪄 Autollenar Demo', style: TextStyle(color: Colors.orange, fontSize: 13)),
              ),
            ],
          ),
          _buildTextFormField(_fullNameController, 'Nombres completos', icon: Icons.person, hintText: 'Ingresa tu nombre'),
          _buildTextFormField(_dniController, 'DNI', keyboardType: TextInputType.number, maxLength: 8, icon: Icons.badge, hintText: 'Ingresa tu DNI'),
          _buildTextFormField(
            _dobController,
            'Fecha de nacimiento',
            readOnly: true,
            onTap: () => _selectDate(context),
            suffixIcon: Icons.calendar_today,
            hintText: 'Selecciona tu fecha de nacimiento',
          ),
          _buildTextFormField(_phoneController, 'Teléfono celular', keyboardType: TextInputType.phone, icon: Icons.phone, hintText: 'Ingresa tu teléfono (SMS)'),
          _buildTextFormField(
            _emailController,
            'Email',
            isOptional: true,
            keyboardType: TextInputType.emailAddress,
            icon: Icons.email,
            hintText: 'Ingresa tu correo (opcional)',
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              if (!value.contains('@')) return 'Ingresa un correo válido';
              return null;
            },
          ),
          _buildTextFormField(_passwordController, 'Contraseña',
            icon: Icons.lock_outline,
            hintText: 'Crea una contraseña segura',
            keyboardType: TextInputType.visiblePassword,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa una contraseña';
              }
              if (value.length < 6) {
                return 'La contraseña debe tener al menos 6 caracteres';
              }
              return null;
            },
          ),
          _buildTextFormField(_confirmPasswordController, 'Repetir Contraseña',
            icon: Icons.lock_outline,
            hintText: 'Repite la contraseña',
            keyboardType: TextInputType.visiblePassword,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor repite la contraseña';
              }
              if (value != _passwordController.text) {
                return 'Las contraseñas no coinciden';
              }
              return null;
            },
          ),
          _buildTextFormField(_addressController, 'Dirección de domicilio', icon: Icons.home, hintText: 'Ingresa tu dirección'),
          _buildTextFormField(_distritoController, 'Distrito', icon: Icons.location_city, hintText: 'Ingresa tu distrito'),
          _buildTextFormField(_provinciaController, 'Provincia', icon: Icons.location_city, hintText: 'Ingresa tu provincia'),
          _buildTextFormField(_departamentoController, 'Departamento', icon: Icons.location_city, hintText: 'Ingresa tu departamento'),

          _buildSectionTitle('Vehículo y Equipamiento'),
          DialogPickerFormField(
            label: 'Tipo de vehículo',
            value: _selectedVehicleType,
            items: _vehicleTypes,
            onChanged: (value) {
              setState(() {
                _selectedVehicleType = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) return 'Este campo es obligatorio';
              return null;
            },
          ),
          if (_selectedVehicleType == 'Moto' || _selectedVehicleType == 'Auto')
            _buildTextFormField(_licensePlateController, 'Placa del vehículo', icon: Icons.traffic, hintText: 'Ingresa la placa del vehículo'),
          _buildCheckboxFormField('Tengo Casco de seguridad (si aplica)', _hasHelmet, (value) {
            setState(() {
              _hasHelmet = value!;
            });
          }),
          _buildCheckboxFormField('Tengo Mochila térmica/delivery bag', _hasThermalBag, (value) {
            setState(() {
              _hasThermalBag = value!;
            });
          }, isRequired: true),

          _buildSectionTitle('Disponibilidad'),
          _buildTextFormField(
            TextEditingController(),
            'Zonas donde puede trabajar',
            maxLines: 3,
            icon: Icons.map,
            hintText: 'Describe las zonas donde puedes trabajar',
          ),
          DialogPickerFormField(
            label: 'Disponibilidad horaria',
            value: _selectedWorkSchedule,
            items: _workSchedules,
            onChanged: (value) {
              setState(() {
                _selectedWorkSchedule = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) return 'Este campo es obligatorio';
              return null;
            },
          ),

          _buildSectionTitle('Información Adicional (Simplificado)'),
          const Text(
            'Documentos como SOAT, Licencia de Conducir, Antecedentes y Datos Bancarios se solicitarán posteriormente.',
            style: TextStyle(color: Color(0xFF64748B), fontStyle: FontStyle.italic, fontSize: 12),
          ),
          const SizedBox(height: 20),

          _buildSectionTitle('Términos y Condiciones'),
          _buildCheckboxFormField('Acepto los Términos y Condiciones para Repartidores', _agreedToTerms, (value) {
            setState(() {
              _agreedToTerms = value!;
            });
          }, isRequired: true),
          _buildCheckboxFormField('Acepto la Política de Privacidad y Tratamiento de Datos', _agreedToPrivacy, (value) {
            setState(() {
              _agreedToPrivacy = value!;
            });
          }, isRequired: true),

          const SizedBox(height: 30),          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                if (!_agreedToTerms || !_agreedToPrivacy) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Debe aceptar los términos y políticas.')),
                  );
                  return;
                }
                if (!_hasThermalBag) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Debe contar con mochila térmica.')),
                  );
                  return;
                }
                
                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return const AlertDialog(
                      content: Row(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 20),
                          Text("Enviando solicitud..."),
                        ],
                      ),
                    );
                  },
                );

                // Submit driver registration
                final result = await ApiService.registerDriver(
                  fullName: _fullNameController.text,
                  dni: _dniController.text,
                  dateOfBirth: _dobController.text,
                  phone: _phoneController.text,
                  email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
                  password: _passwordController.text,
                  address: _addressController.text,
                  distrito: _distritoController.text,
                  provincia: _provinciaController.text,
                  departamento: _departamentoController.text,
                  vehicleType: _selectedVehicleType!,
                  licensePlate: _licensePlateController.text.isEmpty ? null : _licensePlateController.text,
                  hasHelmet: _hasHelmet,
                  hasThermalBag: _hasThermalBag,
                  workSchedule: _selectedWorkSchedule!,
                );

                // Hide loading indicator
                if (!context.mounted) return;
                Navigator.of(context).pop();

                // Show result
                if (result['success']) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('¡Éxito!'),
                        content: Text(result['message']),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              // Reset form or navigate to login
                              setState(() {
                                _isLogin = true;
                              });
                            },
                            child: const Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Error'),
                        content: Text(result['message']),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text('Enviar Solicitud', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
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
            style: const TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 14),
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
            style: const TextStyle(color: Color(0xFF0F172A), fontSize: 15),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Colors.orange, width: 2),
              ),
              prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF64748B)) : null,
              suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: const Color(0xFF64748B)) : null,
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
          if (isRequired && !val!) {
            return 'Debe seleccionar esta opción';
          }
          return null;
        },
        builder: (FormFieldState<bool> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckboxListTile(
                title: Text(title, style: const TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w500)),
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

