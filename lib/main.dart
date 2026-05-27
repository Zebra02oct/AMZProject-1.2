import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/auth_service.dart';
import 'features/auth/login_page.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/welcome/welcome_page.dart';
import 'services/api_service.dart';


final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() {
  final apiService = ApiService();
  runApp(MyApp(authService: AuthService(apiService: apiService), apiService: apiService));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Presensi Siswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A4B7F), // Warna biru sebagai primary
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A4B7F),
          foregroundColor: Colors.white,
        ),
      ),
      // Definisikan rute untuk navigasi mudah (seperti di ApiService)
      routes: {
        '/login': (context) => LoginPage(authService: authService, apiService: apiService),
        '/dashboard': (context) => DashboardPage(authService: authService, apiService: apiService),
      },
      home: AuthGate(authService: authService, apiService: apiService),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.authService, required this.apiService});
  final AuthService authService;
  final ApiService apiService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}
class _AuthGateState extends State<AuthGate> {
  bool _onboardingCompleted = false;
  bool _hasSession = false;
  bool _isCheckingState = true;
  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }
  Future<void> _loadInitialState() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
    final hasValidSession = await widget.authService.hasValidSession();
    if (!mounted) return;
    setState(() {
      _onboardingCompleted = hasSeenOnboarding;
      _hasSession = hasValidSession;
      _isCheckingState = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingState) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (!_onboardingCompleted) {
      return OnboardingPage(
        authService: widget.authService,
        apiService: widget.apiService,
      );
    }
    return WelcomePage(
      hasSession: _hasSession,
      onGetStarted: () {
        final destination = _hasSession
            ? DashboardPage(authService: widget.authService, apiService: widget.apiService)
            : LoginPage(authService: widget.authService, apiService: widget.apiService);

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => destination),
        );
      },
    );
  }
}
