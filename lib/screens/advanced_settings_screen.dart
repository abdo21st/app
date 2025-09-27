import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/user.dart' as user_model;

class AdvancedSettingsScreen extends StatefulWidget {
  const AdvancedSettingsScreen({Key? key}) : super(key: key);

  @override
  State<AdvancedSettingsScreen> createState() => _AdvancedSettingsScreenState();
}

class _AdvancedSettingsScreenState extends State<AdvancedSettingsScreen> {
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _autoBackup = true;
  bool _analyticsEnabled = true;
  
  String _language = 'ar';
  String _timezone = 'Asia/Riyadh';
  String _dateFormat = 'dd/MM/yyyy';
  String _timeFormat = '24h';
  
  // إعدادات أوقات الصلاة
  bool _prayerTimesEnabled = true;
  double _latitude = 24.7136;
  double _longitude = 46.6753;
  String _city = 'الرياض';
  String _country = 'السعودية';
  int _calculationMethod = 4;
  bool _autoLocation = true;
  bool _blockScheduling = true;
  
  // إعدادات النوم
  bool _sleepEnabled = true;
  TimeOfDay _sleepStart = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _sleepEnd = const TimeOfDay(hour: 7, minute: 0);
  
  // إعدادات النظام التحفيزي
  bool _pointsSystem = true;
  bool _levelsSystem = true;
  bool _achievementsSystem = true;
  bool _streaksSystem = true;
  int _pointsPerTask = 10;
  int _pointsForEarlyCompletion = 5;
  int _pointsForDifficulty = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات المتقدمة'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('المظهر والواجهة'),
            _buildSwitchTile('الوضع المظلم', _darkMode, (value) => setState(() => _darkMode = value)),
            _buildDropdownTile('اللغة', _language, ['ar', 'en'], (value) => setState(() => _language = value)),
            _buildDropdownTile('المنطقة الزمنية', _timezone, ['Asia/Riyadh', 'Asia/Dubai', 'Europe/London'], (value) => setState(() => _timezone = value)),
            
            const SizedBox(height: 24),
            _buildSectionTitle('الإشعارات'),
            _buildSwitchTile('تفعيل الإشعارات', _notificationsEnabled, (value) => setState(() => _notificationsEnabled = value)),
            _buildSwitchTile('الصوت', _soundEnabled, (value) => setState(() => _soundEnabled = value)),
            _buildSwitchTile('الاهتزاز', _vibrationEnabled, (value) => setState(() => _vibrationEnabled = value)),
            
            const SizedBox(height: 24),
            _buildSectionTitle('أوقات الصلاة'),
            _buildSwitchTile('تفعيل أوقات الصلاة', _prayerTimesEnabled, (value) => setState(() => _prayerTimesEnabled = value)),
            _buildTextFieldTile('المدينة', _city, (value) => setState(() => _city = value)),
            _buildTextFieldTile('الدولة', _country, (value) => setState(() => _country = value)),
            _buildSwitchTile('الموقع التلقائي', _autoLocation, (value) => setState(() => _autoLocation = value)),
            _buildSwitchTile('منع الجدولة خلال الصلاة', _blockScheduling, (value) => setState(() => _blockScheduling = value)),
            
            const SizedBox(height: 24),
            _buildSectionTitle('أوقات النوم'),
            _buildSwitchTile('تفعيل أوقات النوم', _sleepEnabled, (value) => setState(() => _sleepEnabled = value)),
            _buildTimeTile('وقت النوم', _sleepStart, (value) => setState(() => _sleepStart = value)),
            _buildTimeTile('وقت الاستيقاظ', _sleepEnd, (value) => setState(() => _sleepEnd = value)),
            
            const SizedBox(height: 24),
            _buildSectionTitle('النظام التحفيزي'),
            _buildSwitchTile('نظام النقاط', _pointsSystem, (value) => setState(() => _pointsSystem = value)),
            _buildSwitchTile('نظام المستويات', _levelsSystem, (value) => setState(() => _levelsSystem = value)),
            _buildSwitchTile('نظام الإنجازات', _achievementsSystem, (value) => setState(() => _achievementsSystem = value)),
            _buildSwitchTile('نظام الاستمرارية', _streaksSystem, (value) => setState(() => _streaksSystem = value)),
            
            const SizedBox(height: 24),
            _buildSectionTitle('النسخ الاحتياطي'),
            _buildSwitchTile('النسخ الاحتياطي التلقائي', _autoBackup, (value) => setState(() => _autoBackup = value)),
            _buildActionTile('تصدير البيانات', FontAwesomeIcons.download, () => _exportData()),
            _buildActionTile('استيراد البيانات', FontAwesomeIcons.upload, () => _importData()),
            
            const SizedBox(height: 24),
            _buildSectionTitle('الخصوصية'),
            _buildSwitchTile('تحليلات الاستخدام', _analyticsEnabled, (value) => setState(() => _analyticsEnabled = value)),
            _buildActionTile('حذف جميع البيانات', FontAwesomeIcons.trash, () => _deleteAllData()),
            
            const SizedBox(height: 32),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return Card(
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        secondary: const Icon(FontAwesomeIcons.gear),
      ),
    );
  }

  Widget _buildDropdownTile(String title, String value, List<String> options, Function(String) onChanged) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: DropdownButton<String>(
          value: value,
          onChanged: (newValue) => onChanged(newValue!),
          items: options.map((option) => DropdownMenuItem(
            value: option,
            child: Text(option),
          )).toList(),
        ),
        leading: const Icon(FontAwesomeIcons.language),
      ),
    );
  }

  Widget _buildTextFieldTile(String title, String value, Function(String) onChanged) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: SizedBox(
          width: 150,
          child: TextField(
            controller: TextEditingController(text: value),
            onChanged: onChanged,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
          ),
        ),
        leading: const Icon(FontAwesomeIcons.locationDot),
      ),
    );
  }

  Widget _buildTimeTile(String title, TimeOfDay time, Function(TimeOfDay) onChanged) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        onTap: () async {
          final newTime = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (newTime != null) {
            onChanged(newTime);
          }
        },
        leading: const Icon(FontAwesomeIcons.clock),
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap) {
    return Card(
      child: ListTile(
        title: Text(title),
        leading: Icon(icon),
        trailing: const Icon(FontAwesomeIcons.chevronRight),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _saveSettings,
        icon: const Icon(FontAwesomeIcons.floppyDisk),
        label: const Text('حفظ الإعدادات'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  void _exportData() {
    // TODO: تنفيذ تصدير البيانات
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم تنفيذ تصدير البيانات قريباً')),
    );
  }

  void _importData() {
    // TODO: تنفيذ استيراد البيانات
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم تنفيذ استيراد البيانات قريباً')),
    );
  }

  void _deleteAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              // TODO: تنفيذ حذف البيانات
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف جميع البيانات')),
              );
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _saveSettings() {
    // TODO: حفظ الإعدادات
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات بنجاح')),
    );
  }
}
