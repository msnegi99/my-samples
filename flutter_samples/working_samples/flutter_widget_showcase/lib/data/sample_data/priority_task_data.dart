import 'package:flutter_widget_showcase/widgets/dashboard/priority_task_card.dart';

List<TaskItem> getPriorityTaskCardList() {
  final List<TaskItem> priorityTaskCardList = [
    TaskItem(title: 'Finish the report', isCompleted: false),
    TaskItem(title: 'Email the client', isCompleted: true),
    TaskItem(title: 'Prepare for the meeting', isCompleted: false),
    TaskItem(title: 'Update project plan', isCompleted: false),
  ];

  return priorityTaskCardList;
}
