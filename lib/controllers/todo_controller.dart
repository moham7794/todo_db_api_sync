import 'package:get/get.dart';
import 'package:todo_api/models/todo.dart';
import 'package:todo_api/repositories/todo_sync_repository.dart';

class TodoController extends GetxController {
  final TodoSyncRepository _repository = TodoSyncRepository();
  final RxList<Todo> todos = <Todo>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTodos();
  }

  Future<void> loadTodos() async {
    try {
      isLoading(true);
      todos.value = await _repository.getAllTodos();
    } catch (e) {
      print("Error loading todos: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> addTodo(String title) async {
    String tempId = DateTime.now().millisecondsSinceEpoch.toString();
    Todo newTodo = Todo(
      id: tempId,
      title: title,
      isCompleted: false,
      userId: 5,
      isSynced: false,
    );

    await _repository.addTodo(newTodo);
    loadTodos();
    Get.snackbar('snackSaved'.tr, 'snackSavedMsg'.tr);
  }

  Future<void> updateTodoTitle(String id, String newTitle) async {
    final todo = todos.firstWhereOrNull((t) => t.id == id);
    if (todo != null) {
      final updatedTodo = todo.copyWith(title: newTitle);
      await _repository.updateTodo(updatedTodo);
      loadTodos();
      Get.snackbar('snackUpdated'.tr, 'snackUpdatedMsg'.tr);
    }
  }

  Future<void> deleteTodo(String id) async {
    await _repository.deleteTodo(id);
    loadTodos();
    Get.snackbar('snackDeleted'.tr, 'snackDeletedMsg'.tr);
  }

  Future<void> toggleTodoStatus(Todo todo) async {
    Todo updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);

    await _repository.updateTodo(updatedTodo);
    loadTodos();
  }

  Future<void> syncOneTodo(Todo todo) async {
    try {
      isSyncing(true);
      await _repository.syncSingleTodo(todo);
      Get.snackbar('snackSyncSuccess'.tr, 'snackSyncSuccessMsg'.tr);
      loadTodos();
    } catch (e) {
      Get.snackbar('snackSyncError'.tr, 'snackSyncErrorMsg'.tr);
    } finally {
      isSyncing(false);
    }
  }

  Future<void> syncToServer() async {
    try {
      isSyncing(true);

      await _repository.syncPendingTodos();
      Get.snackbar('snackSyncSuccess'.tr, 'snackSyncSuccessMsg'.tr);

      loadTodos();
    } catch (e) {
      Get.snackbar('snackSyncError'.tr, 'snackSyncErrorMsg'.tr);
    } finally {
      isSyncing(false);
    }
  }

  Future<void> refreshTodos() async {
    try {
      isLoading(true);
      await _repository.refreshFromServer();
      loadTodos();
    } catch (e) {
      print("Error refreshing: $e");
    } finally {
      isLoading(false);
    }
  }
}
