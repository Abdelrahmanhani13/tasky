import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/features/tasks/task_list_view.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Selector: only rebuilds when todoTasks list itself changes
    final todoTasks = context.select(
      (TaskProvider p) => p.todoTasks,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('To Do Tasks')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.p16),
          child: TaskListView(tasks: todoTasks),
        ),
      ),
    );
  }
}
