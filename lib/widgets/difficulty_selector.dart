import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DifficultySelector extends StatelessWidget {
  final int selectedDifficulty;
  final Function(int) onDifficultyChanged;

  const DifficultySelector({
    Key? key,
    required this.selectedDifficulty,
    required this.onDifficultyChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildDifficultyOption(1, FontAwesomeIcons.arrowDown, 'سهل جداً', Colors.green),
        const SizedBox(height: 8),
        _buildDifficultyOption(2, FontAwesomeIcons.minus, 'سهل', Colors.lightGreen),
        const SizedBox(height: 8),
        _buildDifficultyOption(3, FontAwesomeIcons.equals, 'متوسط', Colors.orange),
        const SizedBox(height: 8),
        _buildDifficultyOption(4, FontAwesomeIcons.arrowUp, 'صعب', Colors.red),
        const SizedBox(height: 8),
        _buildDifficultyOption(5, FontAwesomeIcons.exclamation, 'صعب جداً', Colors.purple),
      ],
    );
  }

  Widget _buildDifficultyOption(int difficulty, IconData icon, String label, Color color) {
    final isSelected = selectedDifficulty == difficulty;

    return InkWell(
      onTap: () => onDifficultyChanged(difficulty),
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

