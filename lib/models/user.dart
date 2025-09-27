class User {
  final int? id;
  final String name;
  final String email;
  final String? profileImage;
  final DateTime createdAt;
  final DateTime? lastActiveAt;
  final int totalPoints;
  final int level;
  final int streakDays;
  final DateTime? lastTaskCompletedAt;
  final UserPreferences preferences;
  final UserStats stats;

  User({
    this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.createdAt,
    this.lastActiveAt,
    this.totalPoints = 0,
    this.level = 1,
    this.streakDays = 0,
    this.lastTaskCompletedAt,
    required this.preferences,
    required this.stats,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      profileImage: map['profile_image'],
      createdAt: DateTime.parse(map['created_at']),
      lastActiveAt: map['last_active_at'] != null 
          ? DateTime.parse(map['last_active_at']) 
          : null,
      totalPoints: map['total_points'] ?? 0,
      level: map['level'] ?? 1,
      streakDays: map['streak_days'] ?? 0,
      lastTaskCompletedAt: map['last_task_completed_at'] != null 
          ? DateTime.parse(map['last_task_completed_at']) 
          : null,
      preferences: UserPreferences.fromMap(map),
      stats: UserStats.fromMap(map),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profile_image': profileImage,
      'created_at': createdAt.toIso8601String(),
      'last_active_at': lastActiveAt?.toIso8601String(),
      'total_points': totalPoints,
      'level': level,
      'streak_days': streakDays,
      'last_task_completed_at': lastTaskCompletedAt?.toIso8601String(),
      ...preferences.toMap(),
      ...stats.toMap(),
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? profileImage,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    int? totalPoints,
    int? level,
    int? streakDays,
    DateTime? lastTaskCompletedAt,
    UserPreferences? preferences,
    UserStats? stats,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      totalPoints: totalPoints ?? this.totalPoints,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      lastTaskCompletedAt: lastTaskCompletedAt ?? this.lastTaskCompletedAt,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
    );
  }

  // حساب النقاط المطلوبة للوصول للمستوى التالي
  int get pointsToNextLevel {
    return (level * 1000) - totalPoints;
  }

  // التحقق من إمكانية رفع المستوى
  bool get canLevelUp {
    return totalPoints >= level * 1000;
  }
}

// تفضيلات المستخدم
class UserPreferences {
  final String language;
  final String timezone;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String theme;
  final bool darkMode;
  final String dateFormat;
  final String timeFormat;
  final bool autoBackup;
  final bool analyticsEnabled;
  final PrayerTimesSettings prayerTimes;
  final SleepSettings sleepSettings;
  final NotificationSettings notificationSettings;
  final GamificationSettings gamificationSettings;

  UserPreferences({
    this.language = 'ar',
    this.timezone = 'Asia/Riyadh',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.theme = 'system',
    this.darkMode = false,
    this.dateFormat = 'dd/MM/yyyy',
    this.timeFormat = '24h',
    this.autoBackup = true,
    this.analyticsEnabled = true,
    required this.prayerTimes,
    required this.sleepSettings,
    required this.notificationSettings,
    required this.gamificationSettings,
  });

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      language: map['language'] ?? 'ar',
      timezone: map['timezone'] ?? 'Asia/Riyadh',
      notificationsEnabled: map['notifications_enabled'] == 1,
      soundEnabled: map['sound_enabled'] == 1,
      vibrationEnabled: map['vibration_enabled'] == 1,
      theme: map['theme'] ?? 'system',
      darkMode: map['dark_mode'] == 1,
      dateFormat: map['date_format'] ?? 'dd/MM/yyyy',
      timeFormat: map['time_format'] ?? '24h',
      autoBackup: map['auto_backup'] == 1,
      analyticsEnabled: map['analytics_enabled'] == 1,
      prayerTimes: PrayerTimesSettings.fromMap(map),
      sleepSettings: SleepSettings.fromMap(map),
      notificationSettings: NotificationSettings.fromMap(map),
      gamificationSettings: GamificationSettings.fromMap(map),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'language': language,
      'timezone': timezone,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'sound_enabled': soundEnabled ? 1 : 0,
      'vibration_enabled': vibrationEnabled ? 1 : 0,
      'theme': theme,
      'dark_mode': darkMode ? 1 : 0,
      'date_format': dateFormat,
      'time_format': timeFormat,
      'auto_backup': autoBackup ? 1 : 0,
      'analytics_enabled': analyticsEnabled ? 1 : 0,
      ...prayerTimes.toMap(),
      ...sleepSettings.toMap(),
      ...notificationSettings.toMap(),
      ...gamificationSettings.toMap(),
    };
  }

  // نسخ التفضيلات مع تعديل بعض الخصائص
  UserPreferences copyWith({
    String? language,
    String? timezone,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? theme,
    bool? darkMode,
    String? dateFormat,
    String? timeFormat,
    bool? autoBackup,
    bool? analyticsEnabled,
    PrayerTimesSettings? prayerTimes,
    SleepSettings? sleepSettings,
    NotificationSettings? notificationSettings,
    GamificationSettings? gamificationSettings,
  }) {
    return UserPreferences(
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      theme: theme ?? this.theme,
      darkMode: darkMode ?? this.darkMode,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      autoBackup: autoBackup ?? this.autoBackup,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      prayerTimes: prayerTimes ?? this.prayerTimes,
      sleepSettings: sleepSettings ?? this.sleepSettings,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      gamificationSettings: gamificationSettings ?? this.gamificationSettings,
    );
  }
}

