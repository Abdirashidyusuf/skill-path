import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import '../skill_paths/datasources/skill_path_remote_data_source.dart';
import '../skill_paths/models/skill_path.dart';

class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  late SkillPathRemoteDataSource _dataSource;
  Future<List<SkillPath>>? _skillPathsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _dataSource = SkillPathRemoteDataSource(ApiService());
    _loadSkillPaths();
  }

  void _loadSkillPaths() {
    setState(() {
      _skillPathsFuture = _dataSource.fetchSkillPaths();
    });
  }

  List<SkillPath> _filterSkillPaths(List<SkillPath> skillPaths, String query) {
    if (query.isEmpty) return skillPaths;
    final lowerQuery = query.toLowerCase();
    return skillPaths.where((path) {
      return path.name.toLowerCase().contains(lowerQuery) ||
          (path.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);
    const lightGray = Color(0xFF9CA3AF);
    const backgroundColor = Color(0xFFF9FAFB);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Explore',
          style: TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search courses...',
                prefixIcon: const Icon(Icons.search, color: lightGray),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: lightGray),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: backgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          // Skill Paths List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _loadSkillPaths();
                await _skillPathsFuture;
              },
              child: FutureBuilder<List<SkillPath>>(
                future: _skillPathsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading courses',
                            style: TextStyle(color: lightGray, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _loadSkillPaths,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final allSkillPaths = snapshot.data ?? [];
                  final filteredPaths = _filterSkillPaths(
                    allSkillPaths,
                    _searchQuery,
                  );

                  if (filteredPaths.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _searchQuery.isNotEmpty
                                ? Icons.search_off
                                : Icons.explore_outlined,
                            size: 64,
                            color: lightGray,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No courses found'
                                : 'No courses available',
                            style: TextStyle(color: lightGray, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredPaths.length,
                    itemBuilder: (context, index) {
                      final skillPath = filteredPaths[index];
                      return _buildSkillPathCard(
                        skillPath,
                        primaryGreen,
                        darkGray,
                        lightGray,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillPathCard(
    SkillPath skillPath,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRoutes.skillDetail,
              arguments: {
                'skillPathId': skillPath.id,
                'skillPathName': skillPath.name,
              },
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _getIconColor(skillPath.iconName).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getIcon(skillPath.iconName),
                    color: _getIconColor(skillPath.iconName),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skillPath.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkGray,
                        ),
                      ),
                      if (skillPath.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          skillPath.description!,
                          style: TextStyle(fontSize: 14, color: lightGray),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Status Badge
                if (!skillPath.isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Inactive',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: lightGray,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: lightGray, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIcon(String? iconName) {
    if (iconName == null) return Icons.school;

    final lowerName = iconName.toLowerCase();
    if (lowerName.contains('frontend') || lowerName.contains('web')) {
      return Icons.code;
    } else if (lowerName.contains('backend')) {
      return Icons.storage;
    } else if (lowerName.contains('mobile')) {
      return Icons.smartphone;
    } else if (lowerName.contains('design')) {
      return Icons.palette;
    } else if (lowerName.contains('multimedia')) {
      return Icons.video_library;
    } else if (lowerName.contains('networking')) {
      return Icons.network_check;
    } else if (lowerName.contains('full') || lowerName.contains('stack')) {
      return Icons.layers;
    } else {
      return Icons.school;
    }
  }

  Color _getIconColor(String? iconName) {
    if (iconName == null) return const Color(0xFF10B981);

    final lowerName = iconName.toLowerCase();
    if (lowerName.contains('frontend') || lowerName.contains('web')) {
      return const Color(0xFFFF6B35);
    } else if (lowerName.contains('backend')) {
      return const Color(0xFF3B82F6);
    } else if (lowerName.contains('mobile')) {
      return const Color(0xFF8B5CF6);
    } else if (lowerName.contains('design')) {
      return const Color(0xFFEC4899);
    } else if (lowerName.contains('multimedia')) {
      return const Color(0xFFEC4899);
    } else if (lowerName.contains('networking')) {
      return const Color(0xFF3B82F6);
    } else if (lowerName.contains('full') || lowerName.contains('stack')) {
      return const Color(0xFF8B5CF6);
    } else {
      return const Color(0xFF10B981);
    }
  }
}
