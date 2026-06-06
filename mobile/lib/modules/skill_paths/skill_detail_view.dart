import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/services/api_service.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_binding.dart';
import 'datasources/module_remote_data_source.dart';
import 'datasources/resource_remote_data_source.dart';
import 'datasources/user_resource_status_remote_data_source.dart';
import 'models/module.dart';
import 'models/resource.dart';
import 'models/skill_path.dart';

class SkillDetailView extends StatefulWidget {
  const SkillDetailView({super.key});

  @override
  State<SkillDetailView> createState() => _SkillDetailViewState();
}

class _SkillDetailViewState extends State<SkillDetailView> {
  late ModuleRemoteDataSource _moduleDataSource;
  late ResourceRemoteDataSource _resourceDataSource;
  late UserResourceStatusRemoteDataSource _userResourceStatusDataSource;
  late AuthController _authController;
  Future<List<Module>>? _modulesFuture;
  Future<List<Resource>>? _resourcesFuture;
  Future<List<Map<String, dynamic>>>? _userResourceStatusesFuture;
  String _skillPathId = '';
  String _skillPathName = 'Skill Path';
  SkillPath? _skillPath;
  Set<String> _expandedModules = {}; // Track which modules are expanded
  int _overallProgress = 0; // Track overall progress percentage

  @override
  void initState() {
    super.initState();
    // Initialize data sources
    final apiService = ApiService();
    _moduleDataSource = ModuleRemoteDataSource(apiService);
    _resourceDataSource = ResourceRemoteDataSource(apiService);
    _userResourceStatusDataSource = UserResourceStatusRemoteDataSource(
      apiService,
    );
    _authController = AuthBinding.createController();

    // Try to get user from auth controller immediately
    print('Auth controller currentUser: ${_authController.currentUser?.id}');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final newSkillPathId = args?['skillPathId'] as String? ?? '';
    final newSkillPathName = args?['skillPathName'] as String? ?? 'Skill Path';

    print(
      'didChangeDependencies: newSkillPathId=$newSkillPathId, currentSkillPathId=$_skillPathId',
    );

    // Load data if skillPathId changed or if this is the first load
    if (newSkillPathId != _skillPathId || _modulesFuture == null) {
      print('Loading data: skillPathId changed or first load');
      _skillPathId = newSkillPathId;
      _skillPathName = newSkillPathName;
      _expandedModules.clear(); // Reset expanded modules
      _loadData();
    } else {
      print(
        'Skipping data load: skillPathId unchanged and data already loaded',
      );
    }
  }

  void _loadData() async {
    if (_skillPathId.isEmpty) {
      print('Skill Path ID is empty, cannot load data');
      setState(() {
        _modulesFuture = Future.value(<Module>[]);
        _resourcesFuture = Future.value(<Resource>[]);
      });
      return;
    }

    print('Loading data for skillPathId: $_skillPathId');

    // Load modules first
    final modulesFuture = _loadModules();
    setState(() {
      _modulesFuture = modulesFuture;
      // Initialize resources future to empty list to prevent null errors
      _resourcesFuture = Future.value(<Resource>[]);
    });

    // After modules are loaded, load resources and user statuses
    try {
      final modules = await modulesFuture;
      print('Loaded ${modules.length} modules');

      if (mounted) {
        setState(() {
          _resourcesFuture = _loadResources(modules);
          _userResourceStatusesFuture = _loadUserResourceStatuses();
        });

        // Load enrollment progress after resources are loaded
        _loadEnrollmentProgress();
      }
    } catch (e) {
      print('Error in _loadData: $e');
      if (mounted) {
        setState(() {
          _resourcesFuture = Future.value(<Resource>[]);
          _userResourceStatusesFuture = Future.value(<Map<String, dynamic>>[]);
        });
      }
    }
  }

  Future<void> _loadEnrollmentProgress() async {
    // Get user ID
    String? userId = _authController.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      userId = args?['userId'] as String?;
    }

