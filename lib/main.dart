import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'utils/app_theme.dart';

import 'bindings/auth_binding.dart';
import 'bindings/team_binding.dart';

import 'controllers/media_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/task_controller.dart';

import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'controllers/task_evidence_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAuth.instance.authStateChanges().first;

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

      initialBinding: BindingsBuilder(() {
        AuthBinding().dependencies();
        TeamBinding().dependencies();

        Get.put(MediaController(), permanent: true);
        Get.put(ProfileController(), permanent: true);
        Get.put(TaskController(), permanent: true);
      }),

      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
