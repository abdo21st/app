import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/database_service.dart';
import '../services/ai_service.dart';
import '../services/gamification_service.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final AIService _aiService = AIService();
  final GamificationService _gamificationService = GamificationService();
  final NotificationService _notificationService = NotificationService();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // المهام المكتملة
  List<Task> get completedTasks => _tasks.where((task) => task.status == TaskStatus.completed).toList();

  // المهام المتأخرة
  List<Task> get overdueTasks => _tasks.where((task) => task.isOverdue).toList();

  // المهام المعلقة
  List<Task> get pendingTasks => _tasks.where((task) => task.status == TaskStatus.pending).toList();

  // المهام قيد التنفيذ
  List<Task> get inProgressTasks => _tasks.where((task) => task.status == TaskStatus.inProgress).toList();

  // المهام المعلقة
  List<Task> get cancelledTasks => _tasks.where((task) => task.status == TaskStatus.cancelled).toList();

  // المهام اليومية
  List<Task> getTodayTasks() {
    final today = DateTime.now();
    return _tasks.where((task) {
      final taskDate = DateTime(task.startTime.year, task.startTime.month, task.startTime.day);
      final todayDate = DateTime(today.year, today.month, today.day);
      return taskDate.isAtSameMomentAs(todayDate);
    }).toList();
  }

  // المهام الأسبوعية
  List<Task> getWeekTasks() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    return _tasks.where((task) {
      return task.startTime.isAfter(startOfWeek) && task.startTime.isBefore(endOfWeek);
    }).toList();
  }

  // المهام الشهرية
  List<Task> getMonthTasks() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return _tasks.where((task) {
      return task.startTime.isAfter(startOfMonth) && task.startTime.isBefore(endOfMonth);
    }).toList();
  }

  // المهام حسب اليوم
  List<Task> getTasksForDay(DateTime day) {
    return _tasks.where((task) {
      final taskDate = DateTime(task.startTime.year, task.startTime.month, task.startTime.day);
      final dayDate = DateTime(day.year, day.month, day.day);
      return taskDate.isAtSameMomentAs(dayDate);
    }).toList();
  }

  // المهام حسب النطاق
  List<Task> getTasksForRange(DateTime start, DateTime end) {
    return _tasks.where((task) {
      return task.startTime.isAfter(start) && task.startTime.isBefore(end);
    }).toList();
  }

  // المهام حسب الفئة
  List<Task> getTasksByCategory(TaskCategory category) {
    return _tasks.where((task) => task.category == category).toList();
  }

  // المهام حسب الأولوية
  List<Task> getTasksByPriority(TaskPriority priority) {
    return _tasks.where((task) => task.priority == priority).toList();
  }

  // المهام حسب الحالة
  List<Task> getTasksByStatus(TaskStatus status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  // تحميل المهام
  Future<void> loadTasks() async {
    _setLoading(true);
    try {
      _tasks = await _databaseService.getAllTasks();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // إضافة مهمة جديدة
  Future<void> addTask(Task task) async {
    try {
      // التحقق من التداخلات
      final conflicts = await _databaseService.getConflictingTasks(task);
      if (conflicts.isNotEmpty) {
        throw Exception('هناك تداخل مع مهام أخرى في نفس الوقت');
      }

      // إضافة المهمة
      final taskId = await _databaseService.insertTask(task);
      final newTask = task.copyWith(id: taskId);
      _tasks.add(newTask);

      // جدولة الإشعارات
      await _notificationService.scheduleTaskNotification(newTask, await _getCurrentUser());

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // تحديث مهمة
  Future<void> updateTask(Task task) async {
    try {
      await _databaseService.updateTask(task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
      }

      // تحديث الإشعارات
      await _notificationService.cancelTaskNotification(task.id!);
      await _notificationService.scheduleTaskNotification(task, await _getCurrentUser());

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // حذف مهمة
  Future<void> deleteTask(Task task) async {
    try {
      await _databaseService.deleteTask(task.id!);
      _tasks.removeWhere((t) => t.id == task.id);

      // إلغاء الإشعارات
      await _notificationService.cancelTaskNotification(task.id!);

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // إكمال مهمة
  Future<void> completeTask(Task task) async {
    try {
      final completedTask = task.copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.now(),
      );

      await updateTask(completedTask);

      // حساب النقاط
      final user = await _getCurrentUser();
      if (user != null) {
        final points = _gamificationService.calculateTaskPoints(completedTask, user);
        // TODO: تحديث نقاط المستخدم
      }

      // إشعار الإنجاز
      await _notificationService.showTaskCompletedNotification(completedTask);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // إلغاء مهمة
  Future<void> cancelTask(Task task) async {
    try {
      final cancelledTask = task.copyWith(
        status: TaskStatus.cancelled,
      );

      await updateTask(cancelledTask);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // بدء مهمة
  Future<void> startTask(Task task) async {
    try {
      final inProgressTask = task.copyWith(
        status: TaskStatus.inProgress,
      );

      await updateTask(inProgressTask);
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // البحث في المهام
  Future<List<Task>> searchTasks(String query) async {
    try {
      return await _databaseService.searchTasks(query);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // تصفية المهام
  Future<List<Task>> filterTasks({
    TaskStatus? status,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      return await _databaseService.filterTasks(
        status: status,
        category: category,
        priority: priority,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // تحليل المهمة باستخدام الذكاء الاصطناعي
  Future<Task> analyzeTaskWithAI(String text) async {
    try {
      final taskInfo = await _aiService.extractTaskInfo(text);
      
      return Task(
        title: taskInfo.title,
        description: taskInfo.description,
        startTime: taskInfo.startTime ?? DateTime.now().add(const Duration(hours: 1)),
        endTime: taskInfo.endTime ?? DateTime.now().add(const Duration(hours: 2)),
        priority: taskInfo.priority,
        category: taskInfo.category,
        difficulty: taskInfo.difficulty,
        tags: taskInfo.tags,
        location: taskInfo.location,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // الحصول على المهام المتداخلة
  Future<List<Task>> getConflictingTasks(Task task) async {
    try {
      return await _databaseService.getConflictingTasks(task);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  // الحصول على إحصائيات المهام
  Future<Map<String, dynamic>> getTaskStats() async {
    try {
      return await _databaseService.getUserStats(1); // TODO: استخدام معرف المستخدم الحقيقي
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // الحصول على المهام حسب الفئة
  Future<Map<String, int>> getTasksByCategoryStats() async {
    try {
      return await _databaseService.getTasksByCategory(1); // TODO: استخدام معرف المستخدم الحقيقي
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // تصدير البيانات
  Future<Map<String, dynamic>> exportData() async {
    try {
      return await _databaseService.exportData();
    } catch (e) {
      _error = e.toString();
      return {};
    }
  }

  // استيراد البيانات
  Future<void> importData(Map<String, dynamic> data) async {
    try {
      await _databaseService.importData(data);
      await loadTasks();
    } catch (e) {
      _error = e.toString();
      rethrow;
    }
  }

  // مساعدة المستخدم
  Future<void> helpUserWithTask(Task task, String reason) async {
    try {
      final analysis = await _aiService.analyzeTaskFailure(task, reason);
      // TODO: عرض التحليل للمستخدم
    } catch (e) {
      _error = e.toString();
    }
  }

  // الحصول على المستخدم الحالي
  Future<dynamic> _getCurrentUser() async {
    // TODO: الحصول على المستخدم الحالي من UserProvider
    return null;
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

