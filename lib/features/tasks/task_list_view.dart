import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class TaskListView extends StatelessWidget {
  const TaskListView({super.key, this.tasks});

  /// If [tasks] is provided, this specific list is rendered.
  /// Otherwise, the full task list from [TaskProvider] is used.
  final List<TaskModel>? tasks;

  @override
  Widget build(BuildContext context) {
    // Use provided list or fall back to the full provider list
    final taskList =
        tasks ?? context.watch<TaskProvider>().tasks;

    if (taskList.isEmpty) {
      return const Center(
        child: Text('No tasks yet!'),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(bottom: AppSizes.h64),
      itemCount: taskList.length,
      itemBuilder: (context, index) {
        final task = taskList[index];

        return Dismissible(
          key: ValueKey(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.symmetric(horizontal: AppSizes.p20),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(AppSizes.r20),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            // context.read → no rebuild triggered
            context.read<TaskProvider>().deleteTask(task.id);
          },
          child: Padding(
            padding: EdgeInsets.only(top: AppSizes.h8),
            child: Container(
              constraints: BoxConstraints(minHeight: AppSizes.h48),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSizes.r20),
              ),
              child: Row(
                children: [
                  // ── Checkbox: Selector rebuilds ONLY this task item ──────
                  Selector<TaskProvider, bool>(
                    selector: (_, p) =>
                        p.tasks.firstWhere(
                          (t) => t.id == task.id,
                          orElse: () => task,
                        ).isDone,
                    builder: (context, isDone, _) => Checkbox(
                      value: isDone,
                      onChanged: (_) {
                        context.read<TaskProvider>().toggleTaskDone(task.id);
                      },
                    ),
                  ),
                  SizedBox(width: AppSizes.w8),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.p12),
                      child: Selector<TaskProvider, bool>(
                        selector: (_, p) =>
                            p.tasks.firstWhere(
                              (t) => t.id == task.id,
                              orElse: () => task,
                            ).isDone,
                        builder: (context, isDone, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              task.taskName,
                              style: isDone
                                  ? Theme.of(context).textTheme.titleMedium
                                  : Theme.of(context).textTheme.labelSmall,
                            ),
                            Text(
                              task.taskDescription,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: isDone
                                  ? Theme.of(context)
                                      .textTheme
                                      .titleMedium!
                                      .copyWith(fontSize: AppSizes.fs12)
                                  : Theme.of(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(fontSize: AppSizes.fs12),
                            ),
                          ],
                        ),
                      ),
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
}
