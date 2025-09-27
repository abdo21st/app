import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/user.dart';
import 'storage_service.dart';
import 'web_notification_service.dart';

class SmartReminderService {
  static final SmartReminderService _instance = SmartReminderService._internal();
  factory SmartReminderService() => _instance;
  SmartReminderService._internal();

  final StorageService _storageService = StorageService();
  final WebNotificationService _notificationService = WebNotificationService();

  // جدولة التذكيرات الذكية
  Future<void> scheduleSmartReminders(int userId) async {
    try {
      final tasks = await _storageService.loadTasks();
      final userTasks = tasks.where((task) => task.userId == userId).toList();
      
      for (final task in userTasks) {
        if (task.status == TaskStatus.pending) {
          await _scheduleTaskReminders(task);
        }
      }
    } catch (e) {
      print('خطأ في جدولة التذكيرات الذكية: $e');
    }
  }

  // جدولة تذكيرات المهمة
  Future<void> _scheduleTaskReminders(Task task) async {
    try {
      final now = DateTime.now();
      final taskStart = task.startTime;
      final timeDiff = taskStart.difference(now);
      
      // تذكير قبل ساعة
      if (timeDiff.inHours >= 1) {
        await _scheduleReminder(
          task,
          taskStart.subtract(const Duration(hours: 1)),
          'تذكير: ${task.title} بعد ساعة',
          'مهمة "${task.title}" ستبدأ بعد ساعة',
        );
      }
      
      // تذكير قبل 15 دقيقة
      if (timeDiff.inMinutes >= 15) {
        await _scheduleReminder(
          task,
          taskStart.subtract(const Duration(minutes: 15)),
          'تذكير: ${task.title} قريباً',
          'مهمة "${task.title}" ستبدأ خلال 15 دقيقة',
        );
      }
      
      // تذكير عند بداية المهمة
      if (timeDiff.inMinutes >= 0) {
        await _scheduleReminder(
          task,
          taskStart,
          'حان وقت: ${task.title}',
          'وقت البدء في مهمة "${task.title}"',
        );
      }
      
      // تذكير قبل انتهاء المهمة
      if (task.endTime.difference(now).inMinutes >= 15) {
        await _scheduleReminder(
          task,
          task.endTime.subtract(const Duration(minutes: 15)),
          'تنبيه: ${task.title} ينتهي قريباً',
          'مهمة "${task.title}" ستنتهي خلال 15 دقيقة',
        );
      }
      
    } catch (e) {
      print('خطأ في جدولة تذكيرات المهمة: $e');
    }
  }

  // جدولة تذكير
  Future<void> _scheduleReminder(Task task, DateTime reminderTime, String title, String body) async {
    try {
      if (kIsWeb) {
        await _notificationService.showNotification(
          title: title,
          body: body,
          payload: task.id.toString(),
        );
      }
    } catch (e) {
      print('خطأ في جدولة التذكير: $e');
    }
  }

  // تذكيرات ذكية بناءً على أنماط المستخدم
  Future<void> schedulePatternBasedReminders(int userId) async {
    try {
      final tasks = await _storageService.loadTasks();
      final userTasks = tasks.where((task) => task.userId == userId).toList();
      
      if (userTasks.isEmpty) return;
      
      // تحليل أنماط المستخدم
      final patterns = _analyzeUserPatterns(userTasks);
      
      // تذكير بناءً على الوقت المفضل
      if (patterns['favoriteHour'] != null) {
        await _scheduleTimeBasedReminder(userId, patterns['favoriteHour']);
      }
      
      // تذكير بناءً على الفئة المفضلة
      if (patterns['favoriteCategory'] != null) {
        await _scheduleCategoryBasedReminder(userId, patterns['favoriteCategory']);
      }
      
      // تذكير بناءً على معدل الإنجاز
      if (patterns['completionRate'] < 0.5) {
        await _scheduleMotivationalReminder(userId);
      }
      
    } catch (e) {
      print('خطأ في جدولة التذكيرات الذكية: $e');
    }
  }

  // تحليل أنماط المستخدم
  Map<String, dynamic> _analyzeUserPatterns(List<Task> tasks) {
    final patterns = <String, dynamic>{};
    
    // تحليل الأوقات المفضلة
    final hourCount = <int, int>{};
    for (final task in tasks) {
      final hour = task.startTime.hour;
      hourCount[hour] = (hourCount[hour] ?? 0) + 1;
    }
    
    if (hourCount.isNotEmpty) {
      patterns['favoriteHour'] = hourCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    }
    
    // تحليل الفئات المفضلة
    final categoryCount = <TaskCategory, int>{};
    for (final task in tasks) {
      categoryCount[task.category] = (categoryCount[task.category] ?? 0) + 1;
    }
    
    if (categoryCount.isNotEmpty) {
      patterns['favoriteCategory'] = categoryCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    }
    
    // تحليل معدل الإنجاز
    final completedTasks = tasks.where((task) => task.status == TaskStatus.completed).length;
    patterns['completionRate'] = completedTasks / tasks.length;
    
    return patterns;
  }

  // تذكير بناءً على الوقت المفضل
  Future<void> _scheduleTimeBasedReminder(int userId, int favoriteHour) async {
    try {
      final now = DateTime.now();
      final reminderTime = DateTime(now.year, now.month, now.day, favoriteHour, 0);
      
      if (reminderTime.isAfter(now)) {
        await _notificationService.showNotification(
          title: 'وقتك المفضل للعمل',
          body: 'هذا هو الوقت الذي تفضل العمل فيه. هل تريد إضافة مهمة جديدة؟',
        );
      }
    } catch (e) {
      print('خطأ في تذكير الوقت المفضل: $e');
    }
  }

