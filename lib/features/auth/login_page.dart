import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/dashboard_page.dart';
import '../debug/debug_page.dart';
import '../../services/api_service.dart';
import 'auth_service.dart';
import 'login_controller.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        ChangeNotifierProvider<LoginController>(
          create: (_) => LoginController(authService: authService),
        ),
      ],
      child: _LoginView(apiService: apiService, authService: authService),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView({required this.apiService, required this.authService});

  final ApiService apiService;
  final AuthService authService;

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final TextEditingController _nisController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nisController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginTap(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final AuthService authService = context.read<AuthService>();
    final LoginController controller = context.read<LoginController>();
    final bool isSuccess = await controller.login(
      nis: _nisController.text,
      password: _passwordController.text,
    );

    if (!mounted || !isSuccess) {
      return;
    }

    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DashboardPage(authService: authService, apiService: widget.apiService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Diagnostics',
            onPressed: () {
              final ApiService apiService = ApiService();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DebugPage(apiService: apiService),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Consumer<LoginController>(
                      builder: (context, controller, _) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Icon(Icons.school, size: 72),
                            const SizedBox(height: 16),
                            const Text(
                              'Presensi Siswa',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Silakan login untuk melanjutkan',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 32),
                            TextField(
                              controller: _nisController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => controller.clearError(),
                              decoration: const InputDecoration(
                                labelText: 'NIS',
                                hintText: 'Masukkan NIS',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              onChanged: (_) => controller.clearError(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                hintText: 'Masukkan password',
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                            ),
                            if (controller.errorMessage != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Text(
                                controller.errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed:
                                    controller.isLoading ? null : () => _onLoginTap(context),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: controller.isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Text('Masuk'),
                              ),
                            ),
                            const SizedBox(height: 28),
                            const Text(
                              'Versi 1.0',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}





