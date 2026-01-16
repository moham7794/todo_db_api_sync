import 'package:todo_api/models/todo.dart';
import 'todo_repository.dart';
import 'local_todo_repository.dart';
import 'api_todo_repository.dart';

class TodoSyncRepository implements TodoRepository {
  final LocalTodoRepository _localRepo = LocalTodoRepository();
  final ApiTodoRepository _apiRepo = ApiTodoRepository();

  @override
  Future<List<Todo>> getAllTodos() async {
    return await _localRepo.getAllTodos();
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    return await _localRepo.getTodoById(id);
  }

  @override
  Future<void> addTodo(Todo todo) async {
    await _localRepo.addTodo(todo);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await _localRepo.updateTodo(todo);

    if (todo.isSynced) {
      try {
        await _apiRepo.updateTodo(todo);
      } catch (e) {
        print("Error updating API: $e");
      }
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _localRepo.deleteTodo(id);

    int? realId = int.tryParse(id);
    if (realId != null && realId < 1000000) {
      try {
        await _apiRepo.deleteTodo(id);
      } catch (e) {
        print("Error deleting from API: $e");
      }
    }
  }

  @override
  Future<void> clearAll() async {}

  Future<void> syncPendingTodos() async {
    final localTodos = await _localRepo.getAllTodos();
    final pendingTodos = localTodos.where((t) => !t.isSynced).toList();

    for (var todo in pendingTodos) {
      try {
        await _apiRepo.addTodo(todo);
        final syncedTodo = todo.copyWith(isSynced: true);
        await _localRepo.updateTodo(syncedTodo);
      } catch (e) {
        print("Sync failed for todo: $e");
      }
    }
  }

  Future<void> syncSingleTodo(Todo todo) async {
    if (todo.isSynced) return;

    try {
      await _apiRepo.addTodo(todo);
      final syncedTodo = todo.copyWith(isSynced: true);
      await _localRepo.updateTodo(syncedTodo);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> refreshFromServer() async {
    final localTodos = await _localRepo.getAllTodos();
    final unsyncedTodos = localTodos.where((t) => !t.isSynced).toList();

    try {
      final remoteTodos = await _apiRepo.getAllTodos();
      await _localRepo.clearAll();
      for (var todo in unsyncedTodos) {
        await _localRepo.addTodo(todo);
      }
      for (var todo in remoteTodos) {
        await _localRepo.addTodo(todo.copyWith(isSynced: true));
      }
    } catch (e) {
      print("Refresh failed (No Internet): $e");
    }
  }
}
