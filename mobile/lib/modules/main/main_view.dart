import 'package:flutter/material.dart';

import '../home/home_view.dart';
import '../explore/explore_view.dart';
import '../my_learning/my_learning_view.dart';
import '../profile/profile_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _currentNavIndex = 0;

  final List<Widget> _screens = [
    const HomeView(),
    const ExploreView(),
    const MyLearningView(),
    const ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const lightGray = Color(0xFF9CA3AF);

    return Scaffold(
      body: IndexedStack(
        index: _currentNavIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavBar(primaryGreen, lightGray),
    );
  }

  Widget _buildBottomNavBar(Color primaryGreen, Color lightGray) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0, primaryGreen, lightGray),
              _buildNavItem(Icons.explore, 'Explore', 1, primaryGreen, lightGray),
              _buildNavItem(Icons.book, 'My Learning', 2, primaryGreen, lightGray),
              _buildNavItem(Icons.person, 'Profile', 3, primaryGreen, lightGray),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    Color primaryGreen,
    Color lightGray,
  ) {
    final isActive = _currentNavIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentNavIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isActive ? primaryGreen.withOpacity(0.1) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isActive ? primaryGreen : lightGray,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              color: isActive ? primaryGreen : lightGray,
            ),
          ),
        ],
      ),
    );
  }
}

