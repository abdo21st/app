import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback? onAddTask;
  final VoidCallback? onViewCalendar;
  final VoidCallback? onViewProfile;
  final VoidCallback? onViewSettings;
  final VoidCallback? onSmartTasks;
  final VoidCallback? onSmartChat;
  final VoidCallback? onAnalytics;
  final VoidCallback? onAdvancedSettings;

  const QuickActions({
    Key? key,
    this.onAddTask,
    this.onViewCalendar,
    this.onViewProfile,
    this.onViewSettings,
    this.onSmartTasks,
    this.onSmartChat,
    this.onAnalytics,
    this.onAdvancedSettings,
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
              'الإجراءات السريعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: FontAwesomeIcons.plus,
                  label: 'إضافة مهمة',
                  color: Colors.blue,
                  onTap: onAddTask,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.calendar,
                  label: 'التقويم',
                  color: Colors.green,
                  onTap: onViewCalendar,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.user,
                  label: 'الملف الشخصي',
                  color: Colors.purple,
                  onTap: onViewProfile,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.brain,
                  label: 'المهام الذكية',
                  color: Colors.purple,
                  onTap: onSmartTasks,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.robot,
                  label: 'الدردشة الذكية',
                  color: Colors.teal,
                  onTap: onSmartChat,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.chartLine,
                  label: 'الإحصائيات',
                  color: Colors.orange,
                  onTap: onAnalytics,
                ),
                _buildActionButton(
                  icon: FontAwesomeIcons.gear,
                  label: 'الإعدادات المتقدمة',
                  color: Colors.grey,
                  onTap: onAdvancedSettings,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
