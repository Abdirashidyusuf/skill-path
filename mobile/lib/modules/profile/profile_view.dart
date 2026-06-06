import 'package:flutter/material.dart';

import '../auth/auth_binding.dart';
import '../auth/auth_controller.dart';
import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import 'datasources/profile_remote_data_source.dart';
import 'models/profile_stats.dart';

/// Profile view page matching the design
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final AuthController _authController;
  late final ProfileRemoteDataSource _profileDataSource;

  String _userName = 'User';
  String _userTitle = 'Student';
  Future<ProfileStats>? _profileStatsFuture;

  @override
  void initState() {
    super.initState();
    _authController = AuthBinding.instance ?? AuthBinding.createController();
    final apiService = ApiService();
    _profileDataSource = ProfileRemoteDataSource(apiService);

    // Get real user data if available
    final user = _authController.currentUser;
    if (user != null) {
      _userName = user.fullName;
      _userTitle = user.role == 'admin' ? 'Administrator' : 'Student';
      // Load profile stats
      _profileStatsFuture = _profileDataSource.fetchProfileStats(user.id);
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _authController.logout();
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1E293B);
    const lightGray = Color(0xFF9CA3AF);
    const backgroundColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.share, color: darkGray),
          onPressed: () {
            // TODO: Share profile
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: darkGray,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: darkGray),
            onPressed: () {
              // TODO: Open settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Profile Picture and Info
            _buildProfileHeader(primaryGreen, darkGray, lightGray),

            const SizedBox(height: 32),

            // Overview Section with real data
            FutureBuilder<ProfileStats>(
              future: _profileStatsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Error loading profile: ${snapshot.error}',
                      style: TextStyle(color: Colors.red),
                    ),
                  );
                }

                final stats = snapshot.data;
                if (stats == null) {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: [
                    _buildOverviewSection(
                      primaryGreen,
                      darkGray,
                      lightGray,
                      stats,
                    ),
                    const SizedBox(height: 24),
                    _buildAchievementsCard(
                      primaryGreen,
                      darkGray,
                      lightGray,
                      stats,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 12),

            // Learning History Card
            _buildLearningHistoryCard(primaryGreen, darkGray, lightGray),

            const SizedBox(height: 24),

            // Logout Section
            _buildLogoutSection(primaryGreen, darkGray, lightGray),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Column(
      children: [
        // Profile Picture with Level Badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 3),
              ),
              child: ClipOval(
                child: Container(
                  color: primaryGreen.withOpacity(0.1),
                  child: const Icon(
                    Icons.person,
                    size: 60,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
            ),
            // Level Badge - will be updated with real data
            FutureBuilder<ProfileStats>(
              future: _profileStatsFuture,
              builder: (context, snapshot) {
                final level = snapshot.data?.level ?? 1;
                return Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Text(
                      'Lv$level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // User Name
        Text(
          _userName,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: darkGray,
          ),
        ),
        const SizedBox(height: 4),

        // User Title
        Text(_userTitle, style: TextStyle(fontSize: 14, color: lightGray)),
        const SizedBox(height: 16),

        // Edit Profile Button
        ElevatedButton.icon(
          onPressed: () {
            // TODO: Navigate to edit profile
          },
          icon: const Icon(Icons.edit, size: 18),
          label: const Text('Edit Profile'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewSection(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
    ProfileStats stats,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGray,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.emoji_events,
                  iconColor: primaryGreen,
                  value: '${stats.skillsMastered}',
                  label: 'Skills Mastered',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.book,
                  iconColor: const Color(0xFF3B82F6),
                  value: '${stats.activeCourses}',
                  label: 'Active Courses',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard(
                  icon: Icons.calendar_today,
                  iconColor: const Color(0xFFFF6B35),
                  value: '${stats.weeksStreak}',
                  label: 'Weeks',
                  primaryGreen: primaryGreen,
                  darkGray: darkGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required Color primaryGreen,
    required Color darkGray,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: darkGray,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsCard(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
    ProfileStats stats,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to achievements
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.workspace_premium,
                  color: primaryGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Achievements',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Badges & Certificates',
                      style: TextStyle(fontSize: 12, color: lightGray),
                    ),
                  ],
                ),
              ),
              if (stats.newAchievements > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${stats.newAchievements} NEW',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (stats.newAchievements > 0) const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: lightGray),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLearningHistoryCard(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to learning history
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.history,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Past courses & lessons',
                      style: TextStyle(fontSize: 12, color: lightGray),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: lightGray),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutSection(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: _handleLogout,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.logout, color: Colors.red, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGray,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign out of your account',
                      style: TextStyle(fontSize: 12, color: lightGray),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: lightGray),
            ],
          ),
        ),
      ),
    );
  }
}
