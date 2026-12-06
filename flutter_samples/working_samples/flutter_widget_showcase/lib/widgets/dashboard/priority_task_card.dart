import 'package:flutter/material.dart';

class TaskItem {
  final String title;
  bool isCompleted;

  TaskItem({required this.title, this.isCompleted = false});
}

class PriorityTaskCard extends StatefulWidget {
  final List<TaskItem> tasks;
  final Color cardColor;
  final Color primaryTextColor;
  final Color accentColor;
  final ValueChanged<int>? onTaskToggle;

  const PriorityTaskCard({
    super.key,
    required this.tasks,
    this.cardColor = const Color(0xFFC7E66B),
    this.primaryTextColor = Colors.black,
    this.accentColor = Colors.black,
    this.onTaskToggle,
  });

  @override
  State<PriorityTaskCard> createState() => _PriorityTaskCardState();
}

class _PriorityTaskCardState extends State<PriorityTaskCard> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double padding = constraints.maxWidth * 0.06;
        final double baseFontSize = constraints.maxWidth * 0.05;

        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: widget.cardColor,
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Priority Task',
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: baseFontSize * 0.9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: padding),

              ...widget.tasks.asMap().entries.map((entry) {
                final index = entry.key;
                final task = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () {
                      widget.onTaskToggle?.call(index);
                      setState(() {
                        task.isCompleted = !task.isCompleted;
                      });
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          task.isCompleted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: task.isCompleted
                              ? widget.accentColor
                              : widget.accentColor.withValues(alpha: 0.5),
                          size: baseFontSize,
                        ),
                        SizedBox(width: constraints.maxWidth * 0.03),
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              color: widget.primaryTextColor,
                              fontSize: baseFontSize * 0.8,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
