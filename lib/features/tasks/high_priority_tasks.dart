import 'package:flutter/material.dart';
import 'package:tasky/models/task_model.dart';

class HighPriorityTasks extends StatelessWidget {
  const HighPriorityTasks({super.key, required this.highPriorityTasks});

  final List<TaskModel> highPriorityTasks;

  @override
  Widget build(BuildContext context) {
    final lastFour = highPriorityTasks.length <= 4
        ? highPriorityTasks
        : highPriorityTasks.sublist(highPriorityTasks.length - 4);

    if (lastFour.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'No high priority tasks yet !',
          style: TextStyle(color: Color(0xff15B86C)),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xff282828),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'High Priority Tasks',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xff15B86C),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: lastFour.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = lastFour[index];

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.priority_high,
                      color: Color(0xff15B86C),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.taskName,
                        style: TextStyle(
                          color: Colors.white,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
