import 'package:flutter/foundation.dart';
import '../models/task.dart';
import 'storage_service.dart';
import 'web_ai_service.dart';

class AdvancedTaskService {
  static final AdvancedTaskService _instance = AdvancedTaskService._internal();
  factory AdvancedTaskService() => _instance;
  AdvancedTaskService._internal();

  final StorageService _storageService = StorageService();
  final WebAIService _aiService = WebAIService();

  // إنشاء مهمة ذكية من النص
  Future<Task> createSmartTask(String text, {int? userId}) async {
    try {
      // تحليل النص باستخدام الذكاء الاصطناعي
      final analysis = _aiService.analyzeText(text);
      
      // إنشاء المهمة
      final task = Task(
        title: analysis['title'] ?? text,
        description: analysis['description'] ?? '',
        startTime: analysis['dateTime']?['date'] ?? DateTime.now(),
        endTime: (analysis['dateTime']?['date'] ?? DateTime.now()).add(const Duration(hours: 1)),
        priority: analysis['priority'] ?? TaskPriority.medium,
        category: analysis['category'] ?? TaskCategory.personal,
        difficulty: analysis['difficulty'] ?? 2,
        userId: userId ?? 1,
        status: TaskStatus.pending,
        points: 0,
        createdAt: DateTime.now(),
      );

      return task;
    } catch (e) {
      throw Exception('خطأ في إنشاء المهمة الذكية: $e');
    }
  }

  // تقسيم المهمة إلى مهام فرعية
  Future<List<Task>> breakDownTask(Task mainTask) async {
    try {
      final title = mainTask.title.toLowerCase();
      
      // تقسيم بناءً على نوع المهمة
      if (title.contains('دراسة') || title.contains('تعلم')) {
        return _createStudySubtasks(mainTask);
      } else if (title.contains('عمل') || title.contains('مشروع')) {
        return _createWorkSubtasks(mainTask);
      } else if (title.contains('رياضة') || title.contains('تمرين')) {
        return _createExerciseSubtasks(mainTask);
      } else {
        return _createGenericSubtasks(mainTask);
      }
    } catch (e) {
      throw Exception('خطأ في تقسيم المهمة: $e');
    }
  }

  // إنشاء مهام فرعية للدراسة
  List<Task> _createStudySubtasks(Task mainTask) {
    return [
      Task(
        title: 'إعداد المواد الدراسية',
        description: 'جمع الكتب والمواد المطلوبة',
        startTime: mainTask.startTime,
        endTime: mainTask.startTime.add(const Duration(minutes: 30)),
        priority: TaskPriority.high,
        category: TaskCategory.education,
        difficulty: 1,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 5,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'القراءة والفهم',
        description: 'قراءة المحتوى وفهم المفاهيم الأساسية',
        startTime: mainTask.startTime.add(const Duration(minutes: 30)),
        endTime: mainTask.startTime.add(const Duration(hours: 2)),
        priority: TaskPriority.high,
        category: TaskCategory.education,
        difficulty: 3,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 10,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'التطبيق والمراجعة',
        description: 'حل التمارين ومراجعة المحتوى',
        startTime: mainTask.startTime.add(const Duration(hours: 2)),
        endTime: mainTask.endTime,
        priority: TaskPriority.medium,
        category: TaskCategory.education,
        difficulty: 4,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 15,
        createdAt: DateTime.now(),
      ),
    ];
  }

  // إنشاء مهام فرعية للعمل
  List<Task> _createWorkSubtasks(Task mainTask) {
    return [
      Task(
        title: 'التخطيط والتحضير',
        description: 'تحديد الأهداف والموارد المطلوبة',
        startTime: mainTask.startTime,
        endTime: mainTask.startTime.add(const Duration(minutes: 45)),
        priority: TaskPriority.high,
        category: TaskCategory.work,
        difficulty: 2,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 8,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'التنفيذ',
        description: 'تنفيذ المهمة الرئيسية',
        startTime: mainTask.startTime.add(const Duration(minutes: 45)),
        endTime: mainTask.endTime.subtract(const Duration(minutes: 30)),
        priority: TaskPriority.high,
        category: TaskCategory.work,
        difficulty: 4,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 20,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'المراجعة والتسليم',
        description: 'مراجعة العمل وإعداده للتسليم',
        startTime: mainTask.endTime.subtract(const Duration(minutes: 30)),
        endTime: mainTask.endTime,
        priority: TaskPriority.medium,
        category: TaskCategory.work,
        difficulty: 2,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 10,
        createdAt: DateTime.now(),
      ),
    ];
  }

