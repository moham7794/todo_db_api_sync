import 'package:dio/dio.dart';
import 'package:todo_api/models/todo.dart';
import 'dio_client.dart';

class TodoService {
  final DioClient _dioClient = DioClient();

  Future<TodoListResponse> getAllTodos({int limit = 30, int skip = 0}) async {
    try {
      final response = await _dioClient.get(
        '/todos',
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return TodoListResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to load todos: ${e.message}');
    }
  }

  Future<Todo> getTodoById(int id) async {
    try {
      final response = await _dioClient.get('/todos/$id');
      return Todo.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to load todo: ${e.message}');
    }
  }

  Future<Todo> getRandomTodo() async {
    try {
      final response = await _dioClient.get('/todos/random');
      return Todo.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to load random todo: ${e.message}');
    }
  }

  Future<TodoListResponse> getTodosByUser(int userId) async {
    try {
      final response = await _dioClient.get('/todos/user/$userId');
      return TodoListResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to load user todos: ${e.message}');
    }
  }

  Future<Todo> addTodo(String todoTask, int userId) async {
    try {
      final response = await _dioClient.post(
        '/todos/add',
        data: {
          'todo': todoTask,
          'completed': false,
          'userId': userId,
        },
      );
      return Todo.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to add todo: ${e.message}');
    }
  }

  Future<Todo> updateTodo(int id, String todo, bool completed) async {
    try {
      final response = await _dioClient.put(
        '/todos/$id',
        data: {
          'todo': todo,
          'completed': completed,
        },
      );
      return Todo.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Failed to update todo: ${e.message}');
    }
  }

  Future<void> deleteTodo(int id) async {
    try {
      await _dioClient.delete('/todos/$id');
    } on DioException catch (e) {
      throw Exception('Failed to delete todo: ${e.message}');
    }
  }
}
