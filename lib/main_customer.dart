import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:peru_dash_app/customer_app/screens/become_courier_screen.dart';
import 'package:peru_dash_app/features/admin/screens/admin_contacts_screen.dart';
import 'package:peru_dash_app/features/customer/screens/customer_dashboard_screen.dart';
import 'package:peru_dash_app/features/vendor/screens/vendor_products_screen.dart';
import 'package:peru_dash_app/services/api_service.dart';
import 'package:peru_dash_app/services/google_auth_service.dart';
import 'package:peru_dash_app/shared_widgets/responsive_mobile_frame.dart';

void main() {
  runApp(const CustomerApp());
}

class CustomerApp extends StatelessWidget {
  final String initialProfile;
  final bool initialIsLogin;

  const CustomerApp({
    super.key,
    this.initialProfile = 'customer',
    this.initialIsLogin = true,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Andafast Delivery - Acceso y Registro',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => ResponsiveMobileFrame(child: child ?? const SizedBox.shrink()),
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        primarySwatch: Colors.orange,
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
      home: CustomerHomePage(
        title: 'Perú Dash / Andafast',
        initialProfile: initialProfile,
        initialIsLogin: initialIsLogin,
      ),
    );
  }
}

class CustomerHomePage extends StatefulWidget {
  final String title;
  final String initialProfile;
  final bool initialIsLogin;

  const CustomerHomePage({
    super.key,
    required this.title,
    this.initialProfile = 'customer',
    this.initialIsLogin = true,
  });

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  late bool _isLogin;
  late String _selectedLoginProfile; // 'customer', 'business', 'admin'
  String _selectedRegisterProfile = 'customer'; // 'customer', 'business'
  bool _isLoading = false;

  final _loginFormKey = GlobalKey<FormState>();
  final _customerRegisterFormKey = GlobalKey<FormState>();
  final _businessRegisterFormKey = GlobalKey<FormState>();

  // Controladores Cliente
  final _nameController = TextEditingController();
  final _dniController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Controladores Proveedor / Negocio
  final _bizNameController = TextEditingController();
  final _bizRucController = TextEditingController();
  final _bizPhoneController = TextEditingController();
  final _bizEmailController = TextEditingController();
  final _bizAddressController = TextEditingController();
  String _bizType = 'Restaurante';
  final _bizPasswordController = TextEditingController();
  final _bizConfirmPasswordController = TextEditingController();

  // Controladores Login
  final _loginIdentifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();

    @override
  void initState() {
    super.initState();
    _isLogin = widget.initialIsLogin;
    _selectedLoginProfile = widget.initialProfile;
  }

  void _fillSampleCustomerRegistrationData({bool withEmail = true}) {
    setState(() {
      _nameController.text = 'Omar Vásquez';
      _dniController.text = '72849103';
      _emailController.text = withEmail ? 'omar.vasquez@ejemplo.pe' : '';
      _phoneController.text = '987654321';
      _passwordController.text = '123456';
      _confirmPasswordController.text = '123456';
    });
  }

  void _fillSampleBusinessRegistrationData({bool withEmail = true}) {
    setState(() {
      _bizNameController.text = "Pollería El Brasero";
      _bizRucController.text = "20601234567";
      _bizPhoneController.text = "988776655";
      _bizEmailController.text = withEmail ? "contacto@elbrasero.pe" : "";
      _bizAddressController.text = "Av. La Marina 1520, San Miguel";
      _bizType = "Restaurante";
      _bizPasswordController.text = "123456";
      _bizConfirmPasswordController.text = "123456";
    });
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final google = await GoogleAuthService.signIn();
    if (google.cancelled) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    if (google.credentials == null) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError(google.error ?? 'No se pudo iniciar sesión con Google.');
      return;
    }

    final res = await ApiService.socialLogin(
      idToken: google.credentials!.idToken,
      accessToken: google.credentials!.accessToken,
      userType: 'customer',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['success'] != true) {
      await GoogleAuthService.signOut();
      _showError(res['message']?.toString() ?? 'No se pudo iniciar sesión con Google.');
      return;
    }