  // إنشاء مهام فرعية للرياضة
  List<Task> _createExerciseSubtasks(Task mainTask) {
    return [
      Task(
        title: 'الإحماء',
        description: 'تمارين الإحماء والتحضير',
        startTime: mainTask.startTime,
        endTime: mainTask.startTime.add(const Duration(minutes: 15)),
        priority: TaskPriority.high,
        category: TaskCategory.health,
        difficulty: 1,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 5,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'التمرين الرئيسي',
        description: 'التمرين الأساسي',
        startTime: mainTask.startTime.add(const Duration(minutes: 15)),
        endTime: mainTask.endTime.subtract(const Duration(minutes: 10)),
        priority: TaskPriority.high,
        category: TaskCategory.health,
        difficulty: 3,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 15,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'التبريد',
        description: 'تمارين التبريد والاسترخاء',
        startTime: mainTask.endTime.subtract(const Duration(minutes: 10)),
        endTime: mainTask.endTime,
        priority: TaskPriority.medium,
        category: TaskCategory.health,
        difficulty: 1,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 5,
        createdAt: DateTime.now(),
      ),
    ];
  }

  // إنشاء مهام فرعية عامة
  List<Task> _createGenericSubtasks(Task mainTask) {
    return [
      Task(
        title: 'التحضير',
        description: 'إعداد كل ما يلزم للمهمة',
        startTime: mainTask.startTime,
        endTime: mainTask.startTime.add(const Duration(minutes: 30)),
        priority: TaskPriority.medium,
        category: mainTask.category,
        difficulty: 2,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 5,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'التنفيذ',
        description: 'تنفيذ المهمة الرئيسية',
        startTime: mainTask.startTime.add(const Duration(minutes: 30)),
        endTime: mainTask.endTime.subtract(const Duration(minutes: 15)),
        priority: TaskPriority.high,
        category: mainTask.category,
        difficulty: mainTask.difficulty,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 15,
        createdAt: DateTime.now(),
      ),
      Task(
        title: 'الإنهاء',
        description: 'إنهاء المهمة ومراجعتها',
        startTime: mainTask.endTime.subtract(const Duration(minutes: 15)),
        endTime: mainTask.endTime,
        priority: TaskPriority.medium,
        category: mainTask.category,
        difficulty: 1,
        userId: mainTask.userId,
        parentTaskId: mainTask.id?.toString(),
        status: TaskStatus.pending,
        points: 5,
        createdAt: DateTime.now(),
      ),
    ];
  }

  // جدولة المهام تلقائياً
  Future<List<Task>> autoScheduleTasks(List<Task> tasks, {DateTime? startDate}) async {
    try {
      final scheduledTasks = <Task>[];
      final baseDate = startDate ?? DateTime.now();
      var currentTime = DateTime(baseDate.year, baseDate.month, baseDate.day, 9, 0); // بداية من 9 صباحاً
      
      // ترتيب المهام حسب الأولوية والصعوبة
      tasks.sort((a, b) {
        final priorityOrder = {TaskPriority.high: 3, TaskPriority.medium: 2, TaskPriority.low: 1};
        final aPriority = priorityOrder[a.priority] ?? 0;
        final bPriority = priorityOrder[b.priority] ?? 0;
        
        if (aPriority != bPriority) {
          return bPriority.compareTo(aPriority);
        }
        return b.difficulty.compareTo(a.difficulty);
      });
      
      for (final task in tasks) {
        // حساب مدة المهمة
        final duration = _calculateTaskDuration(task);
        
        // تجنب الجدولة في أوقات الصلاة والنوم
        currentTime = _adjustForPrayerTimes(currentTime);
        currentTime = _adjustForSleepTimes(currentTime);
        
        // إنشاء المهمة المجدولة
        final scheduledTask = task.copyWith(
          startTime: currentTime,
          endTime: currentTime.add(duration),
        );
        
        scheduledTasks.add(scheduledTask);
        
        // الانتقال للوقت التالي مع استراحة
        currentTime = currentTime.add(duration).add(const Duration(minutes: 15));
        
        // إذا تجاوزنا 6 مساءً، ننتقل لليوم التالي
        if (currentTime.hour >= 18) {
          currentTime = DateTime(currentTime.year, currentTime.month, currentTime.day + 1, 9, 0);
        }
      }
      
      return scheduledTasks;
    } catch (e) {
      throw Exception('خطأ في الجدولة التلقائية: $e');
    }
  }

  // حساب مدة المهمة
  Duration _calculateTaskDuration(Task task) {
    final baseDuration = const Duration(hours: 1);
    final difficultyMultiplier = task.difficulty / 5.0;
    final priorityMultiplier = task.priority == TaskPriority.high ? 1.5 : 
                              task.priority == TaskPriority.medium ? 1.0 : 0.7;
    
    final totalMinutes = (baseDuration.inMinutes * difficultyMultiplier * priorityMultiplier).round();
    return Duration(minutes: totalMinutes);
  }

