import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/task_model.dart';

/// Service REST API untuk mengambil dan mengirim data tugas dari MockAPI.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = 'https://6b2e6b75e8db50601fe2157d.mockapi.io';
  static const String todosEndpoint = '$baseUrl/study_planner';
  static const Duration requestTimeout = Duration(seconds: 10);

  /// Mengambil daftar tugas dari server (GET /study_planner).
  Future<List<TaskModel>> fetchTasks({int limit = 12}) async {
    final uri = Uri.parse(todosEndpoint);
    try {
      final response = await _client.get(uri).timeout(requestTimeout);
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body) as List<dynamic>;
        return decoded
            .take(limit)
            .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Gagal memuat tugas (HTTP ${response.statusCode})');
    } on TimeoutException {
      throw TimeoutException(
        'Koneksi timeout setelah ${requestTimeout.inSeconds} detik.',
      );
    } catch (e) {
      throw Exception('Tidak dapat terhubung ke server: $e');
    }
  }

  /// Mengirim tugas baru ke server (POST /study_planner).
  Future<TaskModel> createTask(TaskModel task) async {
    final uri = Uri.parse(todosEndpoint);
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(task.toJson()),
          )
          .timeout(requestTimeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return TaskModel.fromJson({
          ...decoded,
          'title': task.title,
          'dueDate': task.dueDate.toIso8601String(),
          'isDone': task.isDone,
        });
      }
      throw Exception('Gagal mengirim tugas (HTTP ${response.statusCode})');
    } on TimeoutException {
      throw TimeoutException(
        'Permintaan timeout setelah ${requestTimeout.inSeconds} detik.',
      );
    } catch (e) {
      throw Exception('Gagal mengirim ke server: $e');
    }
  }
}