    final user = res['data']?['user'];
    final displayName = user?['name']?.toString() ?? 'Cliente';
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => CustomerDashboardScreen(customerName: displayName)),
    );
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
      return 'Debe incluir letras y números';
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red[700], duration: const Duration(seconds: 4)),
    );
  }

  Future<void> _showSmsReceivedDialog(
    BuildContext context,
    Map<String, dynamic> smsData,
    String recipientName, {
    String roleTitle = 'Cliente',
  }) async {
    final message = smsData['message']?.toString() ?? 'Tu cuenta ha sido activada en Perú Dash.';
    final code = smsData['verification_code']?.toString() ?? '123456';
    final phone = smsData['phone_number']?.toString() ?? '';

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
                  child: Text('Continuar como $roleTitle', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAdminRestrictedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.security, color: Color(0xFFDC2626), size: 26),
            SizedBox(width: 10),
            Text('Perfil Restringido', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Las cuentas de Administrador de la Plataforma no tienen registro público.',
              style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
            ),
            SizedBox(height: 8),
            Text(
              'Este rol es de uso exclusivo y debe ser creado y gestionado internamente por el Administrador de Sistemas / IT de la empresa.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            SizedBox(height: 12),
            Text(
              '💡 Si ya tienes una cuenta de Administrador asignada por Sistemas, ingresa desde la pestaña "Ingresar" seleccionando el perfil Administrador.',
              style: TextStyle(fontSize: 12, color: Color(0xFF0284C7), fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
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

    _bizNameController.dispose();
    _bizRucController.dispose();
    _bizPhoneController.dispose();
    _bizEmailController.dispose();
    _bizAddressController.dispose();
    _bizPasswordController.dispose();
    _bizConfirmPasswordController.dispose();

    _loginIdentifierController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Perú Dash / Andafast', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 6),
              Container(
                height: 70,
                alignment: Alignment.center,
                child: Image.asset('assets/images/logo.png', height: 60),
              ),
              const SizedBox(height: 10),
              const Text(
                'Super App de Delivery & Logística',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Acceso multi-perfil unificado y validado en MariaDB',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 18),

              // Pestañas Ingresar / Registrarse
              Row(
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
                        backgroundColor: !_isLogin ? Colors.orange : const Color(0xFFE2E8F0),
                        foregroundColor: !_isLogin ? Colors.white : const Color(0xFF475569),
                        elevation: !_isLogin ? 2 : 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      child: const Text('Crear Cuenta'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_isLogin) _buildLoginForm(context) else _buildRegistrationForm(context),

              if (_isLogin && _selectedLoginProfile == 'customer') ...[
                const SizedBox(height: 18),
                const Text(
                  'o continúa con tu cuenta de Google',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleGoogleSignIn,
                        icon: const FaIcon(FontAwesomeIcons.google, color: Colors.white, size: 15),
                        label: const Text('Google', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDB4437),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 10),

              // Enlaces rápidos
              _buildBottomLink(
                context,
                '🏢 Panel Administrador (Sistemas)',
                'Consulta contactos en BD MariaDB y métricas en vivo',
                Icons.admin_panel_settings,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminContactsScreen()));
                },
              ),
              const SizedBox(height: 8),
              _buildBottomLink(
                context,
                '🏪 Portal de Proveedores & Menú',
                'Gestiona platos, precios y stock del restaurante',
                Icons.restaurant_menu,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const VendorProductsScreen()));
                },
              ),
              const SizedBox(height: 8),
              _buildBottomLink(
                context,
                '🛵 Ser Repartidor en Perú Dash',
                'Genera ingresos realizando entregas locales',
                Icons.two_wheeler,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const BecomeCourierScreen()));
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // INICIAR SESIÓN (Permite escoger entre los 3 perfiles)
  // -------------------------------------------------------------
  Widget _buildLoginForm(BuildContext context) {
    Color activeColor;
    String profileDescription;
    IconData profileIcon;

    switch (_selectedLoginProfile) {
      case 'business':
        activeColor = const Color(0xFF6366F1);
        profileDescription = 'Acceso para Proveedores y Comercios Aliados. Administra tu catálogo y pedidos.';
        profileIcon = Icons.storefront;
        break;
      case 'admin':
        activeColor = const Color(0xFF0284C7);
        profileDescription = 'Acceso exclusivo TI / Sistemas. Monitoreo central de base de datos MariaDB y SMS.';
        profileIcon = Icons.admin_panel_settings;
        break;
      default:
        activeColor = Colors.orange;
        profileDescription = 'Acceso para Clientes Finales. Realiza pedidos de comida, compras y envíos.';
        profileIcon = Icons.shopping_bag_outlined;
    }

    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SELECCIONA TU PERFIL PARA INGRESAR:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF64748B),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),

          // Selector de 3 perfiles para Login
          Row(
            children: [
              Expanded(
                child: _buildProfileCard(
                  title: 'Cliente',
                  icon: Icons.person,
                  color: Colors.orange,
                  isSelected: _selectedLoginProfile == 'customer',
                  onTap: () {
                    setState(() {
                      _selectedLoginProfile = 'customer';
                      _setLoginAutofillForProfile('customer');
                    });
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildProfileCard(
                  title: 'Proveedor',
                  icon: Icons.storefront,
                  color: const Color(0xFF6366F1),
                  isSelected: _selectedLoginProfile == 'business',
                  onTap: () {
                    setState(() {
                      _selectedLoginProfile = 'business';
                      _setLoginAutofillForProfile('business');
                    });
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildProfileCard(
                  title: 'Admin Plataforma',
                  icon: Icons.admin_panel_settings,
                  color: const Color(0xFF0284C7),
                  badge: 'TI / Sistemas',
                  isSelected: _selectedLoginProfile == 'admin',
                  onTap: () {
                    setState(() {
                      _selectedLoginProfile = 'admin';
                      _setLoginAutofillForProfile('admin');
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Banner del Perfil
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: activeColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: activeColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(profileIcon, color: activeColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    profileDescription,
                    style: TextStyle(fontSize: 11, color: activeColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Botón rápido de autollenado para el perfil
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _setLoginAutofillForProfile(_selectedLoginProfile),
              icon: Icon(Icons.auto_fix_high, size: 14, color: activeColor),
              label: Text(
                '🪄 Autollenar Demo ($_selectedLoginProfile)',
                style: TextStyle(color: activeColor, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const Text('Celular o Correo electrónico', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginIdentifierController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              hintText: _selectedLoginProfile == 'admin' ? 'admin@perudash.com' : '999888777 o correo@ejemplo.pe',
              prefixIcon: Icon(Icons.person_outline, color: activeColor),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Por favor ingresa tu número de celular o correo';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          const Text('Contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _loginPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: Icon(Icons.lock_outline, color: activeColor),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor ingresa tu contraseña';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: activeColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    if (_loginFormKey.currentState!.validate()) {
                      setState(() => _isLoading = true);

                      final result = await ApiService.login(
                        identifier: _loginIdentifierController.text.trim(),
                        password: _loginPasswordController.text,
                        userType: _selectedLoginProfile,
                      );

                      if (!context.mounted) return;
                      setState(() => _isLoading = false);

                      if (result['success'] == true) {
                        final user = result['data']?['user'] as Map?;
                        final userName = user?['name']?.toString() ?? 'Usuario';

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('¡Bienvenido, $userName!'),
                            backgroundColor: Colors.green[700],
                          ),
                        );

                        if (_selectedLoginProfile == 'admin') {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => const AdminContactsScreen()),
                          );
                        } else if (_selectedLoginProfile == 'business') {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => VendorProductsScreen(businessName: userName)),
                          );
                        } else {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => CustomerDashboardScreen(customerName: userName)),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message'] ?? 'Credenciales no válidas en la base de datos.'),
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
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Ingresar como ${_profileLabel(_selectedLoginProfile)}'),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // CREAR CUENTA (Registro: Cliente o Proveedor / Admin Bloqueado)
  // -------------------------------------------------------------
  Widget _buildRegistrationForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'ESCOGE EL TIPO DE CUENTA A REGISTRAR:',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF64748B),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),

        // Selector de 3 perfiles en el Registro (Admin Bloqueado)
        Row(
          children: [
            Expanded(
              child: _buildProfileCard(
                title: 'Cliente Final',
                icon: Icons.person_add,
                color: Colors.orange,
                isSelected: _selectedRegisterProfile == 'customer',
                onTap: () {
                  setState(() => _selectedRegisterProfile = 'customer');
                },
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildProfileCard(
                title: 'Proveedor / Negocio',
                icon: Icons.store,
                color: const Color(0xFF6366F1),
                isSelected: _selectedRegisterProfile == 'business',
                onTap: () {
                  setState(() => _selectedRegisterProfile = 'business');
                },
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildProfileCard(
                title: 'Admin Plataforma',
                icon: Icons.lock,
                color: const Color(0xFF94A3B8),
                badge: '🔒 Solo Sistemas',
                isRestricted: true,
                isSelected: false,
                onTap: _showAdminRestrictedDialog,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Aviso explicativo del Administrador
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Color(0xFF64748B)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'El perfil Administrador de Plataforma es asignado únicamente por el área de Sistemas / IT.',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_selectedRegisterProfile == 'customer')
          _buildCustomerRegistrationFields(context)
        else
          _buildBusinessRegistrationFields(context),
      ],
    );
  }

  // Formulario Registro Cliente
  Widget _buildCustomerRegistrationFields(BuildContext context) {
    return Form(
      key: _customerRegisterFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Datos de Cliente Final',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Wrap(
                spacing: 6,
                children: [
                  TextButton.icon(
                    onPressed: () => _fillSampleCustomerRegistrationData(withEmail: false),
                    icon: const Icon(Icons.phone_android, size: 14, color: Colors.orange),
                    label: const Text('Solo Celular', style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    onPressed: () => _fillSampleCustomerRegistrationData(withEmail: true),
                    icon: const Icon(Icons.mark_email_read, size: 14, color: Color(0xFF0284C7)),
                    label: const Text('Celular + Email', style: TextStyle(color: Color(0xFF0284C7), fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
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
              helperText: 'Recibirás un SMS con código de confirmación',
              prefixIcon: Padding(
                padding: EdgeInsets.all(15.0),
                child: Text('+51', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 9) {
                return 'Ingresa un celular de al menos 9 dígitos';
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
            validator: (value) => _validatePassword(value),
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
                    if (_customerRegisterFormKey.currentState!.validate()) {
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
                          await _showSmsReceivedDialog(context, Map<String, dynamic>.from(smsData), clientName, roleTitle: 'Cliente');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('¡Cuenta de Cliente registrada en BD! Bienvenido, $clientName.'),
                              backgroundColor: Colors.green[700],
                            ),
                          );
                        }

                        if (!context.mounted) return;
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => CustomerDashboardScreen(customerName: clientName)),
                        );
                      } else {
                        final errorMsg = result['errors'] is Map && (result['errors'] as Map).isNotEmpty
                            ? (result['errors'] as Map).values.map((v) => v is List ? v.join(", ") : v.toString()).join(" | ")
                            : (result['message'] ?? 'Error al registrar cliente en BD.');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red[700]),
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
                      Text('Crear Cuenta de Cliente'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // Formulario Registro Proveedor o Negocio
  Widget _buildBusinessRegistrationFields(BuildContext context) {
    return Form(
      key: _businessRegisterFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Datos de Proveedor / Negocio',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Wrap(
                spacing: 6,
                children: [
                  TextButton.icon(
                    onPressed: () => _fillSampleBusinessRegistrationData(withEmail: false),
                    icon: const Icon(Icons.phone_android, size: 14, color: Color(0xFF6366F1)),
                    label: const Text('Solo Celular', style: TextStyle(color: Color(0xFF6366F1), fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  TextButton.icon(
                    onPressed: () => _fillSampleBusinessRegistrationData(withEmail: true),
                    icon: const Icon(Icons.mark_email_read, size: 14, color: Color(0xFF0284C7)),
                    label: const Text('Celular + Email', style: TextStyle(color: Color(0xFF0284C7), fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Nombre del Negocio / Razón Social', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizNameController,
            decoration: const InputDecoration(
              hintText: 'Ej. Pollería El Brasero',
              prefixIcon: Icon(Icons.storefront, color: Color(0xFF6366F1)),
            ),
            validator: (value) => (value == null || value.isEmpty) ? 'Ingresa el nombre del negocio' : null,
          ),
          const SizedBox(height: 12),
          const Text('RUC (11 dígitos numéricos)', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizRucController,
            keyboardType: TextInputType.number,
            maxLength: 11,
            decoration: const InputDecoration(
              hintText: '20123456789',
              counterText: '',
              prefixIcon: Icon(Icons.badge_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value == null || value.length != 11) ? 'El RUC debe tener 11 dígitos' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Número de celular de contacto', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('SMS Obligatorio', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '999 888 777',
              helperText: 'Recibirás un SMS de confirmación comercial',
              prefixIcon: Padding(
                padding: EdgeInsets.all(15.0),
                child: Text('+51', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 9) {
                return 'Ingresa un celular de al menos 9 dígitos';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Correo corporativo', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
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
            controller: _bizEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'contacto@negocio.pe (opcional)',
              helperText: 'Opcional. Si no tienes correo corporativo, déjalo vacío.',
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
          const Text('Rubro del Negocio', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _bizType,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.category_outlined, color: Color(0xFF64748B)),
            ),
            items: ['Restaurante', 'Farmacia', 'Supermercado', 'Tienda', 'Otro'].map((type) {
              return DropdownMenuItem(value: type, child: Text(type));
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _bizType = val);
            },
          ),
          const SizedBox(height: 12),
          const Text('Dirección del Local', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizAddressController,
            decoration: const InputDecoration(
              hintText: 'Av. La Marina 1520, San Miguel',
              prefixIcon: Icon(Icons.location_on_outlined, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value == null || value.isEmpty) ? 'Ingresa la dirección de tu local' : null,
          ),
          const SizedBox(height: 12),
          const Text('Contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Contraseña segura',
              prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) => _validatePassword(value),
          ),
          const SizedBox(height: 12),
          const Text('Confirmar contraseña', style: TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bizConfirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Confirma tu contraseña',
              prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF64748B)),
            ),
            validator: (value) => (value != _bizPasswordController.text) ? 'Las contraseñas no coinciden' : null,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _isLoading
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    if (_businessRegisterFormKey.currentState!.validate()) {
                      setState(() => _isLoading = true);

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
                        businessName: _bizNameController.text.trim(),
                        ruc: _bizRucController.text.trim(),
                        businessType: _bizType,
                        legalRepresentativeName: _bizNameController.text.trim(),
                        legalRepresentativeDni: _bizRucController.text.trim().substring(0, 8),
                        addressStreet: _bizAddressController.text.trim(),
                        addressDistrict: 'Lima',
                        addressProvince: 'Lima',
                        addressDepartment: 'Lima',
                        phoneNumber: _bizPhoneController.text.trim(),
                        corporateEmail: _bizEmailController.text.trim().isEmpty ? null : _bizEmailController.text.trim(),
                        password: _bizPasswordController.text,
                        operatingHours: operatingHours,
                        agreedToTerms: true,
                        agreedToPrivacy: true,
                      );

                      if (!context.mounted) return;
                      setState(() => _isLoading = false);

                      if (result['success'] == true) {
                        final bizName = _bizNameController.text.isNotEmpty ? _bizNameController.text : 'Comercio Aliado';
                        final smsData = result['data'] is Map ? (result['data']['sms'] as Map?) : null;

                        if (smsData != null) {
                          await _showSmsReceivedDialog(context, Map<String, dynamic>.from(smsData), bizName, roleTitle: 'Proveedor');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('¡Comercio $bizName registrado con éxito en MariaDB!'),
                              backgroundColor: Colors.green[700],
                            ),
                          );
                        }

                        if (!context.mounted) return;
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => VendorProductsScreen(businessName: bizName)),
                        );
                      } else {
                        final errorMsg = result['errors'] is Map && (result['errors'] as Map).isNotEmpty
                            ? (result['errors'] as Map).values.map((v) => v is List ? v.join(", ") : v.toString()).join(" | ")
                            : (result['message'] ?? 'Error al registrar comercio en BD.');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(errorMsg), backgroundColor: Colors.red[700]),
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
                      Text('Crear Cuenta de Proveedor / Negocio'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // Tarjeta de perfil reutilizable
  Widget _buildProfileCard({
    required String title,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
    String? badge,
    bool isRestricted = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFCBD5E1),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(icon, color: color, size: 18),
                ),
                if (isRestricted)
                  const Positioned(
                    top: -2,
                    right: -2,
                    child: Icon(Icons.lock, size: 14, color: Color(0xFFDC2626)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? color : const Color(0xFF334155),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (badge != null) ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: isRestricted ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: isRestricted ? const Color(0xFFB91C1C) : const Color(0xFF0369A1),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _profileLabel(String profile) {
    switch (profile) {
      case 'business':
        return 'Proveedor';
      case 'admin':
        return 'Administrador (TI)';
      default:
        return 'Cliente';
    }
  }

  Widget _buildBottomLink(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.orange, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 13)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFF94A3B8), size: 13),
          ],
        ),
      ),
    );
  }
}
