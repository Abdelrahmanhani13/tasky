import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/features/tasks/task_list_view.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  List<TaskModel> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() async {
    final storedTasks = PrefsService().getString(StorageKey.tasks);

    if (storedTasks != null) {
      final decoded = jsonDecode(storedTasks) as List<dynamic>;

      final allTasks = decoded.map((e) => TaskModel.fromJson(e)).toList();

      setState(() {
        tasks = allTasks.where((task) => task.isDone == false).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('To Do Tasks')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TaskListView(
            tasks: tasks,
            reloadTasks: () {
              _loadTasks();
            },
          ),
        ),
      ),
    );
  }
}
