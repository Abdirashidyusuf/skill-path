import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import '../auth/auth_binding.dart';
import '../explore/datasources/enrollment_remote_data_source.dart';
import '../explore/models/enrollment.dart';

class MyLearningView extends StatefulWidget {
  const MyLearningView({super.key});

  @override
  State<MyLearningView> createState() => _MyLearningViewState();
}

class _MyLearningViewState extends State<MyLearningView> {
  late EnrollmentRemoteDataSource _dataSource;
  Future<List<Enrollment>>? _enrollmentsFuture;
  String _selectedFilter = 'all'; // all, active, completed

  @override
  void initState() {
    super.initState();
    _dataSource = EnrollmentRemoteDataSource(ApiService());
    _loadEnrollments();
  }

  void _loadEnrollments() {
    final userId = AuthBinding.instance?.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      setState(() {
        _enrollmentsFuture = Future.value([]);
      });
      return;
    }

    setState(() {
      _enrollmentsFuture = _dataSource.fetchUserEnrollments(userId);
    });
  }

  List<Enrollment> _filterEnrollments(
    List<Enrollment> enrollments,
    String filter,
  ) {
    if (filter == 'all') return enrollments;
    return enrollments.where((e) => e.status == filter).toList();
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
          'My Learning',
          style: TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Tabs - Active / Completed (pill style, dynamic)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: Colors.white,
            child: Row(
              children: [
                _buildFilterTab(
                  'all',
                  'All',
                  _selectedFilter == 'all',
                  primaryGreen,
                  darkGray,
                ),
                const SizedBox(width: 12),
                _buildFilterTab(
                  'active',
                  'Active',
                  _selectedFilter == 'active',
                  primaryGreen,
                  darkGray,
                ),
                const SizedBox(width: 12),
                _buildFilterTab(
                  'completed',
                  'Completed',
                  _selectedFilter == 'completed',
                  primaryGreen,
                  darkGray,
                ),
              ],
            ),
          ),
          // Enrollments List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _loadEnrollments();
                await _enrollmentsFuture;
              },
              child: FutureBuilder<List<Enrollment>>(
                future: _enrollmentsFuture,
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
                            'Error loading enrollments',
                            style: TextStyle(color: lightGray, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _loadEnrollments,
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

                  final allEnrollments = snapshot.data ?? [];
                  final filteredEnrollments = _filterEnrollments(
                    allEnrollments,
                    _selectedFilter,
                  );

                  if (filteredEnrollments.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 64,
                            color: lightGray,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedFilter == 'all'
                                ? 'No enrollments yet'
                                : 'No ${_selectedFilter} courses',
                            style: TextStyle(color: lightGray, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              // Navigate to explore
                              Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.explore);
                            },
                            child: const Text('Explore Courses'),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredEnrollments.length,
                    itemBuilder: (context, index) {
                      final enrollment = filteredEnrollments[index];
                      return _buildEnrollmentCard(
                        enrollment,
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

  Widget _buildFilterTab(
    String filter,
    String label,
    bool isSelected,
    Color primaryGreen,
    Color darkGray,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? primaryGreen : const Color(0xFFE5E7EB),
            width: 1,
          ),
          boxShadow: isSelected
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : darkGray,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEnrollmentCard(
    Enrollment enrollment,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    final isCompleted = enrollment.status == 'completed';
    final statusColor = isCompleted ? primaryGreen : Colors.orange;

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
          onTap: () async {
            final userId = AuthBinding.instance?.currentUser?.id;
            await Navigator.of(context).pushNamed(
              AppRoutes.skillDetail,
              arguments: {
                'skillPathId': enrollment.skillPathId,
                'skillPathName': enrollment.skillPathName,
                if (userId != null && userId.isNotEmpty) 'userId': userId,
              },
            );
            // Refresh enrollments so progress % and bar update after returning
            _loadEnrollments();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.school, color: primaryGreen, size: 28),
                    ),
                    const SizedBox(width: 16),
                    // Title and Status
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            enrollment.skillPathName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: darkGray,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              enrollment.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Progress Percentage
                    Text(
                      '${enrollment.progressPercent}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ).copyWith(color: primaryGreen),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: enrollment.progressPercent / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
                  ),
                ),
                if (enrollment.startedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Started: ${_formatDate(enrollment.startedAt!)}',
                    style: TextStyle(fontSize: 12, color: lightGray),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
