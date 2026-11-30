import 'package:flutter/material.dart';
import 'widgets/app_scaffold.dart';
import 'theme/app_theme.dart';
void main() {
  runApp(const MaterialApp(
    title: 'FillMyDish',
    debugShowCheckedModeBanner: false,
    home: AppScaffold(),
  ));
}