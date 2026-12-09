import 'dart:convert';

import 'package:fillmydish_mobile/screens/review_page.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Guests can read reviews without a token', (tester) async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/review/');
        expect(request.headers['authorization'], isNull);
        return http.Response(
          '[{"id":1,"author":"Rona","message":"Great app","rating":4,'
          '"created_at":"2026-12-07T10:00:00Z","is_owner":false}]',
          200,
        );
      }),
    );
    await _openPage(tester, api);

    expect(find.text('Great app'), findsOneWidget);
    expect(find.byTooltip('Show menu'), findsNothing);
    expect(find.text('My Reviews'), findsNothing);
  });

  testWidgets('My Reviews shows only reviews owned by the signed-in user', (
    tester,
  ) async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response(
          '[{"id":3,"author":"Rona","message":"My review","rating":4,'
          '"created_at":"2026-12-06T10:00:00Z","is_owner":true},'
          '{"id":2,"author":"Naira","message":"Another review","rating":5,'
          '"created_at":"2026-12-07T10:00:00Z","is_owner":false}]',
          200,
        ),
      ),
    );
    await _openPage(tester, api, token: 'test-token');

    double reviewPosition(String message) =>
        tester.getTopLeft(find.text(message)).dy;

    expect(
      reviewPosition('Another review'),
      lessThan(reviewPosition('My review')),
    );

    await tester.tap(find.text('Newest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oldest').last);
    await tester.pumpAndSettle();
    expect(
      reviewPosition('My review'),
      lessThan(reviewPosition('Another review')),
    );

    await tester.tap(find.text('Oldest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lowest rated').last);
    await tester.pumpAndSettle();
    expect(
      reviewPosition('My review'),
      lessThan(reviewPosition('Another review')),
    );

    await tester.tap(find.text('Lowest rated'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest rated').last);
    await tester.pumpAndSettle();
    expect(
      reviewPosition('Another review'),
      lessThan(reviewPosition('My review')),
    );

    await tester.tap(find.text('My Reviews'));
    await tester.pumpAndSettle();

    expect(find.text('My review'), findsOneWidget);
    expect(find.text('Another review'), findsNothing);

    await tester.tap(find.text('All Reviews'));
    await tester.pumpAndSettle();
    expect(find.text('Another review'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 stars').last);
    await tester.pumpAndSettle();

    expect(find.text('My review'), findsNothing);
    expect(find.text('Another review'), findsOneWidget);

    await tester.tap(find.text('My Reviews'));
    await tester.pumpAndSettle();
    expect(find.text('Another review'), findsNothing);
    expect(find.text('No reviews match this rating.'), findsOneWidget);

    await tester.tap(find.text('Clear rating filter'));
    await tester.pumpAndSettle();
    expect(find.text('My review'), findsOneWidget);
    expect(find.text('Another review'), findsNothing);
  });

  testWidgets('An unexpected refresh response shows Retry', (tester) async {
    var body = '[]';
    final api = ApiClient(
      client: MockClient((_) async => http.Response(body, 200)),
    );
    await _openPage(tester, api);

    body = '{"unexpected":true}';
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();

    expect(find.text('Could not load reviews.'), findsOneWidget);

    body = '[]';
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No reviews yet.'), findsOneWidget);
  });

  testWidgets('A failed review submission keeps the draft for retry', (
    tester,
  ) async {
    Map<String, dynamic>? submitted;
    var attempts = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/review/');
        expect(request.headers['authorization'], 'Token test-token');
        if (request.method == 'POST') {
          if (++attempts == 1) return http.Response('{}', 503);
          submitted = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{}', 201);
        }
        return http.Response(
          jsonEncode([
            if (submitted != null)
              {
                ...submitted!,
                'id': 1,
                'author': 'Rona',
                'created_at': '2026-12-07T10:00:00Z',
                'is_owner': true,
              },
          ]),
          200,
        );
      }),
    );
    await _openPage(tester, api, token: 'test-token');

    await tester.tap(find.text('Write a review'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Great app');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the review. Try again.'), findsOneWidget);
    expect(find.text('Great app'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(submitted, {'message': 'Great app', 'rating': 5});
    expect(find.text('Great app'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
  });
}

Future<void> _openPage(
  WidgetTester tester,
  ApiClient api, {
  String? token,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthState(api, initialToken: token),
      child: MaterialApp(
        home: Scaffold(body: ReviewPage(apiClient: api)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
