import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SuggestionsWidget extends StatelessWidget {
  const SuggestionsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.lightbulb,
                  color: Colors.amber.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'اقتراحات ذكية',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSuggestion(
              icon: FontAwesomeIcons.clock,
              title: 'وقت مثالي للمهام',
              description: 'هذا وقت جيد للمهام التي تتطلب تركيزاً عالياً',
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildSuggestion(
              icon: FontAwesomeIcons.water,
              title: 'تذكير الماء',
              description: 'لا تنس شرب الماء. الترطيب مهم لصحتك',
              color: Colors.cyan,
            ),
            const SizedBox(height: 12),
            _buildSuggestion(
              icon: FontAwesomeIcons.personWalking,
              title: 'وقت المشي',
              description: 'خصص 10 دقائق للمشي. الحركة تحسن الإنتاجية',
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestion({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
