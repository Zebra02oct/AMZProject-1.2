import 'package:flutter/material.dart';

import 'features/auth/auth_service.dart';
import 'features/auth/login_page.dart';
import 'features/dashboard/dashboard_page.dart';
import 'services/api_service.dart';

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
      title: 'Presensi Siswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: AuthGate(authService: authService, apiService: apiService),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.authService, required this.apiService});

  final AuthService authService;
  final ApiService apiService;

  @override
  Widget build(BuildContext context) {

    return FutureBuilder<bool>(
      future: authService.hasToken(),
      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == true) {
          return DashboardPage(authService: authService, apiService: apiService);
        }

        return LoginPage(authService: authService, apiService: apiService);
      },
    );
  }
}
