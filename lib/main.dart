import 'package:fillmydish_mobile/services/api_client.dart';
import 'package:fillmydish_mobile/services/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthState(ApiClient()),
      child: const MaterialApp(
        title: 'FillMyDish',
        debugShowCheckedModeBanner: false,
        home: AuthPage(),
      ),
    ),
  );
}
