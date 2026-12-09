import 'dart:convert';

import 'package:fillmydish_mobile/screens/profile_page.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> _profileJson({
  String username = 'real_user',
  String fullName = 'Real User',
  String bio = 'Loaded from the API',
}) => {
  'username': username,
  'full_name': fullName,
  'email': 'real@example.com',
  'date_of_birth': '2004-02-03',
  'bio': bio,
  'profile_image': null,
  'connections': [
    {'platform': 'GitHub', 'url': 'https://github.com/real-user'},
  ],
};

void main() {
  testWidgets('guest profile does not show hard-coded sample data', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthState(
          ApiClient(
            client: MockClient((_) async {
              fail('Guest profile should not request profile data.');
            }),
          ),
        ),
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );

    expect(find.text('Log in to view your profile.'), findsOneWidget);
    expect(find.text('@tayanadhif'), findsNothing);
    expect(find.text('Nadhif Aydin Adinandra'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('loads the signed-in user profile from the API', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      expect(request.url.path, '/api/profile-page/');
      expect(request.method, 'GET');
      expect(request.headers['authorization'], 'Token test-token');
      return http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final authState = AuthState(
      ApiClient(client: client, baseUrl: 'https://api.example.test'),
      initialToken: 'test-token',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('@real_user'), findsOneWidget);
    expect(find.text('Real User'), findsOneWidget);
    expect(find.text('Loaded from the API'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('@tayanadhif'), findsNothing);
  });

  testWidgets('saves profile edits to the API', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final requests = <http.BaseRequest>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'PATCH') {
        return http.Response(
          jsonEncode(
            _profileJson(
              username: 'real_user',
              fullName: 'Updated Name',
              bio: 'Loaded from the API',
            ),
          ),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final authState = AuthState(
      ApiClient(client: client, baseUrl: 'https://api.example.test'),
      initialToken: 'test-token',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('full_name')),
      'Updated Name',
    );
    await tester.tap(find.text('Update Profile'));
    await tester.pumpAndSettle();

    expect(requests.map((request) => request.method), ['GET', 'PATCH']);
    final patch = requests.last as http.Request;
    expect(patch.url.path, '/api/profile-page/');
    expect(patch.headers['content-type'], contains('multipart/form-data'));
    expect(patch.body, contains('Updated Name'));
    expect(find.text('Updated Name'), findsOneWidget);
    expect(find.text('Profile updated successfully.'), findsOneWidget);
  });

  testWidgets('profile and edit form render at phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((_) async {
      return http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final authState = AuthState(
      ApiClient(client: client, baseUrl: 'https://api.example.test'),
      initialToken: 'test-token',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('@real_user'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Update Profile'), findsOneWidget);
  });

  testWidgets('shows Logout when the user is authenticated', (tester) async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode(_profileJson()),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final authState = AuthState(
      ApiClient(client: client, baseUrl: 'https://api.example.test'),
      initialToken: 'test-token',
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Login'), findsNothing);
  });
}
