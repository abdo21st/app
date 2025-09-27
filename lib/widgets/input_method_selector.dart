import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../screens/add_task_screen.dart';

class InputMethodSelector extends StatelessWidget {
  final InputMethod selectedMethod;
  final Function(InputMethod) onMethodChanged;

  const InputMethodSelector({
    Key? key,
    required this.selectedMethod,
    required this.onMethodChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'طريقة الإدخال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMethodButton(
                    icon: FontAwesomeIcons.keyboard,
                    label: 'نص',
                    method: InputMethod.text,
                    isSelected: selectedMethod == InputMethod.text,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMethodButton(
                    icon: FontAwesomeIcons.microphone,
                    label: 'صوت',
                    method: InputMethod.voice,
                    isSelected: selectedMethod == InputMethod.voice,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMethodButton(
                    icon: FontAwesomeIcons.image,
                    label: 'صورة',
                    method: InputMethod.image,
                    isSelected: selectedMethod == InputMethod.image,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodButton({
    required IconData icon,
    required String label,
    required InputMethod method,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => onMethodChanged(method),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade100 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Colors.grey.shade600,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.blue : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

