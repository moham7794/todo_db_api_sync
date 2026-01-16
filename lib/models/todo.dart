import 'package:hive/hive.dart';

part 'todo.g.dart';

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  int userId;

  @HiveField(4)
  bool isSynced;

  Todo({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.userId,
    this.isSynced = true,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'].toString(),
      title: json['todo'],
      isCompleted: json['completed'],
      userId: json['userId'],
      isSynced: json['isSynced'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'todo': title,
      'completed': isCompleted,
      'userId': userId,
      'isSynced': isSynced,
    };
  }

  Todo copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    int? userId,
    bool? isSynced,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      userId: userId ?? this.userId,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

class TodoListResponse {
  final List<Todo> todos;
  final int total;
  final int skip;
  final int limit;

  TodoListResponse({
    required this.todos,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory TodoListResponse.fromJson(Map<String, dynamic> json) {
    var todosList = json['todos'] as List;
    List<Todo> todosData = todosList.map((e) => Todo.fromJson(e)).toList();

    return TodoListResponse(
      todos: todosData,
      total: json['total'],
      skip: json['skip'],
      limit: json['limit'],
    );
  }
}
