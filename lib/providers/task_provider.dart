import 'package:flutter/foundation.dart';
import 'package:tasky/core/services/sqflite_service.dart';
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
    try {
      _tasks = await SqfliteService().getTasks();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
      _tasks = [];
    }
    notifyListeners();
  }

  // ── Add ──────────────────────────────────────────────────────────────────
  Future<void> addTask(TaskModel task) async {
    _tasks.add(task);
    await SqfliteService().insertTask(task);
    notifyListeners();
  }

  // ── Toggle isDone ─────────────────────────────────────────────────────────
  Future<void> toggleTaskDone(int id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tasks[index].isDone = !_tasks[index].isDone;
    await SqfliteService().updateTask(_tasks[index]);
    notifyListeners();
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((t) => t.id == id);
    await SqfliteService().deleteTask(id);
    notifyListeners();
  }

  // ── Clear ─────────────────────────────────────────────────────────────────
  void clearTasks() {
    _tasks = [];
    notifyListeners();
  }
}
