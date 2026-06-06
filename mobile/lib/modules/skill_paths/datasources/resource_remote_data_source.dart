import '../../../app/services/api_service.dart';
import '../models/resource.dart';

class ResourceRemoteDataSource {
  ResourceRemoteDataSource(this._client);

  final ApiService _client;

  /// Fetch all resources. The API returns { data: [...] }
  Future<List<Resource>> fetchAllResources() async {
    final response = await _client.get('/api/resources');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => Resource.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Fetch resources for a specific module
  Future<List<Resource>> fetchResourcesForModule(String moduleId) async {
    final response = await _client.get('/api/resources?moduleId=$moduleId');
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => Resource.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Resource> createResource(Map<String, dynamic> data) async {
    final response = await _client.post('/api/resources', body: data);
    return Resource.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Resource> updateResource(String id, Map<String, dynamic> data) async {
    final response = await _client.patch('/api/resources/$id', body: data);
    return Resource.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteResource(String id) async {
    await _client.delete('/api/resources/$id');
  }
}

