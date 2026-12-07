import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fillmydish_mobile/main.dart' as app;

void main() {
  testWidgets('Home bisa membuka Find Recipe', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Continue without signing in'), findsOneWidget);
    await tester.tap(find.text('Continue without signing in'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, 'Find Recipe'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Find Recipe'));
    await tester.pumpAndSettle();

    expect(find.text('Input ingredients and tools here.'), findsOneWidget);
  });
}
