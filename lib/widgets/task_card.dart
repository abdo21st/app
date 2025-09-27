import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TaskCard({
    Key? key,
    required this.task,
    this.onTap,
    this.onComplete,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 8),
              _buildContent(),
              const SizedBox(height: 12),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildPriorityIndicator(),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            task.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _buildStatusIndicator(),
      ],
    );
  }

  Widget _buildPriorityIndicator() {
    Color color;
    IconData icon;
    
    switch (task.priority) {
      case TaskPriority.high:
        color = Colors.red;
        icon = FontAwesomeIcons.exclamation;
        break;
      case TaskPriority.medium:
        color = Colors.orange;
        icon = FontAwesomeIcons.minus;
        break;
      case TaskPriority.low:
        color = Colors.green;
        icon = FontAwesomeIcons.arrowDown;
        break;
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildStatusIndicator() {
    Color color;
    IconData icon;
    
    switch (task.status) {
      case TaskStatus.completed:
        color = Colors.green;
        icon = FontAwesomeIcons.checkCircle;
        break;
      case TaskStatus.inProgress:
        color = Colors.blue;
        icon = FontAwesomeIcons.play;
        break;
      case TaskStatus.overdue:
        color = Colors.red;
        icon = FontAwesomeIcons.exclamationTriangle;
        break;
      case TaskStatus.cancelled:
        color = Colors.grey;
        icon = FontAwesomeIcons.times;
        break;
      default:
        color = Colors.orange;
        icon = FontAwesomeIcons.clock;
    }

    return Icon(
      icon,
      color: color,
      size: 16,
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (task.description.isNotEmpty) ...[
          Text(
            task.description,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
        ],
        _buildTimeInfo(),
        if (task.tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildTags(),
        ],
        if (task.location != null) ...[
          const SizedBox(height: 8),
          _buildLocation(),
        ],
      ],
    );
  }

  Widget _buildTimeInfo() {
    final startTime = _formatTime(task.startTime);
    final endTime = _formatTime(task.endTime);
    final duration = _formatDuration(task.durationInHours);

    return Row(
      children: [
        Icon(
          FontAwesomeIcons.clock,
          size: 14,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 4),
        Text(
          '$startTime - $endTime',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '($duration)',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: task.tags.take(3).map((tag) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.blue.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          tag,
          style: TextStyle(
            fontSize: 10,
            color: Colors.blue.shade700,
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        Icon(
          FontAwesomeIcons.locationDot,
          size: 12,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            task.location!,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        _buildCategoryChip(),
        const Spacer(),
        _buildActions(),
      ],
    );
  }

  Widget _buildCategoryChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getCategoryColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getCategoryName(),
        style: TextStyle(
          fontSize: 10,
          color: _getCategoryColor(),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (task.status != TaskStatus.completed) ...[
          IconButton(
            icon: const Icon(FontAwesomeIcons.check),
            onPressed: onComplete,
            iconSize: 16,
            color: Colors.green,
          ),
        ],
        IconButton(
          icon: const Icon(FontAwesomeIcons.edit),
          onPressed: onEdit,
          iconSize: 16,
          color: Colors.blue,
        ),
        IconButton(
          icon: const Icon(FontAwesomeIcons.trash),
          onPressed: onDelete,
          iconSize: 16,
          color: Colors.red,
        ),
      ],
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDuration(double hours) {
    if (hours < 1) {
      final minutes = (hours * 60).round();
      return '${minutes}د';
    } else if (hours < 24) {
      final wholeHours = hours.floor();
      final minutes = ((hours - wholeHours) * 60).round();
      if (minutes > 0) {
        return '${wholeHours}س ${minutes}د';
      } else {
        return '${wholeHours}س';
      }
    } else {
      final days = (hours / 24).floor();
      final remainingHours = (hours % 24).floor();
      if (remainingHours > 0) {
        return '${days}يوم ${remainingHours}س';
      } else {
        return '${days}يوم';
      }
    }
  }

  Color _getCategoryColor() {
    switch (task.category) {
      case TaskCategory.work:
        return Colors.blue;
      case TaskCategory.personal:
        return Colors.purple;
      case TaskCategory.health:
        return Colors.green;
      case TaskCategory.education:
        return Colors.orange;
      case TaskCategory.family:
        return Colors.pink;
      case TaskCategory.finance:
        return Colors.yellow.shade700;
      case TaskCategory.shopping:
        return Colors.teal;
      case TaskCategory.travel:
        return Colors.indigo;
      case TaskCategory.entertainment:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getCategoryName() {
    switch (task.category) {
      case TaskCategory.work:
        return 'عمل';
      case TaskCategory.personal:
        return 'شخصي';
      case TaskCategory.health:
        return 'صحة';
      case TaskCategory.education:
        return 'تعليم';
      case TaskCategory.family:
        return 'عائلة';
      case TaskCategory.finance:
        return 'مال';
      case TaskCategory.shopping:
        return 'تسوق';
      case TaskCategory.travel:
        return 'سفر';
      case TaskCategory.entertainment:
        return 'ترفيه';
      default:
        return 'عام';
    }
  }
}

