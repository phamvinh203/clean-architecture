import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resources/resources.dart';

import '../../app.dart';
import 'bloc/todo.dart';

@RoutePage()
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<StatefulWidget> createState() => _TodoPageState();
}

class _TodoPageState extends BasePageState<TodoPage, TodoBloc> {
  final _todos = <TodoState>[];

  @override
  Widget buildPage(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        return CommonScaffold(
          hideKeyboardWhenTouchOutside: true,
          appBar: CommonAppBar(
            leadingIcon: navigator.canPopSelfOrChildren
                ? LeadingIcon.close
                : LeadingIcon.none,
            titleType: AppBarTitle.text,
            centerTitle: true,
            text: 'Todo List',
            backgroundColor: AppColors.current.primaryColor,
            titleTextStyle: AppTextStyles.s14w400Primary(),
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(Dimens.d16.responsive()),
              child: Column(
                children: [
                  Expanded(
                    child: _todos.isEmpty
                        ? const Center(
                            child: Text('Không có công việc nào.'),
                          )
                        : ListView.separated(
                            itemCount: _todos.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final todo = _todos[index];

                              return ListTile(
                                leading: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      // 4 trạng thái
                                      TaskStatus nextStatus;
                                      switch (todo.status) {
                                        case TaskStatus.todo:
                                          nextStatus = TaskStatus.inProgress;
                                          break;
                                        case TaskStatus.inProgress:
                                          nextStatus = TaskStatus.done;
                                          break;
                                        case TaskStatus.done:
                                          nextStatus = TaskStatus.delayed;
                                          break;
                                        case TaskStatus.delayed:
                                          nextStatus = TaskStatus.todo;
                                          break;
                                      }

                                      _todos[index] = _todos[index]
                                          .copyWith(status: nextStatus);
                                    });
                                  },
                                  child: _buildStatusIcon(todo.status),
                                ),
                                title: Text(
                                  todo.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: todo.status == TaskStatus.done
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: _getStatusColor(todo.status),
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      todo.description.isEmpty
                                          ? 'No description'
                                          : todo.description,
                                      style: TextStyle(
                                        color: todo.status == TaskStatus.done
                                            ? Colors.grey
                                            : Colors.black87,
                                      ),
                                    ),
                                    if (todo.dueDate != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          'Due: ${todo.dueDate!.toLocal().toString().split(' ')[0]}',
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _todos.removeAt(index);
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                  ),

                  // Nút thêm Todo
                  Align(
                    alignment: Alignment.centerRight,
                    child: FloatingActionButton.extended(
                      onPressed: () => _showAddTodoDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Todo'),
                      backgroundColor: AppColors.current.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddTodoDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime? selectedDate;
    TaskStatus selectedStatus = TaskStatus.todo;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text('Add New Todo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due Date'),
                  subtitle: Text(
                    selectedDate != null
                        ? selectedDate!.toLocal().toString().split(' ')[0]
                        : 'Select a date',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      selectedDate = picked;
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TaskStatus>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: TaskStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.name),
                    );
                  }).toList(),
                  onChanged: (status) {
                    if (status != null) selectedStatus = status;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  setState(() {
                    _todos.add(
                      TodoState(
                        title: titleController.text,
                        description: descController.text,
                        dueDate: selectedDate,
                        status: selectedStatus,
                      ),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.current.primaryColor,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  /// Trả về icon phù hợp với từng trạng thái
  Widget _buildStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return const Icon(Icons.radio_button_unchecked, color: Colors.blue);
      case TaskStatus.inProgress:
        return const Icon(Icons.timelapse, color: Colors.orange);
      case TaskStatus.done:
        return const Icon(Icons.check_circle, color: Colors.green);
      case TaskStatus.delayed:
        return const Icon(Icons.error_outline, color: Colors.redAccent);
    }
  }

  /// Màu chữ cho title dựa theo trạng thái
  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Colors.black;
      case TaskStatus.inProgress:
        return Colors.orange;
      case TaskStatus.done:
        return Colors.green;
      case TaskStatus.delayed:
        return Colors.redAccent;
    }
  }
}
