import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:tasky/features/add_task/add_task_screen.dart';
import 'package:tasky/features/tasks/high_priority_tasks.dart';
import 'package:tasky/features/tasks/task_list_view.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/providers/user_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddTaskScreen()),
            );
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
              // ── Greeting row ───────────────────────────────────────────
              Row(
                children: [
                  Selector<UserProvider, File?>(
                    selector: (BuildContext context, controller) =>
                        controller.profileImage,
                    builder: (BuildContext context, image, Widget? child) =>
                        CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          backgroundImage: image == null
                              ? const AssetImage('assets/images/Thumbnail.png')
                              : FileImage(image) as ImageProvider,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rebuilds only when userName changes
                        Selector<UserProvider, String>(
                          selector: (_, p) => p.userName,
                          builder: (_, name, _) => Text(
                            '$_greeting, ${name.isEmpty ? 'there' : name}',
                            style: Theme.of(context).textTheme.labelSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          'One task at a time. One step closer.',
                          style: Theme.of(context).textTheme.titleSmall,
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Header text (static) ───────────────────────────────────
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

              // ── Progress card – rebuilds only when progress data changes ─
              Selector<TaskProvider, (int, int, double, String)>(
                selector: (_, p) =>
                    (p.doneTasks, p.totalTasks, p.progress, p.progressPercent),
                builder: (context, data, _) {
                  final (done, total, prog, percent) = data;
                  return Padding(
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
                                Text(
                                  '$done Out of $total Done',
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
                                      value: prog,
                                      backgroundColor: const Color(0xff6D6D6D),
                                    ),
                                  ),
                                ),
                                Text(
                                  percent,
                                  style: Theme.of(context).textTheme.titleSmall!
                                      .copyWith(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),

              // ── High priority tasks – rebuilds only when HP list changes ─
              Selector<TaskProvider, List>(
                selector: (_, p) => p.highPriorityTasks,
                builder: (_, hpTasks, _) =>
                    HighPriorityTasks(highPriorityTasks: hpTasks.cast()),
              ),

              const SizedBox(height: 16),

              // ── "My tasks (n)" header ──────────────────────────────────
              Selector<TaskProvider, int>(
                selector: (_, p) => p.totalTasks,
                builder: (context, total, _) => Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 16),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      'My tasks${total > 0 ? ' ($total)' : ''}',
                      style: Theme.of(
                        context,
                      ).textTheme.displaySmall!.copyWith(fontSize: 20),
                    ),
                  ),
                ),
              ),

              // ── Full task list ─────────────────────────────────────────
              const Expanded(child: TaskListView()),
            ],
          ),
        ),
      ),
    );
  }
}