// إعدادات أوقات الصلاة
class PrayerTimesSettings {
  final bool enabled;
  final double latitude;
  final double longitude;
  final String city;
  final String country;
  final int calculationMethod;
  final bool autoLocation;
  final bool blockScheduling;

  PrayerTimesSettings({
    this.enabled = true,
    this.latitude = 24.7136,
    this.longitude = 46.6753,
    this.city = 'الرياض',
    this.country = 'السعودية',
    this.calculationMethod = 0,
    this.autoLocation = true,
    this.blockScheduling = true,
  });

  factory PrayerTimesSettings.fromMap(Map<String, dynamic> map) {
    return PrayerTimesSettings(
      enabled: map['prayer_times_enabled'] == 1,
      latitude: map['latitude']?.toDouble() ?? 24.7136,
      longitude: map['longitude']?.toDouble() ?? 46.6753,
      city: map['city'] ?? 'الرياض',
      country: map['country'] ?? 'السعودية',
      calculationMethod: map['calculation_method'] ?? 0,
      autoLocation: map['auto_location'] == 1,
      blockScheduling: map['block_scheduling'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'prayer_times_enabled': enabled ? 1 : 0,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'country': country,
      'calculation_method': calculationMethod,
      'auto_location': autoLocation ? 1 : 0,
      'block_scheduling': blockScheduling ? 1 : 0,
    };
  }

  // نسخ إعدادات أوقات الصلاة مع تعديل بعض الخصائص
  PrayerTimesSettings copyWith({
    bool? enabled,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    int? calculationMethod,
    bool? autoLocation,
    bool? blockScheduling,
  }) {
    return PrayerTimesSettings(
      enabled: enabled ?? this.enabled,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      country: country ?? this.country,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      autoLocation: autoLocation ?? this.autoLocation,
      blockScheduling: blockScheduling ?? this.blockScheduling,
    );
  }
}

// إعدادات النوم
class SleepSettings {
  final bool enabled;
  final TimeOfDay sleepStart;
  final TimeOfDay sleepEnd;
  final List<int> sleepDays; // أيام الأسبوع (0-6)
  final bool blockScheduling;
  final bool allowUrgentTasks;

  SleepSettings({
    this.enabled = true,
    required this.sleepStart,
    required this.sleepEnd,
    this.sleepDays = const [0, 1, 2, 3, 4, 5, 6], // كل الأيام
    this.blockScheduling = true,
    this.allowUrgentTasks = false,
  });

  factory SleepSettings.fromMap(Map<String, dynamic> map) {
    return SleepSettings(
      enabled: map['sleep_enabled'] == 1,
      sleepStart: TimeOfDay.fromMap(map, 'sleep_start'),
      sleepEnd: TimeOfDay.fromMap(map, 'sleep_end'),
      sleepDays: map['sleep_days'] != null 
          ? (map['sleep_days'] as String).split(',').map(int.parse).toList()
          : [0, 1, 2, 3, 4, 5, 6],
      blockScheduling: map['sleep_block_scheduling'] == 1,
      allowUrgentTasks: map['sleep_allow_urgent'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sleep_enabled': enabled ? 1 : 0,
      'sleep_start_hour': sleepStart.hour,
      'sleep_start_minute': sleepStart.minute,
      'sleep_end_hour': sleepEnd.hour,
      'sleep_end_minute': sleepEnd.minute,
      'sleep_days': sleepDays.join(','),
      'sleep_block_scheduling': blockScheduling ? 1 : 0,
      'sleep_allow_urgent': allowUrgentTasks ? 1 : 0,
    };
  }
}

// إعدادات الإشعارات
class NotificationSettings {
  final bool taskReminders;
  final bool dailySummary;
  final bool weeklyReport;
  final bool motivationalMessages;
  final bool prayerTimeReminders;
  final int reminderAdvanceMinutes;
  final List<String> quietHours; // مثل ["22:00", "07:00"]

