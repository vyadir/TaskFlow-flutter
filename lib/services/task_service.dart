// Cliente HTTP para la API REST del backend.
// En Docker, la base URL es '/api' (nginx proxia hacia el backend).
// Para desarrollo local cambiar _base a 'http://localhost:4000/api'.
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class TaskService {
  // In Docker: nginx proxies /api → backend. For local dev change to http://localhost:4000
  static const _base = '/api';

  static Uri _uri(String path, [Map<String, String>? params]) {
    final uri = Uri.parse('$_base$path');
    return params != null ? uri.replace(queryParameters: params) : uri;
  }

  static Future<List<Task>> getAll({
    String? status,
    String? priority,
    String? search,
  }) async {
    final params = <String, String>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (priority != null && priority.isNotEmpty) params['priority'] = priority;
    if (search != null && search.isNotEmpty) params['search'] = search;

    final res = await http.get(_uri('/tasks', params.isEmpty ? null : params));
    _checkStatus(res);
    final list = json.decode(res.body) as List;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Task> create(TaskFormData data) async {
    final res = await http.post(
      _uri('/tasks'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    );
    _checkStatus(res);
    return Task.fromJson(json.decode(res.body) as Map<String, dynamic>);
  }

  static Future<Task> update(int id, TaskFormData data) async {
    final res = await http.put(
      _uri('/tasks/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    );
    _checkStatus(res);
    return Task.fromJson(json.decode(res.body) as Map<String, dynamic>);
  }

  static Future<void> delete(int id) async {
    final res = await http.delete(_uri('/tasks/$id'));
    _checkStatus(res);
  }

  static void _checkStatus(http.Response res) {
    if (res.statusCode >= 400) {
      final body = json.decode(res.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Error ${res.statusCode}');
    }
  }
}
