import 'package:fillmydish_mobile/screens/profile_page.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows the profile and updates details from the edit page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthState(ApiClient()),
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );

    expect(find.text('@tayanadhif'), findsOneWidget);
    expect(find.text('Nadhif Aydin Adinandra'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Profile Picture'), findsOneWidget);
    expect(find.text('Date of Birth'), findsOneWidget);
    expect(find.text('Connections'), findsOneWidget);
    expect(find.text('Add Connection'), findsOneWidget);

    await tester.tap(find.text('Add Connection'));
    await tester.pumpAndSettle();
    final connectionFields = find.byType(TextFormField);
    final lastFieldIndex = connectionFields.evaluate().length - 1;
    await tester.enterText(connectionFields.at(lastFieldIndex - 1), 'Website');
    await tester.enterText(
      connectionFields.at(lastFieldIndex),
      'https://example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('full_name')),
      'Updated Name',
    );
    await tester.tap(find.text('Update Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Updated Name'), findsOneWidget);
    expect(find.text('@tayanadhif'), findsOneWidget);
    expect(find.text('Website'), findsOneWidget);
  });

  testWidgets('profile and edit form render at phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthState(ApiClient()),
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );
    expect(find.text('@tayanadhif'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Update Profile'), findsOneWidget);
  });

  testWidgets('shows Logout when the user is authenticated', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthState(ApiClient(), initialToken: 'test-token'),
        child: const MaterialApp(home: Scaffold(body: ProfilePage())),
      ),
    );

    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Login'), findsNothing);
  });
}
