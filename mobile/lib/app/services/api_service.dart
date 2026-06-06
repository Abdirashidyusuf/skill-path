import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;

import '../constants/api_config.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _buildUri(String path) {
    if (path.startsWith('http')) return Uri.parse(path);
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (kDebugMode) {
      developer.log('API Request: ${uri.toString()}', name: 'ApiService');
    }
    return uri;
  }

  Future<Map<String, dynamic>> get(String path) async {
    final uri = _buildUri(path);
    try {
      if (kDebugMode) {
        developer.log('GET $uri', name: 'ApiService');
      }
      final response = await _client
          .get(uri)
          .timeout(ApiConfig.defaultTimeout);
      return _handleResponse(response, uri);
    } catch (e, stackTrace) {
      _logError('GET', uri, e, stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = _buildUri(path);
    try {
      final bodyJson = jsonEncode(body ?? {});
      if (kDebugMode) {
        developer.log('POST $uri', name: 'ApiService');
        developer.log('Body: $bodyJson', name: 'ApiService');
      }
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: bodyJson,
          )
          .timeout(ApiConfig.defaultTimeout);
      return _handleResponse(response, uri);
    } catch (e, stackTrace) {
      _logError('POST', uri, e, stackTrace, body: body);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = _buildUri(path);
    try {
      final bodyJson = jsonEncode(body ?? {});
      if (kDebugMode) {
        developer.log('PATCH $uri', name: 'ApiService');
        developer.log('Body: $bodyJson', name: 'ApiService');
      }
      final response = await _client
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: bodyJson,
          )
          .timeout(ApiConfig.defaultTimeout);
      return _handleResponse(response, uri);
    } catch (e, stackTrace) {
      _logError('PATCH', uri, e, stackTrace, body: body);
      rethrow;
    }
  }

  Future<void> delete(String path) async {
    final uri = _buildUri(path);
    try {
      if (kDebugMode) {
        developer.log('DELETE $uri', name: 'ApiService');
      }
      final response = await _client
          .delete(uri)
          .timeout(ApiConfig.defaultTimeout);
      _handleResponse(response, uri);
    } catch (e, stackTrace) {
      _logError('DELETE', uri, e, stackTrace);
      rethrow;
    }
  }

  void _logError(String method, Uri uri, Object error, StackTrace stackTrace, {Map<String, dynamic>? body}) {
    if (kDebugMode) {
      developer.log(
        'API Error: $method $uri',
        name: 'ApiService',
        error: error,
        stackTrace: stackTrace,
      );
      if (body != null) {
        developer.log('Request body: ${jsonEncode(body)}', name: 'ApiService');
      }
      // Also print to console for web debugging
      print('❌ API Error [$method $uri]: $error');
      if (body != null) {
        print('Request body: ${jsonEncode(body)}');
      }
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response, Uri uri) {
    if (kDebugMode) {
      developer.log(
        'Response: ${response.statusCode} ${uri.path}',
        name: 'ApiService',
      );
    }

    // Handle empty responses
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {};
      }
      final error = ApiException('Empty response from server', statusCode: response.statusCode);
      if (kDebugMode) {
        print('❌ API Error: $error');
      }
      throw error;
    }

    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (kDebugMode) {
          developer.log('Success: ${response.statusCode}', name: 'ApiService');
        }
        return decoded;
      }

      // Handle validation errors (422 status with errors array)
      if (decoded.containsKey('errors') && decoded['errors'] is List) {
        final errors = decoded['errors'] as List;
        final errorMessages = errors
            .map((e) => e['msg']?.toString() ?? e.toString())
            .where((msg) => msg.isNotEmpty)
            .join(', ');
        final error = ApiException(
          errorMessages.isNotEmpty ? errorMessages : 'Validation error',
          statusCode: response.statusCode,
        );
        if (kDebugMode) {
          print('❌ Validation Error: $error');
          print('Errors: ${decoded['errors']}');
        }
        throw error;
      }

      // Handle regular error messages
      final message = decoded['error']?.toString() ?? 
                     decoded['message']?.toString() ?? 
                     'Unknown error';
      final error = ApiException(message, statusCode: response.statusCode);
      if (kDebugMode) {
        print('❌ API Error: $error');
        print('Response body: ${response.body}');
      }
      throw error;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      // If JSON parsing fails, throw a generic error
      final error = ApiException(
        'Invalid response from server: ${response.body}',
        statusCode: response.statusCode,
      );
      if (kDebugMode) {
        print('❌ JSON Parse Error: $error');
        print('Response body: ${response.body}');
      }
      throw error;
    }
  }
}

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

