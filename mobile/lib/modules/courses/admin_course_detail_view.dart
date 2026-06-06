import 'package:flutter/material.dart';

import '../../app/services/api_service.dart';
import '../skill_paths/datasources/module_remote_data_source.dart';
import '../skill_paths/datasources/resource_remote_data_source.dart';
import '../skill_paths/models/module.dart';
import '../skill_paths/models/resource.dart';

class AdminCourseDetailView extends StatefulWidget {
  const AdminCourseDetailView({super.key});

  @override
  State<AdminCourseDetailView> createState() => _AdminCourseDetailViewState();
}

class _AdminCourseDetailViewState extends State<AdminCourseDetailView> {
  late ModuleRemoteDataSource _moduleDataSource;
  late ResourceRemoteDataSource _resourceDataSource;
  Future<List<Module>>? _modulesFuture;
  String _skillPathId = '';
  String _skillPathName = 'Course';

  @override
  void initState() {
    super.initState();
    _moduleDataSource = ModuleRemoteDataSource(ApiService());
    _resourceDataSource = ResourceRemoteDataSource(ApiService());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final newSkillPathId = args?['skillPathId'] as String? ?? '';
    final newSkillPathName = args?['skillPathName'] as String? ?? 'Course';

    if (newSkillPathId != _skillPathId || _modulesFuture == null) {
      _skillPathId = newSkillPathId;
      _skillPathName = newSkillPathName;
      _loadModules();
    }
  }

