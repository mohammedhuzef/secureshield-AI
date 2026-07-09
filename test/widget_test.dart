import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secureshield/main.dart';
import 'package:secureshield/screens/login_screen.dart';

void main() {
  testWidgets('App shows Login Screen initially', (WidgetTester tester) async {
    await tester.pumpWidget(const SecureShieldApp());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });
}
