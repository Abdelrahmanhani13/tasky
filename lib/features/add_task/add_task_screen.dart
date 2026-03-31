import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/widgets/custom_text_field.dart';
import 'package:tasky/models/task_model.dart';
import 'package:tasky/providers/task_provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _taskNameController = TextEditingController();
  final TextEditingController _taskDescriptionController =
      TextEditingController();
  final GlobalKey<FormState> _globalKey = GlobalKey();
  bool _isHighPriority = false;

  @override
  void dispose() {
    _taskNameController.dispose();
    _taskDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Task')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.w16, vertical: AppSizes.h8),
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
                        SizedBox(height: AppSizes.h8),
                        CustomTextField(
                          controller: _taskNameController,
                          hintText: 'Finish UI design for login screen',
                          textTitle: 'Task Name',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Sorry!, But this field can not be empty';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: AppSizes.h20),
                        CustomTextField(
                          controller: _taskDescriptionController,
                          hintText:
                              'Finish onboarding UI and hand off to devs by Thursday.',
                          textTitle: 'Task Description',
                          maxLines: 6,
                        ),
                        SizedBox(height: AppSizes.h20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'High Priority',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: AppSizes.fs20),
                            ),
                            Switch(
                              activeTrackColor: const Color(0xff15B86C),
                              value: _isHighPriority,
                              onChanged: (value) {
                                setState(() => _isHighPriority = value);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppSizes.h16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(AppSizes.r100),
                    ),
                    backgroundColor: const Color(0xff15B86C),
                    foregroundColor: const Color(0xffFFFCFC),
                    fixedSize: Size(MediaQuery.sizeOf(context).width, AppSizes.h40),
                  ),
                  onPressed: () async {
                    if (_globalKey.currentState!.validate()) {
                      final provider = context.read<TaskProvider>();
                      final newId = provider.tasks.isEmpty
                          ? 1
                          : provider.tasks
                                  .map((t) => t.id)
                                  .reduce((a, b) => a > b ? a : b) +
                              1;

                      final model = TaskModel(
                        id: newId,
                        taskName: _taskNameController.text.trim(),
                        taskDescription:
                            _taskDescriptionController.text.trim(),
                        isHighPriority: _isHighPriority,
                      );

                      // Capture navigator before async gap
                      final nav = Navigator.of(context);
                      await provider.addTask(model);
                      nav.pop();
                    }
                  },
                  label: const Text('Add Task'),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
