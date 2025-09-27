import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';

class CategorySelector extends StatelessWidget {
  final TaskCategory selectedCategory;
  final Function(TaskCategory) onCategoryChanged;

  const CategorySelector({
    Key? key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TaskCategory.values.map((category) {
        return _buildCategoryChip(category);
      }).toList(),
    );
  }

  Widget _buildCategoryChip(TaskCategory category) {
    final isSelected = selectedCategory == category;
    final categoryInfo = _getCategoryInfo(category);

    return InkWell(
      onTap: () => onCategoryChanged(category),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? categoryInfo.color.withOpacity(0.2) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? categoryInfo.color : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              categoryInfo.icon,
              color: isSelected ? categoryInfo.color : Colors.grey.shade600,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              categoryInfo.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? categoryInfo.color : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  CategoryInfo _getCategoryInfo(TaskCategory category) {
    switch (category) {
      case TaskCategory.work:
        return CategoryInfo(
          label: 'عمل',
          icon: FontAwesomeIcons.briefcase,
          color: Colors.blue,
        );
      case TaskCategory.personal:
        return CategoryInfo(
          label: 'شخصي',
          icon: FontAwesomeIcons.user,
          color: Colors.purple,
        );
      case TaskCategory.health:
        return CategoryInfo(
          label: 'صحة',
          icon: FontAwesomeIcons.heart,
          color: Colors.green,
        );
      case TaskCategory.education:
        return CategoryInfo(
          label: 'تعليم',
          icon: FontAwesomeIcons.graduationCap,
          color: Colors.orange,
        );
      case TaskCategory.family:
        return CategoryInfo(
          label: 'عائلة',
          icon: FontAwesomeIcons.users,
          color: Colors.pink,
        );
      case TaskCategory.finance:
        return CategoryInfo(
          label: 'مال',
          icon: FontAwesomeIcons.dollarSign,
          color: Colors.yellow.shade700,
        );
      case TaskCategory.shopping:
        return CategoryInfo(
          label: 'تسوق',
          icon: FontAwesomeIcons.shoppingCart,
          color: Colors.teal,
        );
      case TaskCategory.travel:
        return CategoryInfo(
          label: 'سفر',
          icon: FontAwesomeIcons.plane,
          color: Colors.indigo,
        );
      case TaskCategory.entertainment:
        return CategoryInfo(
          label: 'ترفيه',
          icon: FontAwesomeIcons.gamepad,
          color: Colors.red,
        );
      default:
        return CategoryInfo(
          label: 'عام',
          icon: FontAwesomeIcons.tag,
          color: Colors.grey,
        );
    }
  }
}

class CategoryInfo {
  final String label;
  final IconData icon;
  final Color color;

  CategoryInfo({
    required this.label,
    required this.icon,
    required this.color,
  });
}

