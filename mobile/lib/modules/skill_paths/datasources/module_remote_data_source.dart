import '../../../app/services/api_service.dart';
import '../models/module.dart';

class ModuleRemoteDataSource {
  ModuleRemoteDataSource(this._client);

  final ApiService _client;

  /// Fetch all modules. The API returns { data: [...] }
  Future<List<Module>> fetchAllModules() async {
    final response = await _client.get('/api/modules');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => Module.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetch modules for a given skillPathId. The API returns { data: [...] }
  Future<List<Module>> fetchModulesForSkillPath(String skillPathId) async {
    try {
      print('🔍 Fetching modules for skillPathId: $skillPathId');
      final response = await _client.get('/api/modules?skillPathId=$skillPathId');
      print('📦 API Response: $response');
      
      final data = response['data'] as List<dynamic>? ?? [];
      print('📊 Found ${data.length} modules in response');
      
      if (data.isEmpty) {
        print('⚠️ Warning: No modules returned for skillPathId: $skillPathId');
        print('💡 Check if:');
        print('   1. Modules exist in database with skillPathId field');
        print('   2. skillPathId matches exactly: $skillPathId');
        print('   3. API is correctly filtering by skillPathId');
      }
      
      final modules = data
          .map((e) {
            try {
              return Module.fromJson(e as Map<String, dynamic>);
            } catch (error) {
              print('❌ Error parsing module: $e');
              print('   Error: $error');
              rethrow;
            }
          })
          .toList();
      
      print('✅ Successfully parsed ${modules.length} modules');
      return modules;
    } catch (e, stackTrace) {
      print('❌ Error fetching modules for skillPathId $skillPathId: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<Module> createModule(Map<String, dynamic> data) async {
    final response = await _client.post('/api/modules', body: data);
    return Module.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Module> updateModule(String id, Map<String, dynamic> data) async {
    final response = await _client.patch('/api/modules/$id', body: data);
    return Module.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteModule(String id) async {
    await _client.delete('/api/modules/$id');
  }
}

