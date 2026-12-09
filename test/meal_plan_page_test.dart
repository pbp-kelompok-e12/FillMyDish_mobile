import 'dart:convert';

import 'package:fillmydish_mobile/screens/meal_plan_page.dart';
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

Map<String, dynamic> _planJson() => {
  'id': 1,
  'title': 'Weeknight meals',
  'description': 'Quick dinner ideas',
  'items': <Object>[],
  'created_at': '2026-12-09T10:00:00Z',
};

void main() {
  testWidgets('shows an empty state when the user has no meal plans', (
    tester,
  ) async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/meal-plans/');
        expect(request.headers['authorization'], 'Token test-token');
        return http.Response('[]', 200);
      }),
    );

    await _openMealPlans(tester, api);

    expect(
      find.text('No Meal Plan yet. Click "Make a New One" to create one.'),
      findsOneWidget,
    );
  });

  testWidgets('canceling delete keeps the meal plan and sends no DELETE', (
    tester,
  ) async {
    var deleteRequests = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(jsonEncode([_planJson()]), 200);
        }
        if (request.method == 'DELETE') deleteRequests++;
        return http.Response('', 204);
      }),
    );

    await _openMealPlans(tester, api);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(deleteRequests, 0);
    expect(find.text('Weeknight meals'), findsOneWidget);
  });

  testWidgets('confirming delete sends DELETE and removes the meal plan', (
    tester,
  ) async {
    http.Request? deleteRequest;
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(jsonEncode([_planJson()]), 200);
        }
        if (request.method == 'DELETE') {
          deleteRequest = request;
          return http.Response('', 204);
        }
        return http.Response('', 500);
      }),
    );

    await _openMealPlans(tester, api);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(deleteRequest?.url.path, '/api/meal-plans/1/');
    expect(deleteRequest?.headers['authorization'], 'Token test-token');
    expect(find.text('Weeknight meals'), findsNothing);
    expect(
      find.text('No Meal Plan yet. Click "Make a New One" to create one.'),
      findsOneWidget,
    );
  });

  testWidgets('meal plan detail offers Edit Your Plan only', (tester) async {
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path == '/api/meal-plans/') {
          return http.Response(jsonEncode([_planJson()]), 200);
        }
        if (request.url.path == '/api/meal-plans/1/') {
          return http.Response(jsonEncode(_planJson()), 200);
        }
        return http.Response('', 404);
      }),
    );

    await _openMealPlans(tester, api);
    await tester.tap(find.text('Weeknight meals'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Your Plan'), findsOneWidget);
    expect(find.text('Edit Meal List'), findsNothing);
  });
}

Future<void> _openMealPlans(WidgetTester tester, ApiClient api) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthState(api, initialToken: 'test-token'),
      child: const MaterialApp(home: Scaffold(body: MealPlanPage())),
    ),
  );
  await tester.pumpAndSettle();
}
