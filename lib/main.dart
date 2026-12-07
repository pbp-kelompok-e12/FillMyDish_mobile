import 'package:flutter/material.dart';

import 'screens/auth_page.dart';

void main() {
  runApp(
    const MaterialApp(
      title: 'FillMyDish',
      debugShowCheckedModeBanner: false,
      home: AuthPage(),
    ),
  );
}
