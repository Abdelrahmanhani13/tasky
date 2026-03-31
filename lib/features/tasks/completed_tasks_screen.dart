import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/features/tasks/task_list_view.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class CompletedTasksScreen extends StatelessWidget {
  const CompletedTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Selector: only rebuilds when completedTasks list changes
    final completed = context.select(
      (TaskProvider p) => p.completedTasks,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Completed Tasks')),
      body: Padding(
        padding: EdgeInsets.all(AppSizes.p16),
        child: TaskListView(tasks: completed),
      ),
    );
  }
}
