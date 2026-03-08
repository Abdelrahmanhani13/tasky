import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:tasky/core/constants/storage_key.dart';
import 'package:tasky/core/services/prefs_service.dart';
import 'package:tasky/core/widgets/custom_text_field.dart';
import 'package:tasky/models/task_model.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController taskNameController = TextEditingController();

  final TextEditingController taskDescriptionController =
      TextEditingController();

  final GlobalKey<FormState> _globalKey = GlobalKey();
  bool isHighPriority = false;

  // TODO: Dispose these Controllers
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New Task')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Form(
            key: _globalKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8),
                        CustomTextField(
                          controller: taskNameController,
                          hintText: 'Finish UI design for login screen',
                          textTitle: 'Task Name',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Sorry!,But this field can not be empty';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20),
                        CustomTextField(
                          controller: taskDescriptionController,
                          hintText:
                              'Finish onboarding UI and hand off to devs by Thursday.',
                          textTitle: 'Task Description',
                          maxLines: 6,
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'High Priority',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge!.copyWith(fontSize: 20),
                            ),

                            Switch(
                              activeTrackColor: Color(0xff15B86C),
                              value: isHighPriority,
                              onChanged: (value) {
                                setState(() {
                                  isHighPriority = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 89),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(100),
                    ),
                    backgroundColor: Color(0xff15B86C),
                    foregroundColor: Color(0xffFFFCFC),
                    fixedSize: Size(MediaQuery.sizeOf(context).width, 40),
                  ),
                  onPressed: () async {
                    if (_globalKey.currentState!.validate()) {
                      final taskJson = PrefsService().getString(
                        StorageKey.tasks,
                      );

                      List<Map<String, dynamic>> tasksList = [];

                      if (taskJson != null) {
                        tasksList = List<Map<String, dynamic>>.from(
                          jsonDecode(taskJson),
                        );
                      }
                      TaskModel model = TaskModel(
                        id: tasksList.length + 1,
                        taskName: taskNameController.text,
                        taskDescription: taskDescriptionController.text,
                        isHighPriority: isHighPriority,
                      );

                      tasksList.add(model.toMap());
                      print('tasks after added $tasksList');

                      final encodedList = jsonEncode(tasksList);
                      await PrefsService().setString(
                        StorageKey.tasks,
                        encodedList,
                      );
                      Navigator.pop(context);
                    }
                  },
                  label: Text('Add Task'),
                  icon: Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
