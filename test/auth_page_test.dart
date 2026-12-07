import 'package:fillmydish_mobile/screens/auth_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('switches between login and register forms', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));

    expect(find.text('Login'), findsWidgets);
    expect(find.byKey(const ValueKey('auth_username')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_password')), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_email')), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Register'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.byKey(const ValueKey('auth_email')), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign up with Google'), findsOneWidget);
  });

  testWidgets('Google sign-in button is enabled', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));

    final googleButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Continue with Google'),
    );
    expect(googleButton.onPressed, isNotNull);
  });
}
