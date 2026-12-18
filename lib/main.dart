import 'package:flutter/material.dart';
import 'core/theme/claymorphism_theme.dart';
import 'core/constants/app_constants.dart';
import 'features/home/presentation/pages/home_page.dart';

void main() {
  runApp(const StrukScanApp());
}

class StrukScanApp extends StatelessWidget {
  const StrukScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ClaymorphismTheme.lightTheme,
      home: const HomePage(),
    );
  }
}