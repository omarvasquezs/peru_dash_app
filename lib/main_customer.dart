import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:peru_dash_app/customer_app/screens/register_business_screen.dart';
import 'package:peru_dash_app/customer_app/screens/become_courier_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart';
import 'package:peru_dash_app/features/vendor/screens/vendor_products_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';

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
  bool _isLoading = false;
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
    setState(() => _isLoading = true);
    try {
      String email = 'cliente.google@gmail.com';
      String name = 'Cliente Google Demo';
      String providerId = 'google_109283746';
      String? avatar;

      try {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser != null) {
          email = googleUser.email;
          name = googleUser.displayName ?? name;
          providerId = googleUser.id;
          avatar = googleUser.photoUrl;
        }
      } catch (_) {
        // En emulador sin Google Play Services continúa con simulación vinculada a BD
      }

      // Registro o login social sincronizado con Laravel y base de datos
      final res = await ApiService.socialLogin(
        provider: 'google',
        providerId: providerId,
        email: email,
        name: name,
        avatar: avatar,
        userType: 'customer',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        final user = res['data']?['user'];
        final displayName = user?['name']?.toString() ?? name;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Bienvenido con Google, $displayName! Validado en BD'),
            backgroundColor: Colors.green[700],
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => CustomerDashboardScreen(customerName: displayName),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Aviso: ${res['message']} (Ingresando con perfil demo)'),
            backgroundColor: Colors.orange[800],
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => CustomerDashboardScreen(customerName: name),
          ),
        );
      }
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
      const email = 'cliente.facebook@perudash.pe';
      const name = 'Cliente Facebook Demo';
      final providerId = 'fb_${DateTime.now().millisecondsSinceEpoch}';

      // Registro o login social con Facebook en Laravel BD
      final res = await ApiService.socialLogin(
        provider: 'facebook',
        providerId: providerId,
        email: email,
        name: name,
        userType: 'customer',
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        final user = res['data']?['user'];
        final displayName = user?['name']?.toString() ?? name;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Bienvenido con Facebook, $displayName! Validado en BD'),
            backgroundColor: const Color(0xFF1877F2),
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => CustomerDashboardScreen(customerName: displayName),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Aviso: ${res['message']} (Ingresando con perfil demo)'),
            backgroundColor: Colors.orange[800],
          ),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const CustomerDashboardScreen(customerName: 'Cliente Facebook'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error en login con Facebook: $e'), backgroundColor: Colors.red[700]),
      );
    }
  }

  void _fillSampleRegistrationData({bool withEmail = true}) {
    setState(() {
      _nameController.text = 'Omar Vásquez';
      _dniController.text = '72849103';
      _emailController.text = withEmail ? 'omar.vasquez@ejemplo.pe' : '';
      _phoneController.text = '987654321';
      _passwordController.text = 'password123';
      _confirmPasswordController.text = 'password123';
    });
  }

  Future<void> _showSmsReceivedDialog(BuildContext context, Map<String, dynamic> smsData, String clientName) async {
    final message = smsData['message']?.toString() ?? 'Tu cuenta ha sido activada en Perú Dash.';
    final code = smsData['verification_code']?.toString() ?? '123456';
    final phone = smsData['phone_number']?.toString() ?? _phoneController.text.trim();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sms, color: Color(0xFF2563EB), size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'MENSAJE DE TEXTO (SMS) ENTRANTE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('AHORA', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('De: ', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    const Text('Perú Dash SMS ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const Spacer(),
                    Text('Para: +51 $phone', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CÓDIGO SMS GENERADO:', style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                                Text(
                                  code,
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.orange, letterSpacing: 4),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20, color: Colors.orange),
                              tooltip: 'Copiar código',
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: code));
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  const SnackBar(
                                    content: Text('Código SMS copiado al portapapeles'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(Icons.check_circle, size: 16, color: Color(0xFF10B981)),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Contacto y SMS registrados en la BD del Administrador (MariaDB)',
                        style: TextStyle(fontSize: 11, color: Color(0xFF047857), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Continuar a Perú Dash', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ],
            ),
          ),
        );
      },
    );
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
              const SizedBox(height: 24),
              _buildBottomLink(
                context,
                'Portal de Proveedor',
                'Publica tus platos y gestiona tu menú en vivo',
                Icons.restaurant_menu,
                isHighlight: true,
              ),
              const SizedBox(height: 10),
              _buildBottomLink(context, 'Registrar mi negocio', 'Empieza a vender en Andafast', Icons.store),
              const SizedBox(height: 10),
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
          const Text('Celular o Correo electrónico', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginEmailController,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              hintText: '999888777 o cliente@perudash.pe',
              prefixIcon: Icon(Icons.person_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Por favor ingresa tu número de celular o correo';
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
            onPressed: _isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState!.validate()) {
                      setState(() => _isLoading = true);
                      final result = await ApiService.login(
                        identifier: _loginEmailController.text.trim(),
                        password: _loginPasswordController.text,
                        userType: 'customer',
                      );

                      if (!context.mounted) return;
                      setState(() => _isLoading = false);

                      if (result['success'] == true) {
                        final user = result['data']?['user'];
                        String customerName = 'Cliente';
                        if (user is Map) {
                          customerName = user['name']?.toString() ?? user['full_name']?.toString() ?? 'Cliente';
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡Bienvenido, $customerName! Sesión validada con éxito.'),
                            backgroundColor: Colors.green[700],
                          ),
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => CustomerDashboardScreen(customerName: customerName),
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
                                    builder: (context) => const CustomerDashboardScreen(customerName: 'Cliente Demo'),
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
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _fillSampleRegistrationData(withEmail: false),
                icon: const Icon(Icons.phone_android, size: 15, color: Colors.orange),
                label: const Text('🪄 Solo Celular', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              TextButton.icon(
                onPressed: () => _fillSampleRegistrationData(withEmail: true),
                icon: const Icon(Icons.mark_email_read, size: 15, color: Color(0xFF0284C7)),
                label: const Text('🪄 Celular + Email', style: TextStyle(color: Color(0xFF0284C7), fontSize: 12, fontWeight: FontWeight.bold)),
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
          Row(
            children: [
              const Text('Número de celular', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('SMS Obligatorio', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '999 888 777',
              helperText: 'Recibirás un SMS de confirmación y alimentará la BD',
              prefixIcon: Padding(
                padding: EdgeInsets.all(15.0),
                child: Text('+51', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 9) {
                return 'Ingresa un número de celular de al menos 9 dígitos';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Correo electrónico', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('Opcional', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'correo@ejemplo.pe (opcional)',
              helperText: 'Opcional. Si no tienes correo, déjalo en blanco.',
              prefixIcon: Icon(Icons.email_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                return 'Correo no válido o déjalo en blanco';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          const Text('DNI (8 dígitos)', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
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
            onPressed: _isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState!.validate()) {
                      setState(() => _isLoading = true);
                      final result = await ApiService.registerCustomer(
                        fullName: _nameController.text.trim(),
                        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
                        password: _passwordController.text,
                        phone: _phoneController.text.trim(),
                      );

                      if (!context.mounted) return;
                      setState(() => _isLoading = false);

                      if (result['success'] == true) {
                        final clientName = _nameController.text.isNotEmpty ? _nameController.text : 'Nuevo Usuario';
                        final smsData = result['data'] is Map ? (result['data']['sms'] as Map?) : null;

                        if (smsData != null) {
                          await _showSmsReceivedDialog(context, Map<String, dynamic>.from(smsData), clientName);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('¡Cuenta registrada en BD con éxito! Bienvenido, $clientName.'),
                              backgroundColor: Colors.green[700],
                            ),
                          );
                        }

                        if (!context.mounted) return;
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => CustomerDashboardScreen(customerName: clientName),
                          ),
                        );
                      } else {
                        final errorMsg = result['errors'] is Map && (result['errors'] as Map).isNotEmpty
                            ? (result['errors'] as Map).values.map((v) => v is List ? v.join(", ") : v.toString()).join(" | ")
                            : (result['message'] ?? 'Error al registrar cliente en BD.');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(errorMsg),
                            backgroundColor: Colors.red[700],
                            duration: const Duration(seconds: 4),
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

  Widget _buildBottomLink(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    bool isHighlight = false,
  }) {
    return InkWell(
      onTap: () {
        if (title == 'Portal de Proveedor') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VendorProductsScreen()),
          );
        } else if (title == 'Registrar mi negocio') {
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
          color: isHighlight ? const Color(0xFFFFF7ED) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isHighlight ? Colors.orange : const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: isHighlight ? 0.25 : 0.15),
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

