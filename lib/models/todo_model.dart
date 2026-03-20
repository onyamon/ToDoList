import 'dart:convert';

class TodoModel {
  String id;
  String title;
  bool isCompleted;
  DateTime createdAt;

  TodoModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

  // แปลง Object เป็น Map เพื่อบันทึกลง SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // แปลง Map กลับมาเป็น Object
  factory TodoModel.fromMap(Map<String, dynamic> map) {
    return TodoModel(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // แปลงเป็น JSON String
  String toJson() => json.encode(toMap());

  // แปลงจาก JSON String
  factory TodoModel.fromJson(String source) =>
      TodoModel.fromMap(json.decode(source));
}