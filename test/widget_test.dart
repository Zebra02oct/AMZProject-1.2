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
    SharedPreferences.setMockInitialValues(<String, Object>{
      'has_seen_onboarding': true,
    });

    final apiService = ApiService();
    await tester.pumpWidget(MyApp(authService: AuthService(apiService: apiService), apiService: apiService));
    await tester.pumpAndSettle();

    expect(find.text('Mulai Sekarang'), findsOneWidget);
    expect(find.text('halo'), findsOneWidget);
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('QuickPresence'), findsOneWidget);
    expect(find.text('Masuk untuk melanjutkan'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
