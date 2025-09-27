import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';

class CalendarEventMarker extends StatelessWidget {
  final List<Task> events;
  final DateTime day;

  const CalendarEventMarker({
    Key? key,
    required this.events,
    required this.day,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();

    return Positioned(
      bottom: 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: events.take(3).map((event) {
          return Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: _getEventColor(event),
              shape: BoxShape.circle,
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getEventColor(Task task) {
    switch (task.status) {
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.overdue:
        return Colors.red;
      case TaskStatus.cancelled:
        return Colors.grey;
      default:
        switch (task.priority) {
          case TaskPriority.high:
            return Colors.red;
          case TaskPriority.medium:
            return Colors.orange;
          case TaskPriority.low:
            return Colors.green;
        }
    }
  }
}

