import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class TaskRepository {
  final String baseUrl = "https://69248d673ad095fb8474add5.mockapi.io/tasks";

  Future<List<TaskModel>> getTasks() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List<dynamic>;
      return data.map((e) => TaskModel.fromJson(e)).toList();
    }
    throw Exception('Failed to load tasks');
  }

  Future<TaskModel> addTask(TaskModel task) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return TaskModel.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to add task');
  }

  Future<TaskModel> updateTask(TaskModel task) async {
    final url = "$baseUrl/${task.id}";
    final res = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toJson()),
    );
    if (res.statusCode == 200) return TaskModel.fromJson(jsonDecode(res.body));
    throw Exception('Failed to update task');
  }

  Future<void> deleteTask(String id) async {
    final url = "$baseUrl/$id";
    final res = await http.delete(Uri.parse(url));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Failed to delete task');
    }
  }
}