  void _loadModules() {
    setState(() {
      _modulesFuture = _moduleDataSource.fetchModulesForSkillPath(_skillPathId);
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
        title: Text(
          _skillPathName,
          style: const TextStyle(
            color: darkGray,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateModuleDialog(context),
        backgroundColor: primaryGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadModules();
          await _modulesFuture;
        },
        child: FutureBuilder<List<Module>>(
          future: _modulesFuture,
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
                      'Error loading modules',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadModules,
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

            final modules = snapshot.data ?? [];

            if (modules.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.book_outlined, size: 64, color: lightGray),
                    const SizedBox(height: 16),
                    Text(
                      'No modules yet',
                      style: TextStyle(color: lightGray, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to create a module',
                      style: TextStyle(color: lightGray, fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final module = modules[index];
                return _buildModuleCard(
                  module,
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

  Widget _buildModuleCard(
    Module module,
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
      child: ExpansionTile(
        title: Text(
          module.title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkGray,
          ),
        ),
        subtitle: module.description != null && module.description!.isNotEmpty
            ? Text(
                module.description!,
                style: TextStyle(fontSize: 14, color: lightGray),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        leading: Icon(Icons.book, color: primaryGreen),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _showEditModuleDialog(context, module),
              color: Colors.blue,
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20),
              onPressed: () => _showDeleteModuleDialog(context, module),
              color: Colors.red,
            ),
            IconButton(
              icon: const Icon(Icons.add, size: 20),
              onPressed: () => _showCreateResourceDialog(context, module),
              color: primaryGreen,
            ),
          ],
        ),
        children: [
          FutureBuilder<List<Resource>>(
            future: _resourceDataSource.fetchResourcesForModule(module.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final resources = snapshot.data ?? [];

              if (resources.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No resources yet. Tap + to add one.',
                    style: TextStyle(color: lightGray),
                  ),
                );
              }

              return Column(
                children: resources.map((resource) {
                  return _buildResourceItem(
                    resource,
                    primaryGreen,
                    darkGray,
                    lightGray,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResourceItem(
    Resource resource,
    Color primaryGreen,
    Color darkGray,
    Color lightGray,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            resource.resourceType == 'video'
                ? Icons.video_library
                : Icons.article,
            size: 20,
            color: primaryGreen,
          ),
          const SizedBox(width: 12),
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
                if (resource.url.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    resource.url,
                    style: TextStyle(fontSize: 12, color: lightGray),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 18),
            onPressed: () => _showEditResourceDialog(context, resource),
            color: Colors.blue,
          ),
          IconButton(
            icon: const Icon(Icons.delete, size: 18),
            onPressed: () => _showDeleteResourceDialog(context, resource),
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  void _showCreateModuleDialog(BuildContext context) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final displayOrderController = TextEditingController(text: '1');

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
                        Icons.add_circle_outline,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Create Module',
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
                      _buildDialogLabel('Module Title'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        decoration: _buildDialogInputDecoration('Module Title'),
                      ),
                      const SizedBox(height: 16),
                      _buildDialogLabel('Description'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        decoration: _buildDialogInputDecoration('Description'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      _buildDialogLabel('Display Order'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: displayOrderController,
                        decoration: _buildDialogInputDecoration(
                          'Display Order',
                        ),
                        keyboardType: TextInputType.number,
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
                            await _moduleDataSource.createModule({
                              'skillPathId': _skillPathId,
                              'title': titleController.text.trim(),
                              'description': descriptionController.text.trim(),
                              'displayOrder':
                                  int.tryParse(displayOrderController.text) ??
                                  1,
                            });
                            if (context.mounted) Navigator.pop(context);
                            _loadModules();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Module created successfully'),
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
                        child: const Text('Create'),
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

  Widget _buildDialogLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF1F2937),
      ),
    );
  }

  InputDecoration _buildDialogInputDecoration(String hint) {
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

  void _showEditModuleDialog(BuildContext context, Module module) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    final titleController = TextEditingController(text: module.title);
    final descriptionController = TextEditingController(
      text: module.description ?? '',
    );
    final displayOrderController = TextEditingController(
      text: module.displayOrder.toString(),
    );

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
                        'Edit Module',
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
                      _buildDialogLabel('Module Title'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        decoration: _buildDialogInputDecoration('Module Title'),
                      ),
                      const SizedBox(height: 16),
                      _buildDialogLabel('Description'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: descriptionController,
                        decoration: _buildDialogInputDecoration('Description'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      _buildDialogLabel('Display Order'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: displayOrderController,
                        decoration: _buildDialogInputDecoration(
                          'Display Order',
                        ),
                        keyboardType: TextInputType.number,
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
                            await _moduleDataSource.updateModule(module.id, {
                              'title': titleController.text.trim(),
                              'description': descriptionController.text.trim(),
                              'displayOrder':
                                  int.tryParse(displayOrderController.text) ??
                                  module.displayOrder ??
                                  1,
                            });
                            if (context.mounted) Navigator.pop(context);
                            _loadModules();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Module updated successfully'),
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

  void _showDeleteModuleDialog(BuildContext context, Module module) {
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
                        'Delete Module',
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
                  'Are you sure you want to delete "${module.title}"? This will also delete all resources in this module.',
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
                            await _moduleDataSource.deleteModule(module.id);
                            if (context.mounted) Navigator.pop(context);
                            _loadModules();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Module deleted successfully'),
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

  void _showCreateResourceDialog(BuildContext context, Module module) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    final titleController = TextEditingController();
    final urlController = TextEditingController();
    final descriptionController = TextEditingController();
    final displayOrderController = TextEditingController(text: '1');
    final estimatedMinutesController = TextEditingController();
    String selectedType = 'documentation';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                          Icons.add_link,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Create Resource',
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
                        _buildDialogLabel('Resource Title'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: titleController,
                          decoration: _buildDialogInputDecoration(
                            'Resource Title',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Resource Type'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedType,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF1F2937),
                              ),
                              items:
                                  [
                                    'documentation',
                                    'video',
                                    'article',
                                    'other',
                                  ].map((t) {
                                    return DropdownMenuItem(
                                      value: t,
                                      child: Text(t.toUpperCase()),
                                    );
                                  }).toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => selectedType = v);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('URL'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: urlController,
                          decoration: _buildDialogInputDecoration('URL'),
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Description'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: descriptionController,
                          decoration: _buildDialogInputDecoration(
                            'Description',
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Display Order'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: displayOrderController,
                          decoration: _buildDialogInputDecoration(
                            'Display Order',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Estimated Minutes'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: estimatedMinutesController,
                          decoration: _buildDialogInputDecoration(
                            'Estimated Minutes',
                          ),
                          keyboardType: TextInputType.number,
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
                              final resourceData = <String, dynamic>{
                                'moduleId': module.id,
                                'title': titleController.text.trim(),
                                'resourceType': selectedType,
                                'url': urlController.text.trim(),
                                'description': descriptionController.text
                                    .trim(),
                                'displayOrder':
                                    int.tryParse(displayOrderController.text) ??
                                    1,
                              };
                              if (estimatedMinutesController.text.isNotEmpty) {
                                final minutes = int.tryParse(
                                  estimatedMinutesController.text,
                                );
                                if (minutes != null) {
                                  resourceData['estimatedMinutes'] = minutes;
                                }
                              }
                              await _resourceDataSource.createResource(
                                resourceData,
                              );
                              if (context.mounted) Navigator.pop(context);
                              _loadModules();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Resource created successfully',
                                    ),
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
                          child: const Text('Create'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditResourceDialog(BuildContext context, Resource resource) {
    const primaryGreen = Color(0xFF10B981);
    const darkGray = Color(0xFF1F2937);

    final titleController = TextEditingController(text: resource.title);
    final urlController = TextEditingController(text: resource.url);
    final descriptionController = TextEditingController(
      text: resource.description ?? '',
    );
    final displayOrderController = TextEditingController(
      text: resource.displayOrder?.toString() ?? '1',
    );
    final estimatedMinutesController = TextEditingController(
      text: resource.estimatedMinutes?.toString() ?? '',
    );
    String selectedType = resource.resourceType;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                          'Edit Resource',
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
                        _buildDialogLabel('Resource Title'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: titleController,
                          decoration: _buildDialogInputDecoration(
                            'Resource Title',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Resource Type'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedType,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Color(0xFF1F2937),
                              ),
                              items:
                                  [
                                    'documentation',
                                    'video',
                                    'article',
                                    'other',
                                  ].map((t) {
                                    return DropdownMenuItem(
                                      value: t,
                                      child: Text(t.toUpperCase()),
                                    );
                                  }).toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => selectedType = v);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('URL'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: urlController,
                          decoration: _buildDialogInputDecoration('URL'),
                          keyboardType: TextInputType.url,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Description'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: descriptionController,
                          decoration: _buildDialogInputDecoration(
                            'Description',
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Display Order'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: displayOrderController,
                          decoration: _buildDialogInputDecoration(
                            'Display Order',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildDialogLabel('Estimated Minutes'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: estimatedMinutesController,
                          decoration: _buildDialogInputDecoration(
                            'Estimated Minutes',
                          ),
                          keyboardType: TextInputType.number,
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
                              final resourceData = <String, dynamic>{
                                'title': titleController.text.trim(),
                                'resourceType': selectedType,
                                'url': urlController.text.trim(),
                                'description': descriptionController.text
                                    .trim(),
                                'displayOrder':
                                    int.tryParse(displayOrderController.text) ??
                                    resource.displayOrder ??
                                    1,
                              };
                              if (estimatedMinutesController.text.isNotEmpty) {
                                final minutes = int.tryParse(
                                  estimatedMinutesController.text,
                                );
                                if (minutes != null) {
                                  resourceData['estimatedMinutes'] = minutes;
                                }
                              }
                              await _resourceDataSource.updateResource(
                                resource.id,
                                resourceData,
                              );
                              if (context.mounted) Navigator.pop(context);
                              _loadModules();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Resource updated successfully',
                                    ),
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
      ),
    );
  }

  void _showDeleteResourceDialog(BuildContext context, Resource resource) {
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
                        'Delete Resource',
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
                  'Are you sure you want to delete "${resource.title}"?',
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
                            await _resourceDataSource.deleteResource(
                              resource.id,
                            );
                            if (context.mounted) Navigator.pop(context);
                            _loadModules();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Resource deleted successfully',
                                  ),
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
