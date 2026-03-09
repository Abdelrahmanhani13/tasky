import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];

  // ── Public read-only access ──────────────────────────────────────────────
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  List<TaskModel> get todoTasks =>
      _tasks.where((t) => !t.isDone).toList(growable: false);

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.isDone).toList(growable: false);

  List<TaskModel> get highPriorityTasks =>
      _tasks.where((t) => t.isHighPriority && !t.isDone).toList(growable: false);

  int get totalTasks => _tasks.length;

  int get doneTasks => _tasks.where((t) => t.isDone).length;

  double get progress => totalTasks == 0 ? 0 : doneTasks / totalTasks;

  String get progressPercent => '${(progress * 100).toStringAsFixed(0)}%';

  // ── Load ─────────────────────────────────────────────────────────────────
  Future<void> loadTasks() async {
    final json = PrefsService().getString(StorageKey.tasks);
    if (json != null) {
      final decoded = jsonDecode(json) as List<dynamic>;
      _tasks = decoded.map((e) => TaskModel.fromJson(e)).toList();
    } else {
      _tasks = [];
    }
    notifyListeners();
  }

  // ── Add ──────────────────────────────────────────────────────────────────
  Future<void> addTask(TaskModel task) async {
    _tasks.add(task);
    await _persist();
    notifyListeners();
  }

  // ── Toggle isDone ─────────────────────────────────────────────────────────
  Future<void> toggleTaskDone(int id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tasks[index].isDone = !_tasks[index].isDone;
    await _persist();
    notifyListeners();
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _persist();
    notifyListeners();
  }

  // ── Persist helpers ───────────────────────────────────────────────────────
  Future<void> _persist() async {
    final encoded = jsonEncode(_tasks.map((t) => t.toMap()).toList());
    await PrefsService().setString(StorageKey.tasks, encoded);
  }
}
