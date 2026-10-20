import 'package:flutter/material.dart';
import 'package:peru_dash_app/customer_app/screens/register_business_screen.dart';
import 'package:peru_dash_app/customer_app/screens/become_courier_screen.dart';
import 'package:peru_dash_app/main_driver.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:peru_dash_app/services/api_service.dart';

import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';
import 'package:peru_dash_app/shared_widgets/live_tracking_map_widget.dart';

void main() {
  runApp(const CustomerApp());
}

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Andafast Delivery - Modo Light',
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: const BorderSide(color: Colors.orange, width: 1.5),
          ),
        ),
        useMaterial3: true,
      ),
      home: const CustomerHomePage(title: 'Bienvenido a Andafast Delivery!'),
    );
  }
}

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key, required this.title});

  final String title;

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _dniController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _loginEmailController = TextEditingController(text: 'cliente@perudash.pe');
  final _loginPasswordController = TextEditingController(text: '123456');

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => CustomerDashboardScreen(
            customerName: googleUser.displayName ?? 'Cliente',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acceso con Google completado en modo demo')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const CustomerDashboardScreen(
            customerName: 'Cliente Google Demo',
          ),
        ),
      );
    }
  }

  void _fillSampleRegistrationData() {
    setState(() {
      _nameController.text = 'Omar Vásquez';
      _dniController.text = '72849103';
      _emailController.text = 'omar.vasquez@ejemplo.pe';
      _phoneController.text = '987654321';
      _passwordController.text = 'password123';
      _confirmPasswordController.text = 'password123';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dniController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 10),
              Container(
                height: 90,
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 75,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'La super app de delivery ya está aquí',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _isLogin = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLogin ? Colors.orange : const Color(0xFFF1F5F9),
                        foregroundColor: _isLogin ? Colors.white : const Color(0xFF475569),
                        elevation: _isLogin ? 2 : 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                      ),
                      child: const Text('Ingresar'),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => setState(() => _isLogin = false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: !_isLogin ? Colors.orange : const Color(0xFFF1F5F9),
                        foregroundColor: !_isLogin ? Colors.white : const Color(0xFF475569),
                        elevation: !_isLogin ? 2 : 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      child: const Text('Registrarse'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Botón Demo Directo
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const CustomerDashboardScreen(
                          customerName: 'Omar Vásquez (Demo)',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.flash_on, color: Colors.white),
                  label: const Text(
                    '⚡ Acceso Rápido Demo (Cliente)',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              if (_isLogin) _buildLoginForm(context) else _buildRegistrationForm(context),
              const SizedBox(height: 20),
              const Text(
                'o continúa con',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _handleGoogleSignIn,
                icon: const FaIcon(FontAwesomeIcons.google, color: Colors.white, size: 18),
                label: const Text('Continuar con Google'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDB4437),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
              _buildBottomLink(context, 'Registrar mi negocio', 'Empieza a vender en Andafast', Icons.store),
              const SizedBox(height: 12),
              _buildBottomLink(context, 'Ser repartidor en Andafast', 'Genera ingresos repartiendo', Icons.delivery_dining),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Correo electrónico', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'cliente@perudash.pe',
              prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa tu correo electrónico';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Por favor ingresa un correo válido';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          const Text('Contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginPasswordController,
            obscureText: true,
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
            onPressed: () async {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                final result = await ApiService.login(
                  identifier: _loginEmailController.text,
                  password: _loginPasswordController.text,
                  userType: 'customer',
                );

                if (!context.mounted) return;

                if (result['success'] == true) {
                  final user = result['data']?['user'];
                  String customerName = 'Cliente';
                  if (user is Map) {
                    customerName = user['name']?.toString() ?? user['full_name']?.toString() ?? 'Cliente';
                  }
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => CustomerDashboardScreen(customerName: customerName),
                    ),
                  );
                } else {
                  // Fallback amigable para demostraciones
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Servidor no disponible (${result['message']}). Ingresando en modo demo.'),
                      backgroundColor: Colors.orange[800],
                    ),
                  );
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const CustomerDashboardScreen(customerName: 'Cliente Demo'),
                    ),
                  );
                }
              }
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Ingresar'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _fillSampleRegistrationData,
                icon: const Icon(Icons.auto_fix_high, size: 16, color: Colors.orange),
                label: const Text('🪄 Autollenar Demo', style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Text('Nombre completo', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Ingresa tu nombre',
              prefixIcon: Icon(Icons.person_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value == null || value.isEmpty) ? 'Ingresa tu nombre' : null,
          ),
          const SizedBox(height: 12),
          const Text('DNI', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _dniController,
            keyboardType: TextInputType.number,
            maxLength: 8,
            decoration: const InputDecoration(
              hintText: '8 dígitos',
              prefixIcon: Icon(Icons.assignment_ind, color: Color(0xFF64748B)),
              counterText: "",
            ),
            validator: (value) => (value == null || value.length != 8) ? 'El DNI debe tener 8 dígitos' : null,
          ),
          const SizedBox(height: 12),
          const Text('Correo electrónico', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'correo@ejemplo.pe',
              prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value == null || !value.contains('@')) ? 'Correo no válido' : null,
          ),
          const SizedBox(height: 12),
          const Text('Número de teléfono', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '999 888 777',
              prefixIcon: Padding(
                padding: EdgeInsets.all(15.0),
                child: Text('+51', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ),
            ),
            validator: (value) => (value == null || value.length < 9) ? 'Número no válido' : null,
          ),
          const SizedBox(height: 12),
          const Text('Contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Contraseña segura',
              prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value == null || value.length < 6) ? 'Mínimo 6 caracteres' : null,
          ),
          const SizedBox(height: 12),
          const Text('Confirmar contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Confirma tu contraseña',
              prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value != _passwordController.text) ? 'Las contraseñas no coinciden' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              FocusScope.of(context).unfocus();
              if (_formKey.currentState!.validate()) {
                final result = await ApiService.registerCustomer(
                  fullName: _nameController.text,
                  email: _emailController.text,
                  password: _passwordController.text,
                  phone: _phoneController.text,
                );

                if (!context.mounted) return;

                final clientName = _nameController.text.isNotEmpty ? _nameController.text : 'Nuevo Usuario';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['success'] == true
                        ? '¡Cuenta creada con éxito! Bienvenido a Andafast'
                        : 'Registro completado en modo demostración'),
                    backgroundColor: Colors.green[700],
                  ),
                );

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => CustomerDashboardScreen(customerName: clientName),
                  ),
                );
              }
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Crear cuenta'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomLink(BuildContext context, String title, String subtitle, IconData icon) {
    return InkWell(
      onTap: () {
        if (title == 'Registrar mi negocio') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterBusinessScreen()),
          );
        } else if (title == 'Ser repartidor en Andafast') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BecomeCourierScreen()),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.orange, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 14)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFF94A3B8), size: 14),
          ],
        ),
      ),
    );
  }
}



import "package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_home_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_orders_screen.dart";
import "package:peru_dash_app/features/customer/screens/customer_profile_screen.dart";
import "package:peru_dash_app/models/demo_product.dart";
import "package:peru_dash_app/models/demo_store.dart";
import "package:peru_dash_app/models/active_order.dart";

export "package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart";
export "package:peru_dash_app/features/customer/screens/customer_home_screen.dart";
export "package:peru_dash_app/features/customer/screens/customer_orders_screen.dart";
export "package:peru_dash_app/features/customer/screens/customer_profile_screen.dart";
export "package:peru_dash_app/models/demo_product.dart";
export "package:peru_dash_app/models/demo_store.dart";
export "package:peru_dash_app/models/active_order.dart";
