import '../../app/services/api_service.dart';
import 'datasources/module_remote_data_source.dart';
import 'datasources/resource_remote_data_source.dart';
import 'datasources/skill_path_remote_data_source.dart';
import 'models/module.dart';
import 'models/resource.dart';
import 'models/skill_path.dart';

/// Controller for skill paths logic
class SkillPathController {
  SkillPathController({ApiService? apiService})
      : _skillPathDataSource = SkillPathRemoteDataSource(apiService ?? ApiService()),
        _moduleDataSource = ModuleRemoteDataSource(apiService ?? ApiService()),
        _resourceDataSource = ResourceRemoteDataSource(apiService ?? ApiService());
  final SkillPathRemoteDataSource _skillPathDataSource;
  final ModuleRemoteDataSource _moduleDataSource;
  final ResourceRemoteDataSource _resourceDataSource;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<List<SkillPath>> fetchSkillPaths() async {
    _isLoading = true;
    _error = null;
    try {
      return await _skillPathDataSource.fetchSkillPaths();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  Future<List<Module>> fetchModulesForSkillPath(String skillPathId) async {
    _isLoading = true;
    _error = null;
    try {
      return await _moduleDataSource.fetchModulesForSkillPath(skillPathId);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  Future<List<Resource>> fetchResourcesForModule(String moduleId) async {
    _isLoading = true;
    _error = null;
    try {
      return await _resourceDataSource.fetchResourcesForModule(moduleId);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
    }
  }
}

