import 'package:get/get.dart';

import '../pages/splash_page.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/profile_page.dart';
import '../pages/select_team_page.dart';
import '../pages/create_team_page.dart';
import '../pages/join_team_page.dart';
import '../pages/team_page.dart';
import '../pages/task_page.dart';
import '../pages/add_task_page.dart';
import '../pages/detail_task_page.dart';
import '../bindings/task_binding.dart';

import '../middlewares/auth_middleware.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),

    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.selectTeam,
      page: () => const SelectTeamPage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: AppRoutes.createTeam,
      page: () => const CreateTeamPage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.joinTeam,
      page: () => const JoinTeamPage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardPage(),
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),

    // Halaman anggota kelompok
    GetPage(
      name: AppRoutes.team,
      page: () => const TeamPage(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.tasks,
      page: () => const TaskPage(),
      middlewares: [AuthMiddleware()],
      binding: TaskBinding(),
    ),

    GetPage(
      name: AppRoutes.addTask,
      page: () => const AddTaskPage(),
      middlewares: [AuthMiddleware()],
      binding: TaskBinding(),
    ),

    GetPage(
      name: AppRoutes.detailTask,
      page: () => const DetailTaskPage(),
      middlewares: [AuthMiddleware()],
      binding: TaskBinding(),
    ),
  ];
}
