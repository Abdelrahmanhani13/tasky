import 'package:flutter/material.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/core/constants/app_sizes.dart';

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
        padding: EdgeInsets.all(AppSizes.p16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppSizes.r20),
        ),
        child: const Text(
          'No high priority tasks yet !',
          style: TextStyle(color: Color(0xff15B86C)),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: const Color(0xff282828),
        borderRadius: BorderRadius.circular(AppSizes.r20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'High Priority Tasks',
            style: TextStyle(
              fontSize: AppSizes.fs14,
              color: const Color(0xff15B86C),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: AppSizes.h12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: lastFour.length,
            separatorBuilder: (_, _) => SizedBox(height: AppSizes.h8),
            itemBuilder: (context, index) {
              final task = lastFour[index];

              return Container(
                padding: EdgeInsets.all(AppSizes.p12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.priority_high,
                      color: const Color(0xff15B86C),
                      size: AppSizes.r20,
                    ),
                    SizedBox(width: AppSizes.w8),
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
