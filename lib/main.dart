import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'pages/splash_page.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const TaskFlow());
}

class TaskFlow extends StatelessWidget {
  const TaskFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskFlow',
      theme: AppTheme.lightTheme,
      home: const SplashPage(),
    );
  }
}