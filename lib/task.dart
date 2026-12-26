import 'dart:convert';

enum Priority { low, medium, high }

class Task {
  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.priority = Priority.medium,
    this.done = false,
  });
  final String id;
  final String title;
  final String notes;
  final Priority priority;
  final bool done;

  Task copyWith({
    String? title,
    String? notes,
    Priority? priority,
    bool? done,
  }) => Task(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    priority: priority ?? this.priority,
    done: done ?? this.done,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'priority': priority.name,
    'done': done,
  };
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    notes: json['notes'] as String? ?? '',
    done: json['done'] as bool? ?? false,
    priority: Priority.values.firstWhere(
      (p) => p.name == json['priority'],
      orElse: () => Priority.medium,
    ),
  );
}

String encodeTasks(List<Task> tasks) =>
    jsonEncode(tasks.map((t) => t.toJson()).toList());
List<Task> decodeTasks(String value) =>
    (jsonDecode(value) as List)
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
