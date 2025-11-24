import 'package:hive/hive.dart';

part 'todo.g.dart';

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final bool isDone;

  @HiveField(4)
  final int createdAt;

  @HiveField(5)
  final int updatedAt;

  @HiveField(6)
  final int priority;

  @HiveField(7)
  final int? reminderAt;

  Todo({
    this.id,
    required this.title,
    this.description,
    required this.isDone,
    required this.createdAt,
    required this.updatedAt,
    this.priority = 2,
    this.reminderAt,
  });

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    bool? isDone,
    int? createdAt,
    int? updatedAt,
    int? priority,
    int? reminderAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      priority: priority ?? this.priority,
      reminderAt: reminderAt ?? this.reminderAt,
    );
  }

  factory Todo.fromMap(Map<String, Object?> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      isDone: (map['is_done'] as int?) == 1,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
      priority: map['priority'] as int? ?? 2,
      reminderAt: map['reminder_at'] as int?,
    );
  }

  Map<String, Object?> toMap() => {
        "id": id,
        "title": title,
        "description": description,
        "is_done": isDone ? 1 : 0,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "priority": priority,
        "reminder_at": reminderAt,
      };
}