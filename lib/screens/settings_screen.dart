import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/user_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final user = userProvider.currentUser;
          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildNotificationsSection(user),
              const SizedBox(height: 16),
              _buildAppearanceSection(user),
              const SizedBox(height: 16),
              _buildLanguageSection(user),
              const SizedBox(height: 16),
              _buildPrayerTimesSection(user),
              const SizedBox(height: 16),
              _buildSleepSection(user),
              const SizedBox(height: 16),
              _buildGamificationSection(user),
              const SizedBox(height: 16),
              _buildDataSection(user),
              const SizedBox(height: 16),
              _buildAboutSection(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationsSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الإشعارات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('تفعيل الإشعارات'),
              subtitle: const Text('تلقي إشعارات المهام والتذكيرات'),
              value: user.preferences.notificationSettings.taskReminders,
              onChanged: (value) {
                // TODO: تحديث إعدادات الإشعارات
              },
            ),
            SwitchListTile(
              title: const Text('التذكيرات اليومية'),
              subtitle: const Text('تلقي ملخص يومي للمهام'),
              value: user.preferences.notificationSettings.dailySummary,
              onChanged: (value) {
                // TODO: تحديث إعدادات التذكيرات اليومية
              },
            ),
            SwitchListTile(
              title: const Text('التقارير الأسبوعية'),
              subtitle: const Text('تلقي تقرير أسبوعي للإنجازات'),
              value: user.preferences.notificationSettings.weeklyReport,
              onChanged: (value) {
                // TODO: تحديث إعدادات التقارير الأسبوعية
              },
            ),
            SwitchListTile(
              title: const Text('الرسائل التحفيزية'),
              subtitle: const Text('تلقي رسائل تحفيزية'),
              value: user.preferences.notificationSettings.motivationalMessages,
              onChanged: (value) {
                // TODO: تحديث إعدادات الرسائل التحفيزية
              },
            ),
            SwitchListTile(
              title: const Text('تذكيرات الصلاة'),
              subtitle: const Text('تلقي تذكيرات أوقات الصلاة'),
              value: user.preferences.notificationSettings.prayerTimeReminders,
              onChanged: (value) {
                // TODO: تحديث إعدادات تذكيرات الصلاة
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المظهر',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(FontAwesomeIcons.palette),
              title: const Text('الوضع المظلم'),
              subtitle: const Text('تفعيل الوضع المظلم'),
              trailing: Switch(
                value: user.preferences.darkMode,
                onChanged: (value) {
                  // TODO: تحديث الوضع المظلم
                },
              ),
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.paintbrush),
              title: const Text('اللون الأساسي'),
              subtitle: const Text('اختيار لون التطبيق الأساسي'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شاشة اختيار الألوان
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'اللغة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(FontAwesomeIcons.language),
              title: const Text('لغة التطبيق'),
              subtitle: const Text('العربية'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شاشة اختيار اللغة
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTimesSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أوقات الصلاة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('تفعيل أوقات الصلاة'),
              subtitle: const Text('عرض أوقات الصلاة في التطبيق'),
              value: user.preferences.prayerTimes.enabled,
              onChanged: (value) {
                // TODO: تحديث إعدادات أوقات الصلاة
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.locationDot),
              title: const Text('الموقع'),
              subtitle: Text(user.preferences.prayerTimes.city),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شاشة اختيار الموقع
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.calculator),
              title: const Text('طريقة الحساب'),
              subtitle: const Text('أم القرى'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شاشة اختيار طريقة الحساب
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أوقات النوم',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('تفعيل أوقات النوم'),
              subtitle: const Text('حظر المهام خلال أوقات النوم'),
              value: user.preferences.sleepSettings.enabled,
              onChanged: (value) {
                // TODO: تحديث إعدادات أوقات النوم
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.bed),
              title: const Text('وقت النوم'),
              subtitle: Text('${user.preferences.sleepSettings.sleepStart} - ${user.preferences.sleepSettings.sleepEnd}'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شاشة تعديل أوقات النوم
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGamificationSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'النظام التحفيزي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('تفعيل النقاط'),
              subtitle: const Text('كسب النقاط لإنجاز المهام'),
              value: user.preferences.gamificationSettings.pointsSystem,
              onChanged: (value) {
                // TODO: تحديث إعدادات النقاط
              },
            ),
            SwitchListTile(
              title: const Text('نظام المستويات'),
              subtitle: const Text('الترقي في المستويات'),
              value: user.preferences.gamificationSettings.levelsSystem,
              onChanged: (value) {
                // TODO: تحديث إعدادات المستويات
              },
            ),
            SwitchListTile(
              title: const Text('الإنجازات'),
              subtitle: const Text('كسب الإنجازات والشارات'),
              value: user.preferences.gamificationSettings.achievementsSystem,
              onChanged: (value) {
                // TODO: تحديث إعدادات الإنجازات
              },
            ),
            SwitchListTile(
              title: const Text('الاستمرارية'),
              subtitle: const Text('تتبع الأيام المتتالية'),
              value: user.preferences.gamificationSettings.streaksSystem,
              onChanged: (value) {
                // TODO: تحديث إعدادات الاستمرارية
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSection(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'البيانات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(FontAwesomeIcons.download),
              title: const Text('تصدير البيانات'),
              subtitle: const Text('حفظ نسخة احتياطية من البيانات'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: تصدير البيانات
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.upload),
              title: const Text('استيراد البيانات'),
              subtitle: const Text('استعادة البيانات من النسخة الاحتياطية'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: استيراد البيانات
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.trash),
              title: const Text('حذف جميع البيانات'),
              subtitle: const Text('حذف جميع البيانات نهائياً'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                _showDeleteDataDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'حول التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(FontAwesomeIcons.info),
              title: const Text('إصدار التطبيق'),
              subtitle: const Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.heart),
              title: const Text('تطوير'),
              subtitle: const Text('فريق التطوير'),
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.shield),
              title: const Text('سياسة الخصوصية'),
              subtitle: const Text('قراءة سياسة الخصوصية'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح سياسة الخصوصية
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.fileContract),
              title: const Text('شروط الاستخدام'),
              subtitle: const Text('قراءة شروط الاستخدام'),
              trailing: const Icon(FontAwesomeIcons.chevronRight),
              onTap: () {
                // TODO: فتح شروط الاستخدام
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف جميع البيانات'),
        content: const Text('هل أنت متأكد من حذف جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              // TODO: حذف جميع البيانات
              Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