  NotificationSettings({
    this.taskReminders = true,
    this.dailySummary = true,
    this.weeklyReport = true,
    this.motivationalMessages = true,
    this.prayerTimeReminders = true,
    this.reminderAdvanceMinutes = 15,
    this.quietHours = const ["22:00", "07:00"],
  });

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      taskReminders: map['task_reminders'] == 1,
      dailySummary: map['daily_summary'] == 1,
      weeklyReport: map['weekly_report'] == 1,
      motivationalMessages: map['motivational_messages'] == 1,
      prayerTimeReminders: map['prayer_reminders'] == 1,
      reminderAdvanceMinutes: map['reminder_advance'] ?? 15,
      quietHours: map['quiet_hours'] != null 
          ? (map['quiet_hours'] as String).split(',')
          : ["22:00", "07:00"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'task_reminders': taskReminders ? 1 : 0,
      'daily_summary': dailySummary ? 1 : 0,
      'weekly_report': weeklyReport ? 1 : 0,
      'motivational_messages': motivationalMessages ? 1 : 0,
      'prayer_reminders': prayerTimeReminders ? 1 : 0,
      'reminder_advance': reminderAdvanceMinutes,
      'quiet_hours': quietHours.join(','),
    };
  }
}

// إحصائيات المستخدم
class UserStats {
  final int totalTasksCreated;
  final int totalTasksCompleted;
  final int totalTasksOverdue;
  final double completionRate;
  final int longestStreak;
  final int currentStreak;
  final Map<String, int> categoryStats;
  final Map<String, int> timeStats; // إحصائيات حسب الوقت
  final List<DateTime> activeDays;

  UserStats({
    this.totalTasksCreated = 0,
    this.totalTasksCompleted = 0,
    this.totalTasksOverdue = 0,
    this.completionRate = 0.0,
    this.longestStreak = 0,
    this.currentStreak = 0,
    this.categoryStats = const {},
    this.timeStats = const {},
    this.activeDays = const [],
  });

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      totalTasksCreated: map['total_tasks_created'] ?? 0,
      totalTasksCompleted: map['total_tasks_completed'] ?? 0,
      totalTasksOverdue: map['total_tasks_overdue'] ?? 0,
      completionRate: map['completion_rate']?.toDouble() ?? 0.0,
      longestStreak: map['longest_streak'] ?? 0,
      currentStreak: map['current_streak'] ?? 0,
      categoryStats: map['category_stats'] != null 
          ? Map<String, int>.from(map['category_stats'])
          : {},
      timeStats: map['time_stats'] != null 
          ? Map<String, int>.from(map['time_stats'])
          : {},
      activeDays: map['active_days'] != null 
          ? (map['active_days'] as String)
              .split(',')
              .map((e) => DateTime.parse(e))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'total_tasks_created': totalTasksCreated,
      'total_tasks_completed': totalTasksCompleted,
      'total_tasks_overdue': totalTasksOverdue,
      'completion_rate': completionRate,
      'longest_streak': longestStreak,
      'current_streak': currentStreak,
      'category_stats': categoryStats,
      'time_stats': timeStats,
      'active_days': activeDays.map((e) => e.toIso8601String()).join(','),
    };
  }
}

// فئة الوقت
class TimeOfDay {
  final int hour;
  final int minute;

  TimeOfDay({required this.hour, required this.minute});

  factory TimeOfDay.fromMap(Map<String, dynamic> map, String prefix) {
    return TimeOfDay(
      hour: map['${prefix}_hour'] ?? 0,
      minute: map['${prefix}_minute'] ?? 0,
    );
  }

  DateTime toDateTime(DateTime date) {
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  @override
  String toString() {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

// إعدادات النظام التحفيزي
class GamificationSettings {
  final bool pointsSystem;
  final bool levelsSystem;
  final bool achievementsSystem;
  final bool streaksSystem;
  final int pointsPerTask;
  final int pointsForEarlyCompletion;
  final int pointsForDifficulty;
  final int pointsPerDay;
  final int pointsPerWeek;
  final int pointsPerMonth;
  final int pointsForStreak;

  GamificationSettings({
    this.pointsSystem = true,
    this.levelsSystem = true,
    this.achievementsSystem = true,
    this.streaksSystem = true,
    this.pointsPerTask = 10,
    this.pointsForEarlyCompletion = 5,
    this.pointsForDifficulty = 3,
    this.pointsPerDay = 20,
    this.pointsPerWeek = 50,
    this.pointsPerMonth = 100,
    this.pointsForStreak = 2,
  });

  factory GamificationSettings.fromMap(Map<String, dynamic> map) {
    return GamificationSettings(
      pointsSystem: map['points_system'] == 1,
      levelsSystem: map['levels_system'] == 1,
      achievementsSystem: map['achievements_system'] == 1,
      streaksSystem: map['streaks_system'] == 1,
      pointsPerTask: map['points_per_task'] ?? 10,
      pointsForEarlyCompletion: map['points_for_early_completion'] ?? 5,
      pointsForDifficulty: map['points_for_difficulty'] ?? 3,
      pointsPerDay: map['points_per_day'] ?? 20,
      pointsPerWeek: map['points_per_week'] ?? 50,
      pointsPerMonth: map['points_per_month'] ?? 100,
      pointsForStreak: map['points_for_streak'] ?? 2,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'points_system': pointsSystem ? 1 : 0,
      'levels_system': levelsSystem ? 1 : 0,
      'achievements_system': achievementsSystem ? 1 : 0,
      'streaks_system': streaksSystem ? 1 : 0,
      'points_per_task': pointsPerTask,
      'points_for_early_completion': pointsForEarlyCompletion,
      'points_for_difficulty': pointsForDifficulty,
      'points_per_day': pointsPerDay,
      'points_per_week': pointsPerWeek,
      'points_per_month': pointsPerMonth,
      'points_for_streak': pointsForStreak,
    };
  }
}