  // تذكير بناءً على الفئة المفضلة
  Future<void> _scheduleCategoryBasedReminder(int userId, TaskCategory favoriteCategory) async {
    try {
      final categoryName = _getCategoryName(favoriteCategory);
      await _notificationService.showNotification(
        title: 'اقتراح مهمة $categoryName',
        body: 'لماذا لا تضيف مهمة جديدة في $categoryName؟',
      );
    } catch (e) {
      print('خطأ في تذكير الفئة المفضلة: $e');
    }
  }

  // تذكير تحفيزي
  Future<void> _scheduleMotivationalReminder(int userId) async {
    try {
      final motivationalMessages = [
        'لا تستسلم! كل خطوة تقربك من الهدف',
        'التقدم يبدأ بخطوة واحدة. ابدأ الآن!',
        'أنت أقوى مما تعتقد. يمكنك إنجاز المهام!',
        'كل يوم جديد فرصة للتقدم. استغلها!',
        'النجاح يأتي لمن يبذل الجهد. أنت على الطريق الصحيح!',
      ];
      
      final randomMessage = motivationalMessages[DateTime.now().millisecondsSinceEpoch % motivationalMessages.length];
      
      await _notificationService.showNotification(
        title: 'رسالة تحفيزية',
        body: randomMessage,
      );
    } catch (e) {
      print('خطأ في التذكير التحفيزي: $e');
    }
  }

  // تذكيرات أوقات الصلاة
  Future<void> schedulePrayerReminders() async {
    try {
      final prayerTimes = {
        'الفجر': '05:30',
        'الظهر': '12:00',
        'العصر': '15:30',
        'المغرب': '18:00',
        'العشاء': '19:30',
      };
      
      for (final entry in prayerTimes.entries) {
        await _notificationService.showNotification(
          title: 'وقت الصلاة',
          body: 'حان وقت صلاة ${entry.key}',
        );
      }
    } catch (e) {
      print('خطأ في تذكيرات الصلاة: $e');
    }
  }

  // تذكيرات النوم
  Future<void> scheduleSleepReminders() async {
    try {
      final now = DateTime.now();
      final sleepTime = DateTime(now.year, now.month, now.day, 22, 30); // 10:30 مساءً
      
      if (sleepTime.isAfter(now)) {
        await _notificationService.showNotification(
          title: 'وقت النوم',
          body: 'حان وقت النوم. استعد للراحة!',
        );
      }
    } catch (e) {
      print('خطأ في تذكيرات النوم: $e');
    }
  }

  // تذكيرات الاستراحة
  Future<void> scheduleBreakReminders() async {
    try {
      final now = DateTime.now();
      final breakTime = now.add(const Duration(hours: 2)); // كل ساعتين
      
      await _notificationService.showNotification(
        title: 'وقت الاستراحة',
        body: 'خذ استراحة قصيرة. هذا سيساعدك على التركيز أكثر!',
      );
    } catch (e) {
      print('خطأ في تذكيرات الاستراحة: $e');
    }
  }

  // تذكيرات المياه
  Future<void> scheduleWaterReminders() async {
    try {
      final now = DateTime.now();
      final waterTime = now.add(const Duration(hours: 1)); // كل ساعة
      
      await _notificationService.showNotification(
        title: 'اشرب الماء',
        body: 'لا تنس شرب الماء. الترطيب مهم لصحتك!',
      );
    } catch (e) {
      print('خطأ في تذكيرات المياه: $e');
    }
  }

  // تذكيرات التمرين
  Future<void> scheduleExerciseReminders() async {
    try {
      final now = DateTime.now();
      final exerciseTime = now.add(const Duration(hours: 3)); // كل 3 ساعات
      
      await _notificationService.showNotification(
        title: 'وقت التمرين',
        body: 'خصص 10 دقائق للتمرين. الحركة تحسن الإنتاجية!',
      );
    } catch (e) {
      print('خطأ في تذكيرات التمرين: $e');
    }
  }

  // تذكيرات المراجعة
  Future<void> scheduleReviewReminders() async {
    try {
      final now = DateTime.now();
      final reviewTime = now.add(const Duration(hours: 4)); // كل 4 ساعات
      
      await _notificationService.showNotification(
        title: 'مراجعة المهام',
        body: 'راجع مهامك وتأكد من التقدم!',
      );
    } catch (e) {
      print('خطأ في تذكيرات المراجعة: $e');
    }
  }

  // الحصول على اسم الفئة
  String _getCategoryName(TaskCategory category) {
    switch (category) {
      case TaskCategory.work: return 'العمل';
      case TaskCategory.personal: return 'الشخصي';
      case TaskCategory.health: return 'الصحة';
      case TaskCategory.education: return 'التعليم';
      case TaskCategory.family: return 'العائلة';
      case TaskCategory.finance: return 'المال';
      case TaskCategory.shopping: return 'التسوق';
      case TaskCategory.travel: return 'السفر';
      case TaskCategory.entertainment: return 'الترفيه';
    }
  }

  // جدولة جميع التذكيرات
  Future<void> scheduleAllReminders(int userId) async {
    try {
      await scheduleSmartReminders(userId);
      await schedulePatternBasedReminders(userId);
      await schedulePrayerReminders();
      await scheduleSleepReminders();
      await scheduleBreakReminders();
      await scheduleWaterReminders();
      await scheduleExerciseReminders();
      await scheduleReviewReminders();
    } catch (e) {
      print('خطأ في جدولة جميع التذكيرات: $e');
    }
  }
}

