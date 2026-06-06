import 'package:flutter/material.dart';

import 'app_routes.dart';
import '../../modules/auth/login_view.dart';
import '../../modules/auth/register_view.dart';
import '../../modules/home/home_view.dart';
import '../../modules/main/main_view.dart';
import '../../modules/profile/profile_view.dart';
import '../../modules/skill_paths/skill_detail_view.dart';
import '../../modules/dashboard/admin_dashboard_view.dart';
import '../../modules/admin/admin_main_view.dart';
import '../../modules/courses/courses_view.dart';
import '../../modules/users/users_view.dart';
import '../../modules/settings/settings_view.dart';
import '../../modules/explore/explore_view.dart';
import '../../modules/my_learning/my_learning_view.dart';
import '../../modules/courses/admin_course_detail_view.dart';

/// List of all routes in the application.
/// This can be used with GetX GetPages or MaterialApp routes.
class AppPages {
  AppPages._();

  /// Returns a map of routes for MaterialApp
  static Map<String, WidgetBuilder> get routes => {
        AppRoutes.login: (context) => const AuthView(), // AuthView is in login_view.dart
        AppRoutes.register: (context) => const RegisterView(),
        AppRoutes.home: (context) => const MainView(),
        AppRoutes.main: (context) => const MainView(),
        AppRoutes.profile: (context) => const ProfileView(),
        AppRoutes.skillDetail: (context) => const SkillDetailView(),
        AppRoutes.adminDashboard: (context) => const AdminMainView(),
        AppRoutes.adminMain: (context) => const AdminMainView(),
        AppRoutes.courses: (context) => const CoursesView(),
        AppRoutes.users: (context) => const UsersView(),
        AppRoutes.settings: (context) => const SettingsView(),
        AppRoutes.explore: (context) => const ExploreView(),
        AppRoutes.myLearning: (context) => const MyLearningView(),
        AppRoutes.adminCourseDetail: (context) => const AdminCourseDetailView(),
      };

  /// Returns the initial route
  static const String initialRoute = AppRoutes.login;
}

