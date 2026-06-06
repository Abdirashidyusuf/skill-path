import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../app/services/api_service.dart';
import '../skill_paths/datasources/module_remote_data_source.dart';
import '../skill_paths/datasources/resource_remote_data_source.dart';
import '../skill_paths/datasources/skill_path_remote_data_source.dart';
import '../skill_paths/models/skill_path.dart';

class CoursesView extends StatefulWidget {
  const CoursesView({super.key});

  @override
  State<CoursesView> createState() => _CoursesViewState();
}

class _CoursesViewState extends State<CoursesView> {
  late SkillPathRemoteDataSource _dataSource;
  late ModuleRemoteDataSource _moduleDataSource;
  late ResourceRemoteDataSource _resourceDataSource;
  Future<List<SkillPath>>? _coursesFuture;

  @override
  void initState() {
    super.initState();
    final api = ApiService();
    _dataSource = SkillPathRemoteDataSource(api);
    _moduleDataSource = ModuleRemoteDataSource(api);
    _resourceDataSource = ResourceRemoteDataSource(api);
    _loadCourses();
  }

  void _loadCourses() {
    setState(() {
      _coursesFuture = _dataSource.fetchSkillPaths();
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);
    const lightGray = Color(0xFF9CA3AF);
    const backgroundColor = Color(0xFFF3F4F6);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Courses',
          style: TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateCourseDialog(context),
        backgroundColor: primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadCourses();
          await _coursesFuture;
        },
        child: FutureBuilder<List<SkillPath>>(
          future: _coursesFuture,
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
                      onPressed: _loadCourses,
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

            final courses = snapshot.data ?? [];

            if (courses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.school_outlined, size: 64, color: lightGray),
                    const SizedBox(height: 16),
                    Text(
                      'No courses available',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: courses.length,
              itemBuilder: (context, index) {
                final course = courses[index];
                return _buildCourseCard(
                  course,
                  primaryGreen,
                  darkGray,
                  lightGray,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCourseCard(
    SkillPath course,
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
              AppRoutes.adminCourseDetail,
              arguments: {
                'skillPathId': course.id,
                'skillPathName': course.name,
              },
            );
          },
          onLongPress: () {
            _showCourseOptions(context, course, primaryGreen);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Course Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCourseIcon(course.iconName),
                    color: primaryGreen,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                // Course Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkGray,
                        ),
                      ),
                      if (course.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          course.description!,
                          style: TextStyle(fontSize: 14, color: lightGray),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: course.isActive
                        ? primaryGreen.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    course.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: course.isActive ? primaryGreen : lightGray,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Menu (edit/delete)
                IconButton(
                  onPressed: () =>
                      _showCourseOptions(context, course, primaryGreen),
                  icon: Icon(Icons.more_vert, color: lightGray),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
                // Arrow Icon
                Icon(Icons.chevron_right, color: lightGray),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCourseIcon(String? iconName) {
    if (iconName == null) return Icons.school;

    final lowerName = iconName.toLowerCase();
    if (lowerName == 'frontend' || lowerName == 'web') {
      return Icons.code;
    } else if (lowerName == 'backend') {
      return Icons.storage;
    } else if (lowerName == 'mobile') {
      return Icons.smartphone;
    } else if (lowerName == 'design') {
      return Icons.palette;
    } else if (lowerName == 'multimedia') {
      return Icons.video_library;
    } else {
      return Icons.school;
    }
  }

  void _showCourseOptions(
    BuildContext context,
    SkillPath course,
    Color primaryGreen,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Edit Course'),
              onTap: () {
                Navigator.pop(context);
                _showEditCourseDialog(context, course);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Course'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteCourseDialog(context, course);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCourseDialog(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);
    const lightGray = Color(0xFF9CA3AF);

    int currentStep = 1;
    String? createdSkillPathId;
    List<String> createdModuleIds = [];
    final nameController = TextEditingController();
    final slugController = TextEditingController();
    final descriptionController = TextEditingController();
    final List<TextEditingController> moduleTitleControllers = [];
    final List<TextEditingController> moduleDescriptionControllers = [];
    final List<TextEditingController> resourceTitleControllers = [];
    final List<TextEditingController> resourceUrlControllers = [];
    final List<TextEditingController> resourceDescriptionControllers = [];
    final List<TextEditingController> resourceMinutesControllers = [];
    final List<String> resourceTypes = [];
    final List<int> resourceModuleIndices = [];

    void addModule() {
      moduleTitleControllers.add(TextEditingController());
      moduleDescriptionControllers.add(TextEditingController());
    }

    void addResource() {
      resourceTitleControllers.add(TextEditingController());
      resourceUrlControllers.add(TextEditingController());
      resourceDescriptionControllers.add(TextEditingController());
      resourceMinutesControllers.add(TextEditingController());
      resourceTypes.add('documentation');
      resourceModuleIndices.add(0);
    }

    addModule();
    addResource();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close),
                          color: darkGray,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Create Course',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: darkGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Step indicator
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        _buildStepIndicator(
                          step: 1,
                          label: 'Course',
                          isActive: currentStep == 1,
                          isCompleted: currentStep > 1,
                          primaryGreen: primaryGreen,
                          lightGray: lightGray,
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: currentStep > 1
                                ? primaryGreen
                                : lightGray.withOpacity(0.5),
                          ),
                        ),
                        _buildStepIndicator(
                          step: 2,
                          label: 'Modules',
                          isActive: currentStep == 2,
                          isCompleted: currentStep > 2,
                          primaryGreen: primaryGreen,
                          lightGray: lightGray,
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: currentStep > 2
                                ? primaryGreen
                                : lightGray.withOpacity(0.5),
                          ),
                        ),
                        _buildStepIndicator(
                          step: 3,
                          label: 'Resources',
                          isActive: currentStep == 3,
                          isCompleted: false,
                          primaryGreen: primaryGreen,
                          lightGray: lightGray,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: currentStep == 1
                          ? _buildStep1Content(
                              nameController: nameController,
                              slugController: slugController,
                              descriptionController: descriptionController,
                              darkGray: darkGray,
                            )
                          : currentStep == 2
                          ? _buildStep2Content(
                              setState: setState,
                              moduleTitleControllers: moduleTitleControllers,
                              moduleDescriptionControllers:
                                  moduleDescriptionControllers,
                              addModule: addModule,
                              primaryGreen: primaryGreen,
                              darkGray: darkGray,
                              lightGray: lightGray,
                            )
                          : _buildStep3Content(
                              setState: setState,
                              resourceTitleControllers:
                                  resourceTitleControllers,
                              resourceUrlControllers: resourceUrlControllers,
                              resourceDescriptionControllers:
                                  resourceDescriptionControllers,
                              resourceMinutesControllers:
                                  resourceMinutesControllers,
                              resourceTypes: resourceTypes,
                              resourceModuleIndices: resourceModuleIndices,
                              moduleCount: createdModuleIds.length,
                              addResource: addResource,
                              primaryGreen: primaryGreen,
                              darkGray: darkGray,
                              lightGray: lightGray,
                            ),
                    ),
                  ),
                  // Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Row(
                      children: [
                        if (currentStep > 1)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  currentStep--;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: darkGray,
                                side: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Previous'),
                            ),
                          ),
                        if (currentStep > 1) const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (currentStep == 1) {
                                  final name = nameController.text.trim();
                                  final slug = slugController.text.trim();
                                  if (name.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Course Name is required',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  if (slug.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Slug is required'),
                                      ),
                                    );
                                    return;
                                  }
                                  try {
                                    final skillPath = await _dataSource
                                        .createSkillPath({
                                          'name': name,
                                          'slug': slug,
                                          'description': descriptionController
                                              .text
                                              .trim(),
                                          'isActive': true,
                                        });
                                    setState(() {
                                      createdSkillPathId = skillPath.id;
                                      currentStep = 2;
                                    });
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  }
                                } else if (currentStep == 2) {
                                  final titles = moduleTitleControllers
                                      .map((c) => c.text.trim())
                                      .toList();
                                  final invalid = titles.indexWhere(
                                    (t) => t.isEmpty,
                                  );
                                  if (invalid >= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Module Title is required for each module',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  try {
                                    if (createdModuleIds.isEmpty) {
                                      for (
                                        var i = 0;
                                        i < moduleTitleControllers.length;
                                        i++
                                      ) {
                                        final m = await _moduleDataSource
                                            .createModule({
                                              'skillPathId': createdSkillPathId,
                                              'title': moduleTitleControllers[i]
                                                  .text
                                                  .trim(),
                                              'description':
                                                  moduleDescriptionControllers[i]
                                                      .text
                                                      .trim(),
                                              'displayOrder': i + 1,
                                            });
                                        createdModuleIds.add(m.id);
                                      }
                                    }
                                    setState(() {
                                      currentStep = 3;
                                      while (resourceModuleIndices.length <
                                          resourceTitleControllers.length) {
                                        resourceModuleIndices.add(0);
                                      }
                                      for (
                                        var i = 0;
                                        i < resourceModuleIndices.length;
                                        i++
                                      ) {
                                        if (resourceModuleIndices[i] >=
                                            createdModuleIds.length) {
                                          resourceModuleIndices[i] = 0;
                                        }
                                      }
                                    });
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  }
                                } else {
                                  // Step 3 - Finish
                                  if (createdModuleIds.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'At least one module is required',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  for (
                                    var i = 0;
                                    i < resourceTitleControllers.length;
                                    i++
                                  ) {
                                    final title = resourceTitleControllers[i]
                                        .text
                                        .trim();
                                    final url = resourceUrlControllers[i].text
                                        .trim();
                                    if (title.isEmpty || url.isEmpty) continue;
                                    final moduleIdx = resourceModuleIndices[i]
                                        .clamp(0, createdModuleIds.length - 1);
                                    await _resourceDataSource.createResource({
                                      'moduleId': createdModuleIds[moduleIdx],
                                      'title': title,
                                      'resourceType': resourceTypes[i],
                                      'url': url,
                                      'description':
                                          resourceDescriptionControllers[i].text
                                              .trim(),
                                      'estimatedMinutes': int.tryParse(
                                        resourceMinutesControllers[i].text
                                            .trim(),
                                      ),
                                      'displayOrder': i + 1,
                                    });
                                  }
                                  if (dialogContext.mounted)
                                    Navigator.pop(dialogContext);
                                  _loadCourses();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Course created successfully',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(currentStep == 3 ? 'Finish' : 'Next'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepIndicator({
    required int step,
    required String label,
    required bool isActive,
    required bool isCompleted,
    required Color primaryGreen,
    required Color lightGray,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isCompleted
                ? primaryGreen
                : (isActive ? primaryGreen : lightGray.withOpacity(0.3)),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : Text(
                    '$step',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive || isCompleted
                ? FontWeight.bold
                : FontWeight.normal,
            color: isActive || isCompleted ? primaryGreen : lightGray,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1Content({
    required TextEditingController nameController,
    required TextEditingController slugController,
    required TextEditingController descriptionController,
    required Color darkGray,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Step 1: Create Course',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter the basic information for your course.',
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),
        _buildLabel('Course Name *'),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          decoration: _inputDecoration('Course Name *'),
        ),
        const SizedBox(height: 16),
        _buildLabel('Slug (URL-friendly)'),
        const SizedBox(height: 8),
        TextField(
          controller: slugController,
          decoration: _inputDecoration('Slug (URL-friendly)'),
        ),
        const SizedBox(height: 16),
        _buildLabel('Description'),
        const SizedBox(height: 8),
        TextField(
          controller: descriptionController,
          decoration: _inputDecoration('Description'),
          maxLines: 3,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStep2Content({
    required void Function(void Function()) setState,
    required List<TextEditingController> moduleTitleControllers,
    required List<TextEditingController> moduleDescriptionControllers,
    required VoidCallback addModule,
    required Color primaryGreen,
    required Color darkGray,
    required Color lightGray,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Step 2: Create Modules',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                addModule();
                setState(() {});
              },
              style: IconButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Add modules to organize your course content.',
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 16),
        ...List.generate(moduleTitleControllers.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Module ${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: moduleTitleControllers[i],
                    decoration: _inputDecoration('Module Title *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: moduleDescriptionControllers[i],
                    decoration: _inputDecoration('Description'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStep3Content({
    required void Function(void Function()) setState,
    required List<TextEditingController> resourceTitleControllers,
    required List<TextEditingController> resourceUrlControllers,
    required List<TextEditingController> resourceDescriptionControllers,
    required List<TextEditingController> resourceMinutesControllers,
    required List<String> resourceTypes,
    required List<int> resourceModuleIndices,
    required int moduleCount,
    required VoidCallback addResource,
    required Color primaryGreen,
    required Color darkGray,
    required Color lightGray,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Step 3: Create Resources',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                addResource();
                setState(() {});
              },
              style: IconButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Add learning resources like documentation and videos.',
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 16),
        ...List.generate(resourceTitleControllers.length, (i) {
          if (resourceModuleIndices.length <= i) {
            resourceModuleIndices.add(0);
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Resource ${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resourceTitleControllers[i],
                    decoration: _inputDecoration('Resource Title *'),
                  ),
                  const SizedBox(height: 12),
                  _buildLabel('Resource Type'),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: resourceTypes[i],
                        isExpanded: true,
                        items: ['documentation', 'video', 'article', 'other']
                            .map((t) {
                              return DropdownMenuItem(
                                value: t,
                                child: Text(t.toUpperCase()),
                              );
                            })
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            resourceTypes[i] = v;
                            setState(() {});
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resourceUrlControllers[i],
                    decoration: _inputDecoration('URL *'),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resourceDescriptionControllers[i],
                    decoration: _inputDecoration('Description'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: resourceMinutesControllers[i],
                    decoration: _inputDecoration('Estimated Minutes'),
                    keyboardType: TextInputType.number,
                  ),
                  if (moduleCount > 1) ...[
                    const SizedBox(height: 12),
                    _buildLabel('Module'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: resourceModuleIndices[i].clamp(
                            0,
                            moduleCount - 1,
                          ),
                          isExpanded: true,
                          items: List.generate(
                            moduleCount,
                            (j) => DropdownMenuItem(
                              value: j,
                              child: Text('Module ${j + 1}'),
                            ),
                          ),
                          onChanged: (v) {
                            if (v != null) {
                              resourceModuleIndices[i] = v;
                              setState(() {});
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF1F2937),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  void _showEditCourseDialog(BuildContext context, SkillPath course) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    final nameController = TextEditingController(text: course.name);
    final descriptionController = TextEditingController(
      text: course.description ?? '',
    );
    final slugController = TextEditingController(text: course.slug);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Edit Course header - green
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGreen.withOpacity(0.8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Edit Course',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLabel('Course Name'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameController,
                        decoration: _inputDecoration('Course Name'),
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Slug (URL-friendly)'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: slugController,
                        decoration: _inputDecoration('Slug'),
                      ),
                      const SizedBox(height: 16),
                      _buildLabel('Description'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        decoration: _inputDecoration('Description'),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE5E7EB),
                          foregroundColor: darkGray,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await _dataSource.updateSkillPath(course.id, {
                              'name': nameController.text.trim(),
                              'slug': slugController.text.trim(),
                              'description': descriptionController.text.trim(),
                              'isActive': course.isActive,
                            });
                            if (context.mounted) Navigator.pop(context);
                            _loadCourses();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Course updated successfully'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Update'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteCourseDialog(BuildContext context, SkillPath course) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Delete Course header - green
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: const BoxDecoration(
                  color: primaryGreen,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryGreen.withOpacity(0.8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Delete Course',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Are you sure you want to delete "${course.name}"? This action cannot be undone.',
                  style: const TextStyle(
                    fontSize: 15,
                    color: darkGray,
                    height: 1.4,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE5E7EB),
                          foregroundColor: darkGray,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await _dataSource.deleteSkillPath(course.id);
                            if (context.mounted) Navigator.pop(context);
                            _loadCourses();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Course deleted successfully'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
