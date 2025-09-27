import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';

class PrioritySelector extends StatelessWidget {
  final TaskPriority selectedPriority;
  final Function(TaskPriority) onPriorityChanged;

  const PrioritySelector({
    Key? key,
    required this.selectedPriority,
    required this.onPriorityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPriorityOption(
          priority: TaskPriority.low,
          icon: FontAwesomeIcons.arrowDown,
          label: 'منخفضة',
          color: Colors.green,
        ),
        const SizedBox(height: 8),
        _buildPriorityOption(
          priority: TaskPriority.medium,
          icon: FontAwesomeIcons.minus,
          label: 'متوسطة',
          color: Colors.orange,
        ),
        const SizedBox(height: 8),
        _buildPriorityOption(
          priority: TaskPriority.high,
          icon: FontAwesomeIcons.exclamation,
          label: 'عالية',
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildPriorityOption({
    required TaskPriority priority,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isSelected = selectedPriority == priority;

    return InkWell(
      onTap: () => onPriorityChanged(priority),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? color : Colors.grey.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isSelected ? color : Colors.grey.shade600,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                FontAwesomeIcons.check,
                color: color,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }
}

