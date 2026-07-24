import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _obscureLogin = true;
  bool _obscureReg = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    final ok = await context.read<AppProvider>().login(
        _loginEmailCtrl.text.trim(), _loginPassCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() => _error = 'Correo o contraseña incorrectos');
    }
  }

  Future<void> _register() async {
    if (_regPassCtrl.text.length < 6) {
      setState(() => _error = 'La contraseña debe tener mínimo 6 caracteres');
      return;
    }
    setState(() { _loading = true; _error = null; });
    final ok = await context.read<AppProvider>().register(
        _regNameCtrl.text.trim(),
        _regEmailCtrl.text.trim(),
        _regPassCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() => _error = 'Error al crear la cuenta');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final card = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFE63946),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 50),
              ),
              const SizedBox(height: 16),
              Text('ASTRA',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE63946))),
              const SizedBox(height: 8),
              Text('Tu app de anime favorita',
                  style: TextStyle(color: Colors.grey.shade500)),
              const SizedBox(height: 32),

              // Tabs
              Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: const Color(0xFFE63946),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey,
                      tabs: const [
                        Tab(text: 'Iniciar sesión'),
                        Tab(text: 'Registrarse'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 280,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildLogin(textColor),
                          _buildRegister(textColor),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!,
                          style: const TextStyle(
                              color: Color(0xFFE63946), fontSize: 13)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE63946),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: _loading
                            ? null
                            : () {
                                if (_tabController.index == 0) {
                                  _login();
                                } else {
                                  _register();
                                }
                              },
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : Text(
                                _tabController.index == 0
                                    ? 'Entrar'
                                    : 'Crear cuenta',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HomeScreen()));
                      },
                      child: Text('Continuar sin cuenta',
                          style: TextStyle(color: Colors.grey.shade500)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogin(Color textColor) {
    return Column(
      children: [
        _field(_loginEmailCtrl, 'Correo', Icons.email_outlined,
            textColor: textColor, keyboard: TextInputType.emailAddress),
        const SizedBox(height: 14),
        _field(_loginPassCtrl, 'Contraseña', Icons.lock_outline,
            textColor: textColor,
            obscure: _obscureLogin,
            toggleObscure: () =>
                setState(() => _obscureLogin = !_obscureLogin)),
      ],
    );
  }

  Widget _buildRegister(Color textColor) {
    return Column(
      children: [
        _field(_regNameCtrl, 'Nombre de usuario', Icons.person_outline,
            textColor: textColor),
        const SizedBox(height: 12),
        _field(_regEmailCtrl, 'Correo', Icons.email_outlined,
            textColor: textColor, keyboard: TextInputType.emailAddress),
        const SizedBox(height: 12),
        _field(_regPassCtrl, 'Contraseña (mín. 6)', Icons.lock_outline,
            textColor: textColor,
            obscure: _obscureReg,
            toggleObscure: () =>
                setState(() => _obscureReg = !_obscureReg)),
      ],
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    required Color textColor,
    TextInputType keyboard = TextInputType.text,
    bool obscure = false,
    VoidCallback? toggleObscure,
  }) {
    final isDark = context.read<AppProvider>().isDark;
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: keyboard,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: Icon(icon, color: const Color(0xFFE63946), size: 20),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                    size: 20),
                onPressed: toggleObscure)
            : null,
        filled: true,
        fillColor: isDark ? const Color(0xFF0D0D1A) : Colors.grey.shade100,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      ),
    );
  }
}
