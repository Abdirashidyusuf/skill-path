import '../../../app/services/api_service.dart';
import '../models/skill_path.dart';

class SkillPathRemoteDataSource {
  SkillPathRemoteDataSource(this._client);

  final ApiService _client;

  Future<List<SkillPath>> fetchSkillPaths() async {
    final response = await _client.get('/api/skill-paths');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => SkillPath.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SkillPath> createSkillPath(Map<String, dynamic> data) async {
    final response = await _client.post('/api/skill-paths', body: data);
    return SkillPath.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<SkillPath> updateSkillPath(String id, Map<String, dynamic> data) async {
    final response = await _client.patch('/api/skill-paths/$id', body: data);
    return SkillPath.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteSkillPath(String id) async {
    await _client.delete('/api/skill-paths/$id');
  }
}

