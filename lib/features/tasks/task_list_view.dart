import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/models/task_model.dart';

class TaskListView extends StatefulWidget {
  final List<TaskModel> tasks;
  final VoidCallback reloadTasks;

  const TaskListView({
    super.key,
    required this.tasks,
    required this.reloadTasks,
  });

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  Future<void> deleteTask(int index) async {
    final allData = PrefsService().getString(StorageKey.tasks);

    if (allData != null) {
      List<TaskModel> allDataList = (jsonDecode(allData) as List)
          .map((e) => TaskModel.fromJson(e))
          .toList();

      allDataList.removeWhere((task) => task.id == widget.tasks[index].id);

      await PrefsService().setString(
        StorageKey.tasks,
        jsonEncode(allDataList.map((e) => e.toMap()).toList()),
      );

      widget.reloadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 60),
      itemCount: widget.tasks.length,
      itemBuilder: (context, index) {
        return Dismissible(
          key: ValueKey(widget.tasks[index].id),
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

          onDismissed: (direction) async {
            await deleteTask(index);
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
                  Checkbox(
                    value: widget.tasks[index].isDone,
                    onChanged: (value) async {
                      setState(() {
                        widget.tasks[index].isDone = value ?? false;
                      });

                      final allData = PrefsService().getString(
                        StorageKey.tasks,
                      );

                      if (allData != null) {
                        List<TaskModel> allDataList =
                            (jsonDecode(allData) as List)
                                .map((e) => TaskModel.fromJson(e))
                                .toList();

                        final newIndex = allDataList.indexWhere(
                          (e) => e.id == widget.tasks[index].id,
                        );

                        allDataList[newIndex] = widget.tasks[index];

                        await PrefsService().setString(
                          StorageKey.tasks,
                          jsonEncode(
                            allDataList.map((e) => e.toMap()).toList(),
                          ),
                        );

                        widget.reloadTasks();
                      }
                    },
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.tasks[index].taskName,
                            style: widget.tasks[index].isDone
                                ? Theme.of(context).textTheme.titleMedium
                                : Theme.of(context).textTheme.labelSmall,
                          ),

                          Text(
                            widget.tasks[index].taskDescription,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: widget.tasks[index].isDone
                                ? Theme.of(context).textTheme.titleMedium!
                                      .copyWith(fontSize: 12)
                                : Theme.of(context).textTheme.labelSmall!
                                      .copyWith(fontSize: 12),
                          ),
                        ],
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
