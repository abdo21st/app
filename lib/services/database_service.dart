import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../models/settings.dart';
import 'storage_service.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  static const String _databaseName = 'task_manager.db';
  static const int _databaseVersion = 1;
  final StorageService _storageService = StorageService();

  // الحصول على قاعدة البيانات
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // تهيئة قاعدة البيانات
  Future<Database> _initDatabase() async {
    // تهيئة قاعدة البيانات للويب
    if (kIsWeb) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    String path = join(await getDatabasesPath(), _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  // تكوين قاعدة البيانات
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
    await db.execute('PRAGMA journal_mode = WAL');
    await db.execute('PRAGMA cache_size = 2000');
  }

  // إنشاء الجداول
  Future<void> _onCreate(Database db, int version) async {
    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        profile_image TEXT,
        created_at TEXT NOT NULL,
        last_active_at TEXT,
        total_points INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1,
        streak_days INTEGER DEFAULT 0,
        last_task_completed_at TEXT,
        language TEXT DEFAULT 'ar',
        timezone TEXT DEFAULT 'Asia/Riyadh',
        notifications_enabled INTEGER DEFAULT 1,
        sound_enabled INTEGER DEFAULT 1,
        vibration_enabled INTEGER DEFAULT 1,
        theme TEXT DEFAULT 'system',
        dark_mode INTEGER DEFAULT 0,
        date_format TEXT DEFAULT 'dd/MM/yyyy',
        time_format TEXT DEFAULT '24h',
        auto_backup INTEGER DEFAULT 1,
        analytics_enabled INTEGER DEFAULT 1,
        prayer_times_enabled INTEGER DEFAULT 1,
        latitude REAL DEFAULT 24.7136,
        longitude REAL DEFAULT 46.6753,
        city TEXT DEFAULT 'الرياض',
        country TEXT DEFAULT 'السعودية',
        calculation_method INTEGER DEFAULT 0,
        auto_location INTEGER DEFAULT 1,
        block_scheduling INTEGER DEFAULT 1,
        sleep_enabled INTEGER DEFAULT 1,
        sleep_start_hour INTEGER DEFAULT 22,
        sleep_start_minute INTEGER DEFAULT 0,
        sleep_end_hour INTEGER DEFAULT 7,
        sleep_end_minute INTEGER DEFAULT 0,
        sleep_days TEXT DEFAULT '0,1,2,3,4,5,6',
        sleep_block_scheduling INTEGER DEFAULT 1,
        sleep_allow_urgent INTEGER DEFAULT 0,
        task_reminders INTEGER DEFAULT 1,
        daily_summary INTEGER DEFAULT 1,
        weekly_report INTEGER DEFAULT 1,
        motivational_messages INTEGER DEFAULT 1,
        prayer_reminders INTEGER DEFAULT 1,
        reminder_advance INTEGER DEFAULT 15,
        quiet_hours TEXT DEFAULT '22:00,07:00',
        total_tasks_created INTEGER DEFAULT 0,
        total_tasks_completed INTEGER DEFAULT 0,
        total_tasks_overdue INTEGER DEFAULT 0,
        completion_rate REAL DEFAULT 0.0,
        longest_streak INTEGER DEFAULT 0,
        current_streak INTEGER DEFAULT 0,
        category_stats TEXT,
        time_stats TEXT,
        active_days TEXT
      )
    ''');

    // جدول المهام
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        priority INTEGER DEFAULT 1,
        status INTEGER DEFAULT 0,
        category INTEGER DEFAULT 0,
        points INTEGER DEFAULT 0,
        image_path TEXT,
        voice_note_path TEXT,
        extracted_text TEXT,
        created_at TEXT NOT NULL,
        completed_at TEXT,
        is_recurring INTEGER DEFAULT 0,
        recurrence_type INTEGER,
        recurrence_interval INTEGER,
        tags TEXT,
        location TEXT,
        has_reminder INTEGER DEFAULT 0,
        reminder_time TEXT,
        difficulty INTEGER DEFAULT 1,
        parent_task_id TEXT,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // جدول الإعدادات
    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_version TEXT DEFAULT '1.0.0',
        last_updated TEXT NOT NULL,
        first_launch INTEGER DEFAULT 1,
        onboarding_completed INTEGER DEFAULT 0,
        default_language TEXT DEFAULT 'ar',
        default_theme TEXT DEFAULT 'system',
        analytics_enabled INTEGER DEFAULT 1,
        crash_reporting_enabled INTEGER DEFAULT 1,
        auto_update_enabled INTEGER DEFAULT 1,
        backup_enabled INTEGER DEFAULT 1,
        last_backup_date TEXT,
        backup_location TEXT,
        db_version TEXT DEFAULT '1.0',
        db_auto_vacuum INTEGER DEFAULT 1,
        db_cache_size INTEGER DEFAULT 2000,
        db_foreign_keys INTEGER DEFAULT 1,
        db_journal_mode INTEGER DEFAULT 1,
        db_max_connections INTEGER DEFAULT 1,
        db_read_only INTEGER DEFAULT 0,
        db_timeout INTEGER DEFAULT 30,
        db_wal_mode INTEGER DEFAULT 1,
        ai_enabled INTEGER DEFAULT 1,
        ai_smart_suggestions INTEGER DEFAULT 1,
        ai_pattern_recognition INTEGER DEFAULT 1,
        ai_auto_categorization INTEGER DEFAULT 1,
        ai_smart_scheduling INTEGER DEFAULT 1,
        ai_conflict_detection INTEGER DEFAULT 1,
        ai_nlp INTEGER DEFAULT 1,
        ai_image_analysis INTEGER DEFAULT 1,
        ai_voice_analysis INTEGER DEFAULT 1,
        ai_confidence_threshold REAL DEFAULT 0.7,
        ai_max_suggestions INTEGER DEFAULT 5,
        ai_learning_enabled INTEGER DEFAULT 1,
        ai_privacy_mode INTEGER DEFAULT 0,
        gamification_enabled INTEGER DEFAULT 1,
        points_system INTEGER DEFAULT 1,
        levels_system INTEGER DEFAULT 1,
        badges_system INTEGER DEFAULT 1,
        streaks_system INTEGER DEFAULT 1,
        achievements_system INTEGER DEFAULT 1,
        leaderboards INTEGER DEFAULT 0,
        social_sharing INTEGER DEFAULT 0,
        points_per_task INTEGER DEFAULT 10,
        points_per_day INTEGER DEFAULT 50,
        points_per_week INTEGER DEFAULT 200,
        points_per_month INTEGER DEFAULT 500,
        points_for_streak INTEGER DEFAULT 25,
        points_for_early INTEGER DEFAULT 15,
        points_for_difficulty INTEGER DEFAULT 5,
        sound_effects INTEGER DEFAULT 1,
        visual_effects INTEGER DEFAULT 1,
        celebration_animations INTEGER DEFAULT 1
      )
    ''');

    // جدول الإشعارات
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        is_sent INTEGER DEFAULT 0,
        notification_type INTEGER DEFAULT 0,
        user_id INTEGER,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // جدول الاقتراحات
    await db.execute('''
      CREATE TABLE suggestions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        suggestion_type INTEGER NOT NULL,
        category TEXT,
        priority INTEGER DEFAULT 1,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // جدول الإنجازات
    await db.execute('''
      CREATE TABLE achievements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        icon TEXT,
        points_required INTEGER NOT NULL,
        is_unlocked INTEGER DEFAULT 0,
        unlocked_at TEXT,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // جدول أوقات الصلاة
    await db.execute('''
      CREATE TABLE prayer_times (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        fajr TEXT NOT NULL,
        sunrise TEXT NOT NULL,
        dhuhr TEXT NOT NULL,
        asr TEXT NOT NULL,
        maghrib TEXT NOT NULL,
        isha TEXT NOT NULL,
        city TEXT,
        country TEXT,
        latitude REAL,
        longitude REAL,
        created_at TEXT NOT NULL
      )
    ''');

    // إنشاء الفهارس لتحسين الأداء
    await db.execute('CREATE INDEX idx_tasks_user_id ON tasks(user_id)');
    await db.execute('CREATE INDEX idx_tasks_start_time ON tasks(start_time)');
    await db.execute('CREATE INDEX idx_tasks_status ON tasks(status)');
    await db.execute('CREATE INDEX idx_tasks_category ON tasks(category)');
    await db.execute('CREATE INDEX idx_notifications_scheduled_time ON notifications(scheduled_time)');
    await db.execute('CREATE INDEX idx_prayer_times_date ON prayer_times(date)');
  }

  // ترقية قاعدة البيانات
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // إضافة منطق الترقية هنا عند الحاجة
  }

  // إغلاق قاعدة البيانات
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // ========== عمليات المستخدم ==========

  // إضافة مستخدم جديد
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  // الحصول على مستخدم بالمعرف
  Future<User?> getUserById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // الحصول على جميع المستخدمين
  Future<List<User>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  // تحديث مستخدم
  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // حذف مستخدم
  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ========== عمليات المهام ==========

  // إضافة مهمة جديدة
  Future<int> insertTask(Task task) async {
    if (kIsWeb) {
      final tasks = await _storageService.loadTasks();
      tasks.add(task);
      await _storageService.saveTasks(tasks);
      return tasks.length;
    } else {
      final db = await database;
      return await db.insert('tasks', task.toMap());
    }
  }

  // الحصول على مهمة بالمعرف
  Future<Task?> getTaskById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Task.fromMap(maps.first);
    }
    return null;
  }

  // الحصول على جميع المهام
  Future<List<Task>> getAllTasks() async {
    if (kIsWeb) {
      return await _storageService.loadTasks();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('tasks');
      return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
    }
  }

  // الحصول على مهام المستخدم
  Future<List<Task>> getTasksByUserId(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // الحصول على المهام حسب التاريخ
  Future<List<Task>> getTasksByDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(Duration(days: 1));
    
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'start_time >= ? AND start_time < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // الحصول على المهام حسب الحالة
  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [status.index],
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // الحصول على المهام المتداخلة
  Future<List<Task>> getConflictingTasks(Task task) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'id != ? AND start_time < ? AND end_time > ?',
      whereArgs: [task.id, task.endTime.toIso8601String(), task.startTime.toIso8601String()],
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // تحديث مهمة
  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // حذف مهمة
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ========== عمليات الإعدادات ==========

  // حفظ إعدادات التطبيق
  Future<int> insertAppSettings(AppSettings settings) async {
    final db = await database;
    return await db.insert('app_settings', settings.toMap());
  }

  // الحصول على إعدادات التطبيق
  Future<AppSettings?> getAppSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('app_settings');
    if (maps.isNotEmpty) {
      return AppSettings.fromMap(maps.first);
    }
    return null;
  }

  // تحديث إعدادات التطبيق
  Future<int> updateAppSettings(AppSettings settings) async {
    final db = await database;
    return await db.update(
      'app_settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [1], // افتراض أن هناك إعداد واحد فقط
    );
  }

  // ========== عمليات الإحصائيات ==========

  // الحصول على إحصائيات المستخدم
  Future<Map<String, dynamic>> getUserStats(int userId) async {
    final db = await database;
    
    // إجمالي المهام
    final totalTasks = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE user_id = ?',
      [userId],
    );
    
    // المهام المكتملة
    final completedTasks = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE user_id = ? AND status = ?',
      [userId, TaskStatus.completed.index],
    );
    
    // المهام المتأخرة
    final overdueTasks = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tasks WHERE user_id = ? AND status = ? AND end_time < ?',
      [userId, TaskStatus.pending.index, DateTime.now().toIso8601String()],
    );
    
    // معدل الإنجاز
    final completionRate = (totalTasks.first['count'] as int) > 0 
        ? (completedTasks.first['count'] as int) / (totalTasks.first['count'] as int)
        : 0.0;
    
    return {
      'totalTasks': totalTasks.first['count'],
      'completedTasks': completedTasks.first['count'],
      'overdueTasks': overdueTasks.first['count'],
      'completionRate': completionRate,
    };
  }

  // الحصول على المهام حسب الفئة
  Future<Map<String, int>> getTasksByCategory(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM tasks WHERE user_id = ? GROUP BY category',
      [userId],
    );
    
    Map<String, int> categoryStats = {};
    for (var map in maps) {
      final category = TaskCategory.values[map['category']].name;
      categoryStats[category] = map['count'];
    }
    
    return categoryStats;
  }

  // ========== عمليات البحث والتصفية ==========

  // البحث في المهام
  Future<List<Task>> searchTasks(String query, {int? userId}) async {
    final db = await database;
    String whereClause = 'title LIKE ? OR description LIKE ?';
    List<dynamic> whereArgs = ['%$query%', '%$query%'];
    
    if (userId != null) {
      whereClause += ' AND user_id = ?';
      whereArgs.add(userId);
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // تصفية المهام
  Future<List<Task>> filterTasks({
    int? userId,
    TaskStatus? status,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    List<String> whereConditions = [];
    List<dynamic> whereArgs = [];
    
    if (userId != null) {
      whereConditions.add('user_id = ?');
      whereArgs.add(userId);
    }
    
    if (status != null) {
      whereConditions.add('status = ?');
      whereArgs.add(status.index);
    }
    
    if (category != null) {
      whereConditions.add('category = ?');
      whereArgs.add(category.index);
    }
    
    if (priority != null) {
      whereConditions.add('priority = ?');
      whereArgs.add(priority.index);
    }
    
    if (startDate != null) {
      whereConditions.add('start_time >= ?');
      whereArgs.add(startDate.toIso8601String());
    }
    
    if (endDate != null) {
      whereConditions.add('end_time <= ?');
      whereArgs.add(endDate.toIso8601String());
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: whereConditions.isNotEmpty ? whereConditions.join(' AND ') : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'start_time ASC',
    );
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // ========== عمليات النسخ الاحتياطي ==========

  // تصدير البيانات
  Future<Map<String, dynamic>> exportData() async {
    final db = await database;
    
    final users = await db.query('users');
    final tasks = await db.query('tasks');
    final settings = await db.query('app_settings');
    final notifications = await db.query('notifications');
    final suggestions = await db.query('suggestions');
    final achievements = await db.query('achievements');
    final prayerTimes = await db.query('prayer_times');
    
    return {
      'users': users,
      'tasks': tasks,
      'settings': settings,
      'notifications': notifications,
      'suggestions': suggestions,
      'achievements': achievements,
      'prayer_times': prayerTimes,
      'export_date': DateTime.now().toIso8601String(),
    };
  }

  // استيراد البيانات
  Future<void> importData(Map<String, dynamic> data) async {
    final db = await database;
    
    await db.transaction((txn) async {
      // حذف البيانات الموجودة
      await txn.delete('users');
      await txn.delete('tasks');
      await txn.delete('app_settings');
      await txn.delete('notifications');
      await txn.delete('suggestions');
      await txn.delete('achievements');
      await txn.delete('prayer_times');
      
      // إدراج البيانات الجديدة
      for (var user in data['users']) {
        await txn.insert('users', user);
      }
      
      for (var task in data['tasks']) {
        await txn.insert('tasks', task);
      }
      
      for (var setting in data['settings']) {
        await txn.insert('app_settings', setting);
      }
      
      for (var notification in data['notifications']) {
        await txn.insert('notifications', notification);
      }
      
      for (var suggestion in data['suggestions']) {
        await txn.insert('suggestions', suggestion);
      }
      
      for (var achievement in data['achievements']) {
        await txn.insert('achievements', achievement);
      }
      
      for (var prayerTime in data['prayer_times']) {
        await txn.insert('prayer_times', prayerTime);
      }
    });
  }
}
