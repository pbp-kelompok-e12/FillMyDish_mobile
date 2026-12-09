import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/screens/auth_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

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

  testWidgets('submits registration and signs the user in', (tester) async {
    final requests = <http.Request>[];
    final httpClient = MockClient((request) async {
      requests.add(request);
      return http.Response(
        '{"token":"created-token","is_moderator":false}',
        201,
        headers: {'content-type': 'application/json'},
      );
    });
    final authState = AuthState(
      ApiClient(client: httpClient, baseUrl: 'https://api.example.test'),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: AuthPage()),
      ),
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Register'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('auth_username')),
      'new_user',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_email')),
      'new@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_full_name')),
      'New User',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_password')),
      'StrongPass123!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('auth_confirm_password')),
      'StrongPass123!',
    );
    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.url.path, '/api/auth/register/');
    expect(Uri.splitQueryString(requests.single.body), {
      'username': 'new_user',
      'email': 'new@example.com',
      'full_name': 'New User',
      'password1': 'StrongPass123!',
      'password2': 'StrongPass123!',
    });
    expect(authState.token, 'created-token');
  });

  test('exchanges a Google ID token with the backend', () async {
    late http.Request request;
    final apiClient = ApiClient(
      client: MockClient((receivedRequest) async {
        request = receivedRequest;
        return http.Response(
          '{"token":"google-token","is_moderator":false}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: 'https://api.example.test',
    );

    final result = await apiClient.googleLogin('google-id-token');

    expect(request.url.path, '/api/auth/google/');
    expect(Uri.splitQueryString(request.body), {'id_token': 'google-id-token'});
    expect(result.token, 'google-token');
  });
}
