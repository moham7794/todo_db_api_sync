import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo_api/models/todo.dart';
import 'package:todo_api/widgets/todo_form_dialog.dart'; 
import '../controllers/todo_controller.dart';
import '../helpera/themes.dart'; 

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final todoController = Get.find<TodoController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('appTitle'.tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => todoController.refreshTodos(),
            tooltip: 'refresh'.tr,
          ),
          Obx(() => IconButton(
            icon: todoController.isSyncing.value 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.cloud_upload),
            onPressed: todoController.isSyncing.value ? null : () => todoController.syncToServer(),
            tooltip: 'syncPending'.tr,
          )),
        ],
      ),
      body: Column(
        children: [
          Obx(() => Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat('statsAll'.tr, todoController.todos.length, AppColors.info),
                _buildStat('statsDone'.tr, todoController.todos.where((t) => t.isCompleted).length, AppColors.success),
                _buildStat('statsTodo'.tr, todoController.todos.where((t) => !t.isCompleted).length, AppColors.warning),
              ],
            ),
          )),
          
          const Divider(height: 1),

          Expanded(
            child: Obx(() {
              if (todoController.isLoading.value && todoController.todos.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final todos = todoController.todos;

              if (todos.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.task_alt, size: 64, color: AppColors.iconSubtle),
                      const SizedBox(height: 16),
                      Text('noTasks'.tr, style: TextStyle(color: AppColors.textSubtleDark)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: todos.length,
                itemBuilder: (context, index) {
                  final todo = todos[index];
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.isCompleted,
                        onChanged: (_) => todoController.toggleTodoStatus(todo),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                          fontWeight: FontWeight.w600,
                          color: !todo.isSynced ? Colors.deepOrange : null, 
                        ),
                      ),
                      subtitle: !todo.isSynced 
                          ? Text('pendingSync'.tr, style: const TextStyle(fontSize: 10, color: Colors.orange))
                          : const SizedBox.shrink(),
                          
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                           PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(Icons.edit, size: 18),
                                const SizedBox(width: 8),
                                Text('menuEdit'.tr),
                              ],
                            ),
                            onTap: () => _openDialog(todo: todo),
                          ),
                          if (!todo.isSynced)
                             PopupMenuItem(
                            value: 'sync',
                            child: Row(
                              children: [
                                const Icon(Icons.sync, size: 18),
                                const SizedBox(width: 8),
                                Text('menuSync'.tr),
                              ],
                            ),
                            onTap: () => _syncOne(todo),
                          ),
                           PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete, size: 18),
                                const SizedBox(width: 8),
                                Text('menuDelete'.tr),
                              ],
                            ),
                            onTap: () => _deleteTodo(todo.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStat(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(),
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _deleteTodo(String id) {
    Future.delayed(const Duration(milliseconds: 100), () {
      Get.dialog(
        AlertDialog(
          title: Text('dlgDeleteTitle'.tr),
          content: Text('dlgDeleteContent'.tr),
          actions: [
            TextButton(onPressed: () => Get.back(), child: Text('btnCancel'.tr)),
            TextButton(
              onPressed: () {
                Get.find<TodoController>().deleteTodo(id);
                Get.back();
              },
              child: Text('btnDelete'.tr, style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      );
    });
  }

  void _openDialog({Todo? todo}) {
    Get.dialog(TodoFormDialog(todo: todo));
  }

  void _syncOne(Todo todo) {
    Future.delayed(const Duration(milliseconds: 100), () {
       Get.find<TodoController>().syncOneTodo(todo);
    });
  }
}