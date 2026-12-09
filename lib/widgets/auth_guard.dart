import 'package:material_ui/material_ui.dart';
import 'package:fillmydish_mobile/screens/auth_page.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Ensures the user is authenticated, pushing [AuthPage] when needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) {
    return true;
  }
  final loggedIn = await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage()),
  );
  return loggedIn ?? false;
}
