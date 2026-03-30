// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fluterproject/features/auth/auth_service.dart';
import 'package:fluterproject/services/api_service.dart';
import 'package:fluterproject/main.dart';

void main() {
  testWidgets('Shows login page when there is no saved token', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final apiService = ApiService();
    await tester.pumpWidget(MyApp(authService: AuthService(apiService: apiService), apiService: apiService));
    await tester.pumpAndSettle();

    expect(find.text('Presensi Siswa'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Versi 1.0'), findsOneWidget);
  });
}
