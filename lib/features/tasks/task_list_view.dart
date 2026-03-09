import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/providers/task_provider.dart';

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
      padding: const EdgeInsets.only(bottom: 60),
      itemCount: taskList.length,
      itemBuilder: (context, index) {
        final task = taskList[index];

        return Dismissible(
          key: ValueKey(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            // context.read → no rebuild triggered
            context.read<TaskProvider>().deleteTask(task.id);
          },
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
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
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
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
                                      .copyWith(fontSize: 12)
                                  : Theme.of(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(fontSize: 12),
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
