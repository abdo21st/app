import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../models/settings.dart';
import '../services/database_service.dart';
import '../services/gamification_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_times_service.dart';

class UserProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final GamificationService _gamificationService = GamificationService();
  final NotificationService _notificationService = NotificationService();
  final PrayerTimesService _prayerTimesService = PrayerTimesService();

  User? _currentUser;
  AppSettings? _appSettings;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get currentUser => _currentUser;
  AppSettings? get appSettings => _appSettings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // تحميل المستخدم
  Future<void> loadUser() async {
    _setLoading(true);
    try {
      // TODO: الحصول على معرف المستخدم الحالي
      final userId = 1; // مؤقت
      _currentUser = await _databaseService.getUserById(userId);
      _appSettings = await _databaseService.getAppSettings();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // إنشاء مستخدم جديد
  Future<void> createUser(User user) async {
    try {
      final userId = await _databaseService.insertUser(user);
      _currentUser = user.copyWith(id: userId);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث المستخدم
  Future<void> updateUser(User user) async {
    try {
      await _databaseService.updateUser(user);
      _currentUser = user;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث الإعدادات
  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _databaseService.updateAppSettings(settings);
      _appSettings = settings;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث النقاط
  Future<void> updatePoints(int points) async {
    if (_currentUser == null) return;

    try {
      final newTotalPoints = _currentUser!.totalPoints + points;
      final updatedUser = _currentUser!.copyWith(totalPoints: newTotalPoints);
      
      // التحقق من رفع المستوى
      final levelUpdatedUser = _gamificationService.updateUserLevel(updatedUser);
      
      await updateUser(levelUpdatedUser);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث الاستمرارية
  Future<void> updateStreak(int streakDays) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(streakDays: streakDays);
      await updateUser(updatedUser);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث آخر مهمة مكتملة
  Future<void> updateLastTaskCompleted() async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(
        lastTaskCompletedAt: DateTime.now(),
      );
      await updateUser(updatedUser);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث الصورة الشخصية
  Future<void> updateProfileImage(String imagePath) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(profileImage: imagePath);
      await updateUser(updatedUser);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث الإعدادات الشخصية
  Future<void> updateUserPreferences(UserPreferences preferences) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(preferences: preferences);
      await updateUser(updatedUser);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث إعدادات أوقات الصلاة
  Future<void> updatePrayerTimesSettings(PrayerTimesSettings settings) async {
    if (_currentUser == null) return;

    try {
      final updatedPreferences = _currentUser!.preferences.copyWith(
        prayerTimes: settings,
      );
      await updateUserPreferences(updatedPreferences);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث إعدادات النوم
  Future<void> updateSleepSettings(SleepSettings settings) async {
    if (_currentUser == null) return;

    try {
      final updatedPreferences = _currentUser!.preferences.copyWith(
        sleepSettings: settings,
      );
      await updateUserPreferences(updatedPreferences);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث إعدادات الإشعارات
  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    if (_currentUser == null) return;

    try {
      final updatedPreferences = _currentUser!.preferences.copyWith(
        notificationSettings: settings,
      );
      await updateUserPreferences(updatedPreferences);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث الموقع
  Future<void> updateLocation(double latitude, double longitude) async {
    if (_currentUser == null) return;

    try {
      final updatedPrayerTimes = _currentUser!.preferences.prayerTimes.copyWith(
        latitude: latitude,
        longitude: longitude,
      );
      await updatePrayerTimesSettings(updatedPrayerTimes);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // الحصول على الموقع الحالي
  Future<void> getCurrentLocation() async {
    try {
      final position = await _prayerTimesService.getCurrentLocation();
      if (position != null) {
        await updateLocation(position.latitude, position.longitude);
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  // تفعيل الإشعارات
  Future<void> enableNotifications() async {
    try {
      await _notificationService.requestPermission();
      // TODO: جدولة الإشعارات
    } catch (e) {
      _error = e.toString();
    }
  }

  // إلغاء الإشعارات
  Future<void> disableNotifications() async {
    try {
      await _notificationService.cancelAllNotifications();
    } catch (e) {
      _error = e.toString();
    }
  }

  // جدولة الإشعارات اليومية
  Future<void> scheduleDailyNotifications() async {
    if (_currentUser == null) return;

    try {
      await _notificationService.scheduleDailySummary(_currentUser!);
    } catch (e) {
      _error = e.toString();
    }
  }

  // جدولة الإشعارات الأسبوعية
  Future<void> scheduleWeeklyNotifications() async {
    if (_currentUser == null) return;

    try {
      await _notificationService.scheduleWeeklyReport(_currentUser!);
    } catch (e) {
      _error = e.toString();
    }
  }

  // جدولة إشعارات أوقات الصلاة
  Future<void> schedulePrayerTimeNotifications() async {
    if (_currentUser == null) return;

    try {
      final prayerTimes = await _prayerTimesService.getPrayerTimesForUser(_currentUser!);
      if (prayerTimes != null) {
        await _notificationService.schedulePrayerTimeNotification(prayerTimes, _currentUser!);
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  // جدولة الإشعارات التحفيزية
  Future<void> scheduleMotivationalNotifications() async {
    if (_currentUser == null) return;

    try {
      await _notificationService.scheduleMotivationalNotification(_currentUser!);
    } catch (e) {
      _error = e.toString();
    }
  }

  // الحصول على إحصائيات المستخدم
  Future<Map<String, dynamic>> getUserStats() async {
    if (_currentUser == null) return {};

    try {
      return await _databaseService.getUserStats(_currentUser!.id!);
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // الحصول على المهام حسب الفئة
  Future<Map<String, int>> getTasksByCategory() async {
    if (_currentUser == null) return {};

    try {
      return await _databaseService.getTasksByCategory(_currentUser!.id!);
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // الحصول على التقدم نحو المستوى التالي
  double getLevelProgress() {
    if (_currentUser == null) return 0.0;
    return _gamificationService.calculateLevelProgress(_currentUser!);
  }

  // الحصول على النقاط المطلوبة للمستوى التالي
  int getPointsToNextLevel() {
    if (_currentUser == null) return 0;
    return _gamificationService.getPointsToNextLevel(_currentUser!);
  }

  // الحصول على النقاط المطلوبة للمستوى المحدد
  int getPointsToLevel(int targetLevel) {
    return _gamificationService.getPointsToLevel(targetLevel);
  }

  // فحص الإنجازات
  Future<List<Achievement>> checkAchievements() async {
    if (_currentUser == null) return [];

    try {
      // TODO: الحصول على جميع المهام للمستخدم
      final allTasks = []; // مؤقت
      return _gamificationService.checkAchievements(_currentUser!, allTasks.cast<Task>());
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    try {
      _currentUser = null;
      _appSettings = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // حذف الحساب
  Future<void> deleteAccount() async {
    if (_currentUser == null) return;

    try {
      await _databaseService.deleteUser(_currentUser!.id!);
      await logout();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تصدير البيانات
  Future<Map<String, dynamic>> exportUserData() async {
    try {
      return await _databaseService.exportData();
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // استيراد البيانات
  Future<void> importUserData(Map<String, dynamic> data) async {
    try {
      await _databaseService.importData(data);
      await loadUser();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // النسخ الاحتياطي
  Future<void> backupData() async {
    try {
      // TODO: تنفيذ النسخ الاحتياطي
    } catch (e) {
      _error = e.toString();
    }
  }

  // استعادة البيانات
  Future<void> restoreData() async {
    try {
      // TODO: تنفيذ استعادة البيانات
    } catch (e) {
      _error = e.toString();
    }
  }

  // تعيين حالة التحميل
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // مسح الخطأ
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
