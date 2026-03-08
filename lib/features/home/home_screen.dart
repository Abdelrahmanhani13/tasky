import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/features/add_task/add_task_screen.dart';
import 'package:tasky/features/tasks/high_priority_tasks.dart';
import 'package:tasky/features/tasks/task_list_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? userName;
  List<TaskModel> task = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadListData();
  }

  void _loadUserData() async {
    setState(() {
      userName = PrefsService().getString(StorageKey.userName);
    });
  }

  void _loadListData() async {
    final finalTask = PrefsService().getString(StorageKey.tasks);
    if (finalTask != null) {
      final taskAfterDecode = jsonDecode(finalTask) as List<dynamic>;
      setState(() {
        task = taskAfterDecode.map((element) {
          return TaskModel.fromJson(element);
        }).toList();
      });
    }
  }

  int get _totalTasks => task.length;

  int get _doneTasks => task.where((t) => t.isDone).length;

  double get _progress => _totalTasks == 0 ? 0 : _doneTasks / _totalTasks;

  String get _progressPercent => '${(_progress * 100).toStringAsFixed(0)}%';

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: SizedBox(
        height: 40,
        child: FloatingActionButton.extended(
          backgroundColor: const Color(0xff15B86C),
          foregroundColor: const Color(0xffFFFCFC),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddTaskScreen()),
            );
            _loadListData();
          },
          icon: const Icon(Icons.add),
          label: const Text('Add New Task'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: SvgPicture.asset('assets/images/Thumbnail.svg'),
                  ),
                  const SizedBox(width: 8),
                  // ── FIX: wrap in Expanded to prevent horizontal overflow ──
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // ── LOGIC: dynamic greeting + username ──
                          '$_greeting, ${userName ?? 'there'}',
                          style: Theme.of(context).textTheme.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'One task at a time. One step closer.',
                          style: Theme.of(context).textTheme.titleSmall,
                          // ── FIX: allow text to wrap instead of overflow ──
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yuhuu ,Your work Is ',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  Row(
                    children: [
                      Text(
                        'almost done ! ',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      SvgPicture.asset('assets/images/wave_hand.svg'),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Achieved Tasks',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 4),
                            // ── LOGIC: dynamic done / total count ──
                            Text(
                              '$_doneTasks Out of $_totalTasks Done',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.rotate(
                              angle: -pi / 2,
                              child: SizedBox(
                                height: 48,
                                width: 48,
                                child: CircularProgressIndicator(
                                  valueColor: const AlwaysStoppedAnimation(
                                    Color(0xff15B86C),
                                  ),
                                  // ── LOGIC: dynamic progress value ──
                                  value: _progress,
                                  backgroundColor: const Color(0xff6D6D6D),
                                ),
                              ),
                            ),
                            // ── LOGIC: dynamic percentage text ──
                            Text(
                              _progressPercent,
                              style: Theme.of(context).textTheme.titleSmall!
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8),
              HighPriorityTasks(
                highPriorityTasks: task
                    .where((e) => e.isHighPriority && !e.isDone)
                    .toList(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 16),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    // ── LOGIC: show task count in section title ──
                    'My tasks${_totalTasks > 0 ? ' ($_totalTasks)' : ''}',
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall!.copyWith(fontSize: 20),
                  ),
                ),
              ),
              Expanded(
                child: TaskListView(tasks: task, reloadTasks: _loadListData),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
