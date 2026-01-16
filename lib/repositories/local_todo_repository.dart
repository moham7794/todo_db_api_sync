import 'package:hive_flutter/hive_flutter.dart';
import 'package:todo_api/models/todo.dart';
import '../../helpera/constants.dart';
import 'todo_repository.dart';

class LocalTodoRepository implements TodoRepository {
  late Box<Todo> _todoBox;

  LocalTodoRepository() {
    _initBox();
  }

  void _initBox() async {
    if (!Hive.isBoxOpen(AppConstants.boxTodos)) {
      await Hive.openBox<Todo>(AppConstants.boxTodos);
    }
    _todoBox = Hive.box(AppConstants.boxTodos);
  }

  @override
  Future<List<Todo>> getAllTodos() async {
    return _todoBox.values.toList();
  }

  @override
  Future<Todo?> getTodoById(String id) async {
    return _todoBox.get(id);
  }

  @override
  Future<void> addTodo(Todo todo) async {
    final localTodo = todo.copyWith(isSynced: false);
    await _todoBox.put(localTodo.id, localTodo);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    await _todoBox.put(todo.id, todo);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _todoBox.delete(id);
  }

  @override
  Future<void> clearAll() async {
    await _todoBox.clear();
  }
  
  Future<void> updateTodoId(String oldId, Todo newTodo) async {
    await _todoBox.delete(oldId);
    await _todoBox.put(newTodo.id, newTodo);
  }
}