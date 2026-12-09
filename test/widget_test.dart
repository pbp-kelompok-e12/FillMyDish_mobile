import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fillmydish_mobile/main.dart' as app;
import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:fillmydish_mobile/screens/auth_page.dart';
import 'package:fillmydish_mobile/widgets/app_scaffold.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Guest must sign in before opening Find Recipe', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Continue without signing in'), findsOneWidget);
    await tester.tap(find.text('Continue without signing in'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Find Recipe'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthPage), findsOneWidget);
  });


}