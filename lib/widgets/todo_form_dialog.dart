import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo_api/models/todo.dart';
import '../controllers/todo_controller.dart';

class TodoFormDialog extends StatefulWidget {
  final Todo? todo;

  const TodoFormDialog({super.key, this.todo});

  @override
  State<TodoFormDialog> createState() => _TodoFormDialogState();
}

class _TodoFormDialogState extends State<TodoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todoController = Get.find<TodoController>();
    final isEditMode = widget.todo != null;

    return AlertDialog(
      title: Text(isEditMode ? 'dlgEditTitle'.tr : 'dlgAddTitle'.tr),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: isEditMode ? 'hintEdit'.tr : 'hintTitle'.tr,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'valTitleRequired'.tr
                  : null,
            ),
            if (!isEditMode) ...[
              const SizedBox(height: 8),
              Text(
                'txtLocalSave'.tr,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('btnCancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              if (isEditMode) {
                todoController.updateTodoTitle(
                    widget.todo!.id, _titleController.text.trim());
              } else {
                todoController.addTodo(_titleController.text.trim());
              }
              Get.back();
            }
          },
          child: Text('btnSave'.tr),
        ),
      ],
    );
  }
}
