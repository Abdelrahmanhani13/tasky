import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/features/tasks/task_list_view.dart';

class CompletedTasksScreen extends StatefulWidget {
  const CompletedTasksScreen({super.key});

  @override
  State<CompletedTasksScreen> createState() => _CompletedTasksScreenState();
}

class _CompletedTasksScreenState extends State<CompletedTasksScreen> {
  List<TaskModel> completedTasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final data = PrefsService().getString(StorageKey.tasks);

    if (data != null) {
      List decoded = jsonDecode(data);

      List<TaskModel> allTasks = decoded
          .map((e) => TaskModel.fromJson(e))
          .toList();

      setState(() {
        completedTasks = allTasks.where((task) => task.isDone == true).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Completed Tasks")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: TaskListView(tasks: completedTasks, reloadTasks: _loadTasks),
      ),
    );
  }
}
