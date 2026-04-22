class TaskModel {
  final int id;
  final String taskName;
  final String taskDescription;
  final bool isHighPriority;
  bool isDone;

  TaskModel({
    required this.taskName,
    required this.taskDescription,
    required this.isHighPriority,
    this.isDone = false,
    required this.id,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      taskName: json['taskName'] ?? '',
      taskDescription: json['taskDescription'] ?? '',
      isHighPriority: (json['isHighPriority'] is int
              ? json['isHighPriority'] == 1
              : json['isHighPriority']) ??
          false,
      isDone: (json['isDone'] is int ? json['isDone'] == 1 : json['isDone']) ??
          false,
      id: json['id'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskName': taskName,
      'taskDescription': taskDescription,
      'isHighPriority': isHighPriority ? 1 : 0,
      'isDone': isDone ? 1 : 0,
    };
  }
}
