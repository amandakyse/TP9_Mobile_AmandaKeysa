
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p9_firebase/login_page.dart';

void main() {
  testWidgets('Login page tampil dengan benar', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });
}
