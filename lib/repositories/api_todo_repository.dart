import 'package:todo_api/models/todo.dart';
import 'package:todo_api/services/api/todo_api_service.dart';
import 'todo_repository.dart';

class ApiTodoRepository implements TodoRepository {
  final TodoService _service = TodoService();

  @override
  Future<List<Todo>> getAllTodos() async {
    final response = await _service.getAllTodos();
    return response.todos
        .map((t) => Todo(
              id: t.id.toString(),
              title: t.title,
              isCompleted: t.isCompleted,
              userId: t.userId,
              isSynced: true,
            ))
        .toList();
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    try {
      final remoteTodo = await _service.getTodoById(int.parse(id));
      return Todo(
        id: remoteTodo.id.toString(),
        title: remoteTodo.title,
        isCompleted: remoteTodo.isCompleted,
        userId: remoteTodo.userId,
        isSynced: true,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addTodo(Todo todo) async {
    await _service.addTodo(todo.title, todo.userId);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await _service.updateTodo(int.parse(todo.id), todo.title, todo.isCompleted);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _service.deleteTodo(int.parse(id));
  }

  @override
  Future<void> clearAll() {
    return Future.value();
  }
}
