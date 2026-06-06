import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import '../auth/auth_binding.dart';
import '../skill_paths/datasources/skill_path_remote_data_source.dart';
import '../skill_paths/models/skill_path.dart';

/// Home/Dashboard view matching the reference design
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final SkillPathRemoteDataSource _skillPathDataSource;
  Future<List<SkillPath>>? _skillPathsFuture;

  // Mock streak data - in real app, calculate from user activity
  final int _streak = 12;

  String _getUserName() {
    final user = AuthBinding.instance?.currentUser;
    if (user?.fullName != null && user!.fullName.isNotEmpty) {
      // Extract first name from full name
      final nameParts = user.fullName.split(' ');
      return nameParts.isNotEmpty ? nameParts[0] : user.fullName;
    }
    return 'User'; // Fallback if no user is logged in
  }

  @override
  void initState() {
    super.initState();
    final apiService = ApiService();
    _skillPathDataSource = SkillPathRemoteDataSource(apiService);
    _skillPathsFuture = _loadSkillPaths();
  }

  Future<List<SkillPath>> _loadSkillPaths() {
    return _skillPathDataSource.fetchSkillPaths();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);
    const lightGray = Color(0xFF9CA3AF);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            _buildHeader(primaryGreen, darkGray, lightGray),

            // Search Bar
            _buildSearchBar(lightGray),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Browse Categories Section
                    _buildBrowseCategoriesSection(
                      primaryGreen,
                      darkGray,
                      lightGray,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Color primaryGreen, Color darkGray, Color lightGray) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          // Profile Icon - Green outline circle
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: primaryGreen, width: 2),
            ),
            child: Icon(Icons.person, color: primaryGreen, size: 24),
          ),
          const SizedBox(width: 12),

          // Welcome Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WELCOME BACK',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: lightGray,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hello, ${_getUserName()}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkGray,
                  ),
                ),
              ],
            ),
          ),

          // Streak Icon
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFFFF6B35),
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_streak',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF6B35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Notification Bell
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.black87,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(Color lightGray) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(Icons.search, color: lightGray, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Find a new skill...',
                  hintStyle: TextStyle(color: lightGray, fontSize: 15),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseCategoriesSection(
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Browse Categories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkGray,
            ),
          ),
          const SizedBox(height: 16),

          // Categories Grid
          FutureBuilder<List<SkillPath>>(
            future: _skillPathsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading categories',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              }

              final categories = snapshot.data ?? [];

              if (categories.isEmpty) {
                return Center(
                  child: Text(
                    'No categories available',
                    style: TextStyle(color: lightGray),
                  ),
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.92,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return _buildCategoryCard(
                    category,
                    primaryGreen,
                    darkGray,
                    lightGray,
                    index,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    SkillPath category,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
    int index,
  ) {
    // Category colors and icons mapping
    final categoryData = _getCategoryData(category.name, index);

    return GestureDetector(
      onTap: () {
        // Navigate to skill detail page when category is clicked
        // Get user ID from auth controller if available
        final authController = AuthBinding.instance;
        final userId = authController?.currentUser?.id;

        Navigator.of(context).pushNamed(
          AppRoutes.skillDetail,
          arguments: {
            'skillPathId': category.id,
            'skillPathName': category.name,
            if (userId != null && userId.isNotEmpty) 'userId': userId,
          },
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon - fixed size
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (categoryData['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryData['icon'] as IconData,
                    color: categoryData['color'] as Color,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 10),
                // Category Name - fixed single line
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: darkGray,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Category Subtitle - fixed two lines max
                Text(
                  _getCategorySubtitle(category.name),
                  style: TextStyle(fontSize: 11, color: lightGray),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Badge (if needed) - positioned absolutely
          if (categoryData['badge'] != null)
            Positioned(
              top: -8,
              right: -8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: categoryData['badgeColor'] as Color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  categoryData['badge'] as String,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getCategoryData(String categoryName, int index) {
    const primaryGreen = Color(0xFF10B981);

    // Map category names to icons, colors, and badges matching the image
    final categoryMap = {
      'Networking': {
        'icon': Icons.account_tree_outlined, // Interconnected dots/network icon
        'color': const Color(0xFF3B82F6), // Blue
      },
      'Multimedia': {
        'icon': Icons.folder_outlined, // Folder with play button
        'color': const Color(0xFFEC4899), // Pink
      },
      'Full Stack': {
        'icon': Icons.layers_outlined, // Layered icon
        'color': const Color(0xFF8B5CF6), // Purple
        'badge': 'HOT',
        'badgeColor': primaryGreen,
      },
      'Frontend': {
        'icon': Icons.code_outlined, // Browser/code editor icon
        'color': const Color(0xFFFF6B35), // Orange
      },
      'Database Admin': {
        'icon': Icons.storage_outlined, // Stacked horizontal lines
        'color': primaryGreen, // Green
      },
      'Backend': {
        'icon': Icons.dns_outlined, // Server rack/database symbol
        'color': const Color(0xFF6B7280), // Grey
        'badge': 'NEW',
        'badgeColor': const Color(0xFF8B5CF6), // Purple
      },
      // Fallback mappings for existing categories
      'Technology': {
        'icon': Icons.account_tree,
        'color': const Color(0xFF3B82F6),
      },
      'Creative Arts': {'icon': Icons.folder, 'color': const Color(0xFFEC4899)},
      'Business': {
        'icon': Icons.layers,
        'color': const Color(0xFF8B5CF6),
        'badge': 'HOT',
        'badgeColor': primaryGreen,
      },
      'Languages': {'icon': Icons.code, 'color': const Color(0xFFFF6B35)},
      'Growth': {'icon': Icons.storage, 'color': primaryGreen},
      'Marketing': {
        'icon': Icons.dns,
        'color': const Color(0xFF6B7280),
        'badge': 'NEW',
        'badgeColor': const Color(0xFF8B5CF6),
      },
    };

    // Try to match by name, otherwise use default
    final matched = categoryMap[categoryName];
    if (matched != null) {
      return matched;
    }

    // Default fallback
    final defaultIcons = [
      Icons.account_tree,
      Icons.folder,
      Icons.layers,
      Icons.code,
      Icons.storage,
      Icons.dns,
    ];
    final defaultColors = [
      const Color(0xFF3B82F6),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
      const Color(0xFFFF6B35),
      primaryGreen,
      const Color(0xFF6B7280),
    ];

    return {
      'icon': defaultIcons[index % defaultIcons.length],
      'color': defaultColors[index % defaultColors.length],
    };
  }

  String _getCategorySubtitle(String categoryName) {
    // Map category names to subtitles matching the image
    final subtitles = {
      'Networking': 'Protocols & Security',
      'Multimedia': 'Audio, Video & Graphics',
      'Full Stack': 'Web & App Development',
      'Frontend': 'UI/UX Implementation',
      'Database Admin': 'Data Management',
      'Backend': 'Server & API Logic',
      // Fallback for existing categories
      'Technology': 'Tech & Innovation',
      'Creative Arts': 'Design & Creativity',
      'Business': 'Business & Management',
      'Languages': 'Language Learning',
      'Growth': 'Personal Development',
      'Marketing': 'Marketing & Sales',
    };
    return subtitles[categoryName] ?? 'Explore Courses';
  }
}