    if (userId == null || userId.isEmpty || _skillPathId.isEmpty) {
      return;
    }

    try {
      // Fetch enrollment for this skill path
      final apiService = ApiService();
      final response = await apiService.get(
        '/api/user-skill-enrollments?userId=$userId&skillPathId=$_skillPathId',
      );

      final enrollments = response['data'] as List<dynamic>? ?? [];

      if (enrollments.isNotEmpty) {
        final enrollment = enrollments.first as Map<String, dynamic>;
        final progressPercent = enrollment['progressPercent'] as int? ?? 0;

        print('📊 Loaded enrollment progress: $progressPercent%');

        if (mounted) {
          setState(() {
            _overallProgress = progressPercent;
          });
        }
      }
    } catch (e) {
      print('Error loading enrollment progress: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _loadUserResourceStatuses() async {
    // Get user ID from auth controller
    String? userId = _authController.currentUser?.id;

    // If no user, try to get from route arguments
    if (userId == null || userId.isEmpty) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      userId = args?['userId'] as String?;
    }

    if (userId == null || userId.isEmpty) {
      return [];
    }

    try {
      return await _userResourceStatusDataSource.fetchUserResourceStatuses(
        userId: userId,
      );
    } catch (e) {
      print('Error loading user resource statuses: $e');
      return [];
    }
  }

  Future<void> _markResourceDone(Resource resource) async {
    // Get user ID from auth controller
    final userId = _authController.currentUser?.id;

    // If no user, try to get from route arguments (passed from home)
    String? finalUserId = userId;
    if ((finalUserId == null || finalUserId.isEmpty)) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      finalUserId = args?['userId'] as String?;
    }

    if (finalUserId == null || finalUserId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to mark resources as done'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      // Show loading
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Marking as done...'),
              ],
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Mark resource as done
      final result = await _userResourceStatusDataSource.markResourceDone(
        finalUserId,
        resource.id,
      );

      // Update progress immediately from API response
      final enrollment = result['enrollment'] as Map<String, dynamic>?;
      int? newProgressPercent;
      if (enrollment != null) {
        newProgressPercent = enrollment['progressPercent'] as int? ?? 0;
        print('✅ API returned progress: $newProgressPercent%');
        setState(() {
          _overallProgress = newProgressPercent!;
        });
      }

      // Reload user resource statuses and resources to update UI
      // Wait for statuses to reload before recalculating
      final updatedStatuses = await _loadUserResourceStatuses();
      print('✅ Reloaded ${updatedStatuses.length} resource statuses');

      // Reload enrollment progress from API to get the latest value
      await _loadEnrollmentProgress();