  // تجنب أوقات الصلاة
  DateTime _adjustForPrayerTimes(DateTime time) {
    // هذا مؤقت - سيتم تطويره لاحقاً
    return time;
  }

  // تجنب أوقات النوم
  DateTime _adjustForSleepTimes(DateTime time) {
    if (time.hour >= 23 || time.hour < 7) {
      return DateTime(time.year, time.month, time.day, 7, 0);
    }
    return time;
  }

  // تحليل أنماط المستخدم
  Future<Map<String, dynamic>> analyzeUserPatterns(int userId) async {
    try {
      final tasks = await _storageService.loadTasks();
      final userTasks = tasks.where((task) => task.userId == userId).toList();
      
      if (userTasks.isEmpty) {
        return {};
      }
      
      // تحليل الفئات المفضلة
      final categoryCount = <TaskCategory, int>{};
      for (final task in userTasks) {
        categoryCount[task.category] = (categoryCount[task.category] ?? 0) + 1;
      }
      
      // تحليل الأوقات المفضلة
      final hourCount = <int, int>{};
      for (final task in userTasks) {
        final hour = task.startTime.hour;
        hourCount[hour] = (hourCount[hour] ?? 0) + 1;
      }
      
      // تحليل معدل الإنجاز
      final completedTasks = userTasks.where((task) => task.status == TaskStatus.completed).length;
      final completionRate = completedTasks / userTasks.length;
      
      // تحليل الصعوبة المفضلة
      final difficultyCount = <int, int>{};
      for (final task in userTasks) {
        difficultyCount[task.difficulty] = (difficultyCount[task.difficulty] ?? 0) + 1;
      }
      
      return {
        'totalTasks': userTasks.length,
        'completedTasks': completedTasks,
        'completionRate': completionRate,
        'favoriteCategory': categoryCount.entries.isNotEmpty ? 
            categoryCount.entries.reduce((a, b) => a.value > b.value ? a : b).key : null,
        'favoriteHour': hourCount.entries.isNotEmpty ? 
            hourCount.entries.reduce((a, b) => a.value > b.value ? a : b).key : null,
        'preferredDifficulty': difficultyCount.entries.isNotEmpty ? 
            difficultyCount.entries.reduce((a, b) => a.value > b.value ? a : b).key : null,
        'categoryDistribution': categoryCount,
        'hourDistribution': hourCount,
        'difficultyDistribution': difficultyCount,
      };
    } catch (e) {
      throw Exception('خطأ في تحليل أنماط المستخدم: $e');
    }
  }

  // اقتراح مهام ذكية
  Future<List<Task>> suggestSmartTasks(int userId) async {
    try {
      final patterns = await analyzeUserPatterns(userId);
      final suggestions = <Task>[];
      
      // اقتراح بناءً على الفئة المفضلة
      final favoriteCategory = patterns['favoriteCategory'] as TaskCategory?;
      if (favoriteCategory != null) {
        suggestions.add(_createSuggestedTask(
          'مهمة ${_getCategoryName(favoriteCategory)} جديدة',
          'مهمة مقترحة بناءً على اهتماماتك',
          favoriteCategory,
          userId,
        ));
      }
      
      // اقتراح بناءً على الوقت المفضل
      final favoriteHour = patterns['favoriteHour'] as int?;
      if (favoriteHour != null) {
        final now = DateTime.now();
        final suggestedTime = DateTime(now.year, now.month, now.day, favoriteHour, 0);
        suggestions.add(_createSuggestedTask(
          'مهمة في وقتك المفضل',
          'مهمة مجدولة في الوقت الذي تفضل العمل فيه',
          TaskCategory.personal,
          userId,
          suggestedTime,
        ));
      }
      
      // اقتراح مهام متنوعة
      final categories = TaskCategory.values;
      for (final category in categories.take(3)) {
        if (category != favoriteCategory) {
          suggestions.add(_createSuggestedTask(
            'تنويع في ${_getCategoryName(category)}',
            'جرب شيئاً جديداً في ${_getCategoryName(category)}',
            category,
            userId,
          ));
        }
      }
      
      return suggestions;
    } catch (e) {
      throw Exception('خطأ في اقتراح المهام الذكية: $e');
    }
  }

  // إنشاء مهمة مقترحة
  Task _createSuggestedTask(String title, String description, TaskCategory category, int userId, [DateTime? startTime]) {
    return Task(
      title: title,
      description: description,
      startTime: startTime ?? DateTime.now().add(const Duration(hours: 1)),
      endTime: (startTime ?? DateTime.now().add(const Duration(hours: 1))).add(const Duration(hours: 1)),
      priority: TaskPriority.medium,
      category: category,
      difficulty: 2,
      userId: userId,
      status: TaskStatus.pending,
      points: 0,
      createdAt: DateTime.now(),
    );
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
      case TaskCategory.general: return 'عام';
    }
  }
}
