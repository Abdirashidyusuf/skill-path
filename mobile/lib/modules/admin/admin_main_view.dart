import 'package:flutter/material.dart';

import '../dashboard/admin_dashboard_view.dart';
import '../courses/courses_view.dart';
import '../users/users_view.dart';
import '../settings/settings_view.dart';

class AdminMainView extends StatefulWidget {
  const AdminMainView({super.key});

  @override
  State<AdminMainView> createState() => _AdminMainViewState();
}

class _AdminMainViewState extends State<AdminMainView> {
  int _currentNavIndex = 0;

  final List<Widget> _screens = [
    const AdminDashboardView(),
    const CoursesView(),
    const UsersView(),
    const SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const lightGray = Color(0xFF9CA3AF);

    return Scaffold(
      body: IndexedStack(index: _currentNavIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryGreen,
        unselectedItemColor: lightGray,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Courses'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
