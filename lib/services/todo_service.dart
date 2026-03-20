import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_model.dart';

class TodoService {
  static const String _key = 'todo_list';

  // โหลดข้อมูลทั้งหมดจาก Local Storage
  Future<List<TodoModel>> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);

    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((item) => TodoModel.fromMap(item)).toList();
  }

  // บันทึกข้อมูลทั้งหมดลง Local Storage
  Future<void> saveTodos(List<TodoModel> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString =
        json.encode(todos.map((todo) => todo.toMap()).toList());
    await prefs.setString(_key, jsonString);
  }
}