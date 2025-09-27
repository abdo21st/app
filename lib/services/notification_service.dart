import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/user.dart';
import 'web_notification_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final WebNotificationService _webNotifications = WebNotificationService();
  bool _isInitialized = false;

  // تهيئة خدمة الإشعارات
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    if (kIsWeb) {
      await _webNotifications.requestPermission();
      _isInitialized = true;
      return;
    }

    // إعدادات Android
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // إعدادات iOS
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  // معالج النقر على الإشعار
  void _onNotificationTapped(NotificationResponse response) {
    // يمكن إضافة منطق التنقل هنا
    print('تم النقر على الإشعار: ${response.payload}');
  }

  // طلب إذن الإشعارات
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  // التحقق من إذن الإشعارات
  Future<bool> hasPermission() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  // جدولة إشعار مهمة
  Future<void> scheduleTaskNotification(Task task, User user) async {
    if (!user.preferences.notificationSettings.taskReminders) return;
    if (!await hasPermission()) return;

    final notificationId = task.id ?? DateTime.now().millisecondsSinceEpoch;
    
    // إشعار قبل المهمة بـ 15 دقيقة
    if (task.hasReminder && task.reminderTime != null) {
      await _scheduleNotification(
        id: notificationId,
        title: 'تذكير: ${task.title}',
        body: 'تبقى 15 دقيقة على بداية المهمة',
        scheduledTime: task.reminderTime!,
        payload: 'task_reminder_${task.id}',
      );
    }

    // إشعار عند بداية المهمة
    await _scheduleNotification(
      id: notificationId + 1,
      title: 'حان وقت المهمة: ${task.title}',
      body: task.description,
      scheduledTime: task.startTime,
      payload: 'task_start_${task.id}',
    );

    // إشعار قبل انتهاء المهمة بـ 30 دقيقة
    final endReminderTime = task.endTime.subtract(Duration(minutes: 30));
    if (endReminderTime.isAfter(DateTime.now())) {
      await _scheduleNotification(
        id: notificationId + 2,
        title: 'تنبيه: ${task.title}',
        body: 'تبقى 30 دقيقة على انتهاء المهمة',
        scheduledTime: endReminderTime,
        payload: 'task_end_reminder_${task.id}',
      );
    }
  }

  // جدولة إشعار يومي
  Future<void> scheduleDailySummary(User user) async {
    if (!user.preferences.notificationSettings.dailySummary) return;
    if (!await hasPermission()) return;

    // جدولة الإشعار في الساعة 8 صباحاً كل يوم
    final now = DateTime.now();
    final scheduledTime = DateTime(now.year, now.month, now.day, 8, 0);
    
    await _scheduleNotification(
      id: 1000,
      title: 'ملخص يومك',
      body: 'راجع مهامك اليومية وابدأ يومك بإنتاجية',
      scheduledTime: scheduledTime,
      payload: 'daily_summary',
      repeatInterval: RepeatInterval.daily,
    );
  }

  // جدولة إشعار أسبوعي
  Future<void> scheduleWeeklyReport(User user) async {
    if (!user.preferences.notificationSettings.weeklyReport) return;
    if (!await hasPermission()) return;

    // جدولة الإشعار كل يوم أحد في الساعة 9 صباحاً
    final now = DateTime.now();
    final daysUntilSunday = (7 - now.weekday) % 7;
    final scheduledTime = DateTime(now.year, now.month, now.day + daysUntilSunday, 9, 0);
    
    await _scheduleNotification(
      id: 2000,
      title: 'تقريرك الأسبوعي',
      body: 'راجع إنجازاتك هذا الأسبوع وخطط للأسبوع القادم',
      scheduledTime: scheduledTime,
      payload: 'weekly_report',
      repeatInterval: RepeatInterval.weekly,
    );
  }

  // جدولة إشعار أوقات الصلاة
  Future<void> schedulePrayerTimeNotification(dynamic prayerTimes, User user) async {
    if (!user.preferences.notificationSettings.prayerTimeReminders) return;
    if (!await hasPermission()) return;

    final prayerTimesList = prayerTimes.getAllPrayerTimes();
    
    for (int i = 0; i < prayerTimesList.length; i++) {
      final prayer = prayerTimesList[i];
      final prayerTime = prayer['time'] as DateTime;
      
      // إشعار قبل الصلاة بـ 10 دقائق
      final reminderTime = prayerTime.subtract(Duration(minutes: 10));
      
      if (reminderTime.isAfter(DateTime.now())) {
        await _scheduleNotification(
          id: 3000 + i,
          title: 'تذكير الصلاة',
          body: 'حان وقت صلاة ${prayer['arabic']}',
          scheduledTime: reminderTime,
          payload: 'prayer_reminder_${prayer['name']}',
        );
      }
    }
  }

  // جدولة إشعار تحفيزي
  Future<void> scheduleMotivationalNotification(User user) async {
    if (!user.preferences.notificationSettings.motivationalMessages) return;
    if (!await hasPermission()) return;

    final motivationalMessages = [
      'استمر في التقدم! كل خطوة تقربك من هدفك',
      'اليوم هو فرصتك لإنجاز شيء رائع',
      'لا تنس أن تأخذ استراحة وتعتني بنفسك',
      'أنت أقوى مما تعتقد. استمر في المحاولة',
      'كل مهمة تنجزها هي خطوة نحو النجاح',
      'خذ وقتك للتفكير في إنجازاتك اليوم',
      'التركيز على المهمة الحالية هو مفتاح النجاح',
      'لا تتردد في طلب المساعدة عند الحاجة',
      'تذكر أن كل خبير كان يوماً مبتدئاً',
      'الاستمرارية هي سر النجاح',
    ];

    // جدولة إشعار تحفيزي عشوائي كل يوم
    final now = DateTime.now();
    final random = DateTime.now().millisecondsSinceEpoch % motivationalMessages.length;
    final message = motivationalMessages[random];
    
    final scheduledTime = DateTime(now.year, now.month, now.day, 12, 0);
    
    await _scheduleNotification(
      id: 4000,
      title: 'رسالة تحفيزية',
      body: message,
      scheduledTime: scheduledTime,
      payload: 'motivational_message',
      repeatInterval: RepeatInterval.daily,
    );
  }

  // جدولة إشعار مخصص
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String payload,
    RepeatInterval? repeatInterval,
  }) async {
    if (!_isInitialized) await initialize();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'task_manager_channel',
      'إدارة المهام',
      channelDescription: 'إشعارات تطبيق إدارة المهام',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.getLocation('Asia/Riyadh')),
      details,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: repeatInterval != null ? DateTimeComponents.time : null,
    );
  }

  // إلغاء إشعار مهمة
  Future<void> cancelTaskNotification(int taskId) async {
    await _notifications.cancel(taskId);
    await _notifications.cancel(taskId + 1);
    await _notifications.cancel(taskId + 2);
  }

  // إلغاء جميع الإشعارات
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // إلغاء إشعارات محددة
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // الحصول على الإشعارات المجدولة
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // إشعار فوري
  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();
    if (!await hasPermission()) return;

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'instant_notifications',
      'إشعارات فورية',
      channelDescription: 'إشعارات فورية من التطبيق',
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch,
      title,
      body,
      details,
      payload: payload,
    );
  }

  // إشعار إنجاز مهمة
  Future<void> showTaskCompletedNotification(Task task) async {
    await showInstantNotification(
      title: '🎉 تم إنجاز المهمة!',
      body: 'تهانينا! لقد أكملت مهمة "${task.title}"',
      payload: 'task_completed_${task.id}',
    );
  }

  // إشعار مهمة متأخرة
  Future<void> showOverdueTaskNotification(Task task) async {
    await showInstantNotification(
      title: '⚠️ مهمة متأخرة',
      body: 'المهمة "${task.title}" متأخرة عن موعدها',
      payload: 'task_overdue_${task.id}',
    );
  }

  // إشعار مستوى جديد
  Future<void> showLevelUpNotification(int newLevel) async {
    await showInstantNotification(
      title: '🏆 مستوى جديد!',
      body: 'تهانينا! لقد وصلت للمستوى $newLevel',
      payload: 'level_up_$newLevel',
    );
  }

  // إشعار إنجاز جديد
  Future<void> showAchievementNotification(String achievementName) async {
    await showInstantNotification(
      title: '🏅 إنجاز جديد!',
      body: 'تهانينا! لقد حصلت على إنجاز "$achievementName"',
      payload: 'achievement_$achievementName',
    );
  }

  // إشعار تذكير استراحة
  Future<void> showBreakReminderNotification() async {
    await showInstantNotification(
      title: '☕ وقت الاستراحة',
      body: 'خذ استراحة قصيرة لتعود بنشاط أكبر',
      payload: 'break_reminder',
    );
  }

  // إشعار تذكير نوم
  Future<void> showSleepReminderNotification() async {
    await showInstantNotification(
      title: '😴 وقت النوم',
      body: 'حان وقت النوم. تأكد من الحصول على قسط كافٍ من الراحة',
      payload: 'sleep_reminder',
    );
  }

  // إشعار تذكير صلاة
  Future<void> showPrayerReminderNotification(String prayerName) async {
    await showInstantNotification(
      title: '🕌 تذكير الصلاة',
      body: 'حان وقت صلاة $prayerName',
      payload: 'prayer_reminder_$prayerName',
    );
  }

  // إشعار تذكير ماء
  Future<void> showWaterReminderNotification() async {
    await showInstantNotification(
      title: '💧 تذكير الماء',
      body: 'لا تنس شرب الماء. الترطيب مهم لصحتك',
      payload: 'water_reminder',
    );
  }

  // إشعار تذكير تمرين
  Future<void> showExerciseReminderNotification() async {
    await showInstantNotification(
      title: '🏃‍♂️ وقت التمرين',
      body: 'حان وقت ممارسة الرياضة. حتى المشي البسيط مفيد',
      payload: 'exercise_reminder',
    );
  }

  // إشعار تذكير قراءة
  Future<void> showReadingReminderNotification() async {
    await showInstantNotification(
      title: '📚 وقت القراءة',
      body: 'خصص وقتاً للقراءة. المعرفة هي القوة',
      payload: 'reading_reminder',
    );
  }

  // إشعار تذكير تأمل
  Future<void> showMeditationReminderNotification() async {
    await showInstantNotification(
      title: '🧘‍♂️ وقت التأمل',
      body: 'خذ وقتاً للتأمل والاسترخاء. العقل الهادئ أكثر إنتاجية',
      payload: 'meditation_reminder',
    );
  }

  // إشعار تذكير عائلة
  Future<void> showFamilyTimeReminderNotification() async {
    await showInstantNotification(
      title: '👨‍👩‍👧‍👦 وقت العائلة',
      body: 'خصص وقتاً لقضاء وقت ممتع مع عائلتك',
      payload: 'family_time_reminder',
    );
  }

  // إشعار تذكير أصدقاء
  Future<void> showFriendsReminderNotification() async {
    await showInstantNotification(
      title: '👥 وقت الأصدقاء',
      body: 'تواصل مع أصدقائك. العلاقات الاجتماعية مهمة',
      payload: 'friends_reminder',
    );
  }

  // إشعار تذكير هواية
  Future<void> showHobbyReminderNotification() async {
    await showInstantNotification(
      title: '🎨 وقت الهواية',
      body: 'خصص وقتاً لهوايتك المفضلة. الإبداع يريح العقل',
      payload: 'hobby_reminder',
    );
  }

  // إشعار تذكير تطوع
  Future<void> showVolunteerReminderNotification() async {
    await showInstantNotification(
      title: '🤝 وقت التطوع',
      body: 'ساعد الآخرين. العطاء يجلب السعادة',
      payload: 'volunteer_reminder',
    );
  }

  // إشعار تذكير تعلم
  Future<void> showLearningReminderNotification() async {
    await showInstantNotification(
      title: '📖 وقت التعلم',
      body: 'استثمر في نفسك. التعلم المستمر هو المفتاح',
      payload: 'learning_reminder',
    );
  }

  // إشعار تذكير تخطيط
  Future<void> showPlanningReminderNotification() async {
    await showInstantNotification(
      title: '📋 وقت التخطيط',
      body: 'خطط ليومك. التخطيط الجيد يوفر الوقت',
      payload: 'planning_reminder',
    );
  }

  // إشعار تذكير مراجعة
  Future<void> showReviewReminderNotification() async {
    await showInstantNotification(
      title: '🔍 وقت المراجعة',
      body: 'راجع مهامك. المراجعة تساعد على التحسين',
      payload: 'review_reminder',
    );
  }

  // إشعار تذكير هدف
  Future<void> showGoalReminderNotification() async {
    await showInstantNotification(
      title: '🎯 وقت الهدف',
      body: 'راجع أهدافك. الأهداف الواضحة تقود إلى النجاح',
      payload: 'goal_reminder',
    );
  }

  // إشعار تذكير شكر
  Future<void> showGratitudeReminderNotification() async {
    await showInstantNotification(
      title: '🙏 وقت الشكر',
      body: 'اشكر على النعم. الامتنان يجلب السعادة',
      payload: 'gratitude_reminder',
    );
  }
}