      // Recalculate progress with updated statuses
      if (_modulesFuture != null && _resourcesFuture != null) {
        final modules = await _modulesFuture!;
        final resources = await _resourcesFuture!;

        // Recalculate progress with fresh data
        final recalculatedProgress = _calculateOverallProgress(
          modules,
          resources,
          updatedStatuses,
        );

        print('✅ Recalculated progress: $recalculatedProgress%');

        // Use the API response progress (most accurate) or recalculated if API didn't return it
        // The _overallProgress should already be updated from _loadEnrollmentProgress()
        final finalProgress = newProgressPercent ?? _overallProgress;

        // If calculated is higher, use that (in case API hasn't updated yet)
        if (recalculatedProgress > finalProgress) {
          _overallProgress = recalculatedProgress;
        } else {
          _overallProgress = finalProgress;
        }

        print('✅ Final progress to display: $_overallProgress%');

        setState(() {
          _userResourceStatusesFuture = Future.value(updatedStatuses);
          // Reload resources to show updated completion status
          _resourcesFuture = _loadResources(modules);
        });
      } else {
        // If futures aren't ready, just update statuses
        setState(() {
          _userResourceStatusesFuture = Future.value(updatedStatuses);
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Resource marked as done!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error marking resource as done: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<List<Module>> _loadModules() async {
    if (_skillPathId.isEmpty) {
      print('❌ Cannot load modules: skillPathId is empty');
      return [];
    }
    try {
      print('🔄 Fetching modules for skillPathId: $_skillPathId');
      final modules = await _moduleDataSource.fetchModulesForSkillPath(
        _skillPathId,
      );
      print('✅ Fetched ${modules.length} modules from API');

      if (modules.isEmpty) {
        print('⚠️ No modules found for skillPathId: $_skillPathId');
        print('💡 Troubleshooting steps:');
        print('   1. Verify the skillPathId is correct: $_skillPathId');
        print('   2. Check database - modules must have skillPathId field');
        print(
          '   3. Verify API endpoint: /api/modules?skillPathId=$_skillPathId',
        );
        print('   4. Check API response in network tab');
      } else {
        print('📋 Module IDs: ${modules.map((m) => m.id).toList()}');
        print('📋 Module titles: ${modules.map((m) => m.title).toList()}');
        if (modules.first.skillPathId != null) {
          print('📋 First module skillPathId: ${modules.first.skillPathId}');
        }
      }

      // Extract skill path from first module if available
      if (modules.isNotEmpty && modules.first.skillPath != null) {
        if (mounted) {
          setState(() {
            _skillPath = modules.first.skillPath;
            // Update skill path name if we have it from the module
            if (_skillPath != null && _skillPathName == 'Skill Path') {
              _skillPathName = _skillPath!.name;
            }
          });
        }
      }
      return modules;
    } catch (e, stackTrace) {
      print('❌ Error loading modules: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  Future<List<Resource>> _loadResources(List<Module> modules) async {
    if (modules.isEmpty) {
      print('No modules to match resources against');
      return [];
    }

    try {
      // Get all module IDs for this skill path
      final moduleIds = modules.map((m) => m.id).toSet();
      print('Looking for resources matching module IDs: $moduleIds');

      // Fetch all resources
      print('Fetching all resources from API...');
      final allResources = await _resourceDataSource.fetchAllResources();
      print('Fetched ${allResources.length} total resources from API');

      // Filter resources that belong to modules in this skill path
      final filteredResources = allResources.where((r) {
        // Match by moduleId - this is the most reliable way
        if (r.moduleId == null || r.moduleId!.isEmpty) {
          return false;
        }
        final matches = moduleIds.contains(r.moduleId!);
        if (matches) {
          print('Matched resource: ${r.title} (moduleId: ${r.moduleId})');
        }
        return matches;
      }).toList();

      print(
        'Filtered to ${filteredResources.length} resources for this skill path',
      );
      return filteredResources;
    } catch (e, stackTrace) {
      print('Error loading resources: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  Future<void> _refresh() async {
    _loadData();
    await Future.wait([
      _modulesFuture!,
      _resourcesFuture!,
      _userResourceStatusesFuture ?? Future.value(<Map<String, dynamic>>[]),
    ]);
  }

  void _toggleModule(String moduleId) {
    setState(() {
      if (_expandedModules.contains(moduleId)) {
        _expandedModules.remove(moduleId);
      } else {
        _expandedModules.add(moduleId);
      }
    });
  }

  // Calculate module progress based on resources
  int _calculateModuleProgress(List<Resource> resources) {
    if (resources.isEmpty) return 0;
    final completed = resources.where((r) => r.isCompleted).length;
    return ((completed / resources.length) * 100).round();
  }

  // Calculate overall progress from user resource statuses
  int _calculateOverallProgress(
    List<Module> modules,
    List<Resource> allResources,
    List<Map<String, dynamic>> userResourceStatuses,
  ) {
    if (modules.isEmpty || allResources.isEmpty) return _overallProgress;

    // Get completed resource IDs from user statuses
    final completedResourceIds = userResourceStatuses
        .where((status) => status['status'] == 'completed')
        .map((status) => status['resourceId']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();

    // Count completed resources
    final totalResources = allResources.length;
    final completedResources = allResources
        .where((r) => completedResourceIds.contains(r.id))
        .length;

    if (totalResources == 0) return _overallProgress;
    return ((completedResources / totalResources) * 100).round();
  }

  // Check if resource is completed based on user statuses
  bool _isResourceCompleted(
    String resourceId,
    List<Map<String, dynamic>> userResourceStatuses,
  ) {
    return userResourceStatuses.any((status) {
      // Handle both populated object and string ID
      final statusResourceId = status['resourceId'];
      String? actualResourceId;

      if (statusResourceId is Map) {
        actualResourceId =
            statusResourceId['_id']?.toString() ??
            statusResourceId['id']?.toString();
      } else {
        actualResourceId = statusResourceId?.toString();
      }

      return actualResourceId == resourceId && status['status'] == 'completed';
    });
  }

  // Calculate total duration
  String _calculateTotalDuration(List<Resource> allResources) {
    final totalMinutes = allResources
        .where((r) => r.estimatedMinutes != null)
        .fold<int>(0, (sum, r) => sum + (r.estimatedMinutes ?? 0));

    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }

  // Get module status
  String _getModuleStatus(List<Resource> resources) {
    if (resources.isEmpty)
      return 'NOT_STARTED'; // Changed from 'LOCKED' to allow clicking
    final completed = resources.where((r) => r.isCompleted).length;
    if (completed == resources.length) return 'COMPLETED';
    if (completed > 0) return 'IN PROGRESS';
    return 'NOT_STARTED'; // Changed from 'LOCKED' to allow clicking
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGreen = Color(0xFF065F46);
    const darkGray = Color(0xFF1E293B);
    const lightGray = Color(0xFF9CA3AF);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Light gray background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: darkGray),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Skill Detail & Roadmap',
          style: TextStyle(
            color: darkGray,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: darkGray),
            onPressed: () {
              // TODO: Show menu
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Module>>(
        future: _modulesFuture ?? Future.value(<Module>[]),
        builder: (context, modulesSnapshot) {
          return FutureBuilder<List<Resource>>(
            future: _resourcesFuture ?? Future.value(<Resource>[]),
            builder: (context, resourcesSnapshot) {
              return FutureBuilder<List<Map<String, dynamic>>>(
                future:
                    _userResourceStatusesFuture ??
                    Future.value(<Map<String, dynamic>>[]),
                builder: (context, statusesSnapshot) {
                  final isLoading =
                      modulesSnapshot.connectionState != ConnectionState.done ||
                      resourcesSnapshot.connectionState !=
                          ConnectionState.done ||
                      statusesSnapshot.connectionState != ConnectionState.done;

                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (modulesSnapshot.hasError ||
                      resourcesSnapshot.hasError ||
                      statusesSnapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              modulesSnapshot.hasError
                                  ? 'Error loading modules'
                                  : resourcesSnapshot.hasError
                                  ? 'Error loading resources'
                                  : 'Error loading progress',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              modulesSnapshot.hasError
                                  ? modulesSnapshot.error.toString()
                                  : resourcesSnapshot.hasError
                                  ? resourcesSnapshot.error.toString()
                                  : statusesSnapshot.error.toString(),
                              style: TextStyle(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refresh,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final modules = modulesSnapshot.data ?? [];
                  final allResources = resourcesSnapshot.data ?? [];
                  final userResourceStatuses = statusesSnapshot.data ?? [];

                  // Update resources with completion status
                  final resourcesWithStatus = allResources.map((resource) {
                    final isCompleted = _isResourceCompleted(
                      resource.id,
                      userResourceStatuses,
                    );
                    return Resource(
                      id: resource.id,
                      title: resource.title,
                      resourceType: resource.resourceType,
                      url: resource.url,
                      description: resource.description,
                      displayOrder: resource.displayOrder,
                      estimatedMinutes: resource.estimatedMinutes,
                      status: isCompleted ? 'completed' : 'not_started',
                      isBookmarked: resource.isBookmarked,
                      completedAt: resource.completedAt,
                      lastUpdated: resource.lastUpdated,
                      moduleId: resource.moduleId,
                      moduleTitle: resource.moduleTitle,
                      skillPathId: resource.skillPathId,
                    );
                  }).toList();

                  // Debug output
                  print(
                    'UI: Displaying ${modules.length} modules and ${allResources.length} resources',
                  );
                  print(
                    'UI: User has ${userResourceStatuses.length} resource statuses',
                  );

                  // Calculate progress from completed resources
                  int calculatedProgress = _calculateOverallProgress(
                    modules,
                    resourcesWithStatus,
                    userResourceStatuses,
                  );

                  // Use the stored progress (from API) if it's available and higher than calculated
                  // Otherwise use calculated progress
                  int overallProgress = _overallProgress > calculatedProgress
                      ? _overallProgress
                      : calculatedProgress;

                  // If calculated is higher, update stored progress
                  if (calculatedProgress > _overallProgress) {
                    _overallProgress = calculatedProgress;
                    overallProgress = calculatedProgress;
                  }

                  print(
                    '📊 Displaying progress: $overallProgress% (stored: $_overallProgress%, calculated: $calculatedProgress%)',
                  );
                  final totalDuration = _calculateTotalDuration(
                    resourcesWithStatus,
                  );

                  return Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Skill Path Summary Card
                              _buildSkillPathCard(
                                context,
                                primaryGreen,
                                darkGreen,
                                darkGray,
                                overallProgress,
                                totalDuration,
                              ),
                              const SizedBox(height: 24),

                              // Learning Modules Section
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Learning Modules',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: darkGray,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primaryGreen.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${modules.length} Modules',
                                      style: TextStyle(
                                        color: primaryGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Modules List
                              if (modules.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(32.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.book_outlined,
                                          size: 64,
                                          color: Colors.grey.shade400,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No modules available',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...modules.map((module) {
                                  // Match resources to this module by moduleId
                                  final moduleResources =
                                      resourcesWithStatus.where((r) {
                                        // Match by moduleId - ensure both are not null and match
                                        if (r.moduleId == null ||
                                            module.id.isEmpty)
                                          return false;
                                        return r.moduleId == module.id;
                                      }).toList()..sort(
                                        (a, b) => (a.displayOrder ?? 0)
                                            .compareTo(b.displayOrder ?? 0),
                                      );
                                  final isExpanded = _expandedModules.contains(
                                    module.id,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 12.0,
                                    ),
                                    child: _buildModuleCard(
                                      context,
                                      primaryGreen,
                                      darkGray,
                                      lightGray,
                                      module,
                                      moduleResources,
                                      isExpanded,
                                      userResourceStatuses,
                                    ),
                                  );
                                }),
                              const SizedBox(
                                height: 100,
                              ), // Space for bottom button
                            ],
                          ),
                        ),
                      ),

                      // Resume Learning Button
                      Container(
                        padding: const EdgeInsets.all(20),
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
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                // TODO: Navigate to next resource or resume learning
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Resume Learning',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSkillPathCard(
    BuildContext context,
    Color primaryGreen,
    Color darkGreen,
    Color darkGray,
    int progress,
    String duration,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkGreen, darkGreen.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Matrix-like pattern overlay (simplified)
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: CustomPaint(painter: _MatrixPatternPainter()),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category and Duration tags
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _skillPath?.name.toUpperCase() ?? 'WEB DEVELOPMENT',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          duration,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                _skillPathName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Progress Section
              const Text(
                'Total Progress',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Keep it going! 🔥',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    '$progress%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
    Module module,
    List<Resource> resources,
    bool isExpanded,
    List<Map<String, dynamic>> userResourceStatuses,
  ) {
    final progress = _calculateModuleProgress(resources);
    final status = _getModuleStatus(resources);
    final isCompleted = status == 'COMPLETED';
    final isInProgress = status == 'IN PROGRESS';
    final isNotStarted = status == 'NOT_STARTED';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Module Header
          InkWell(
            onTap: () => _toggleModule(module.id), // Always allow clicking
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Status Icon
                  if (isCompleted)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 24,
                      ),
                    )
                  else if (isInProgress)
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        value: progress / 100,
                        strokeWidth: 3,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
                      ),
                    )
                  else
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.circle_outlined,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                    ),
                  const SizedBox(width: 12),

                  // Module Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (isCompleted)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'COMPLETED',
                                  style: TextStyle(
                                    color: primaryGreen,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            else if (isInProgress)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: primaryGreen,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'IN PROGRESS $progress%',
                                    style: TextStyle(
                                      color: primaryGreen,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            else if (isNotStarted)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade400,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'NOT STARTED',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          module.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkGray,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Chevron Icon
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: lightGray,
                  ),
                ],
              ),
            ),
          ),

          // Expanded Resources
          if (isExpanded) ...[
            ...resources.asMap().entries.map((entry) {
              final index = entry.key;
              final resource = entry.value;
              // Find the first incomplete resource
              final nextIndex = resources.indexWhere((r) => !r.isCompleted);
              final isNext = nextIndex != -1 && index == nextIndex;
              return _buildResourceItem(
                context,
                primaryGreen,
                darkGray,
                lightGray,
                resource,
                isNext,
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildResourceItem(
    BuildContext context,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
    Resource resource,
    bool isNext,
  ) {
    final isCompleted = resource.isCompleted;

    IconData resourceIcon;
    String resourceTypeLabel;

    switch (resource.resourceType) {
      case 'video':
        resourceIcon = Icons.play_circle_outline;
        resourceTypeLabel = 'Video';
        break;
      case 'documentation':
        resourceIcon = Icons.description_outlined;
        resourceTypeLabel = 'Docs';
        break;
      case 'article':
        resourceIcon = Icons.article_outlined;
        resourceTypeLabel = 'Article';
        break;
      default:
        resourceIcon = Icons.link;
        resourceTypeLabel = 'Link';
    }

    return Container(
      margin: EdgeInsets.only(left: 16, right: 16, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isNext ? primaryGreen.withOpacity(0.1) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: isNext ? Border.all(color: primaryGreen, width: 1) : null,
      ),
      child: InkWell(
        onTap: () => _openResource(resource),
        child: Row(
          children: [
            // Resource Icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isNext
                    ? primaryGreen.withOpacity(0.2)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                resourceIcon,
                color: isNext ? primaryGreen : Colors.grey.shade600,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),

            // Resource Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: darkGray,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    resourceTypeLabel,
                    style: TextStyle(fontSize: 12, color: lightGray),
                  ),
                ],
              ),
            ),

            // Status, Time, and Done Button
            if (isCompleted)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Done',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (resource.estimatedMinutes != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${resource.estimatedMinutes}m',
                        style: TextStyle(
                          color: isNext ? primaryGreen : lightGray,
                          fontSize: 12,
                          fontWeight: isNext
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  // Only show NEXT button for videos, not documentation
                  if (isNext && resource.resourceType != 'documentation')
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'NEXT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  // Done Button
                  ElevatedButton(
                    onPressed: () => _markResourceDone(resource),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Open resource URL
  Future<void> _openResource(Resource resource) async {
    if (resource.url.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No URL available for this resource')),
        );
      }
      return;
    }

    final uri = Uri.parse(resource.url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Opens in browser/app
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open: ${resource.url}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error opening URL: $e')));
      }
    }
  }
}

// Custom painter for matrix-like pattern
class _MatrixPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1;

    // Draw grid pattern
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
