class AppSettings {
  final String appVersion;
  final DateTime lastUpdated;
  final bool firstLaunch;
  final bool onboardingCompleted;
  final String defaultLanguage;
  final String defaultTheme;
  final bool analyticsEnabled;
  final bool crashReportingEnabled;
  final bool autoUpdateEnabled;
  final bool backupEnabled;
  final DateTime? lastBackupDate;
  final String? backupLocation;
  final DatabaseSettings databaseSettings;
  final AISettings aiSettings;
  final GamificationSettings gamificationSettings;

  AppSettings({
    this.appVersion = '1.0.0',
    required this.lastUpdated,
    this.firstLaunch = true,
    this.onboardingCompleted = false,
    this.defaultLanguage = 'ar',
    this.defaultTheme = 'system',
    this.analyticsEnabled = true,
    this.crashReportingEnabled = true,
    this.autoUpdateEnabled = true,
    this.backupEnabled = true,
    this.lastBackupDate,
    this.backupLocation,
    required this.databaseSettings,
    required this.aiSettings,
    required this.gamificationSettings,
  });

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      appVersion: map['app_version'] ?? '1.0.0',
      lastUpdated: DateTime.parse(map['last_updated']),
      firstLaunch: map['first_launch'] == 1,
      onboardingCompleted: map['onboarding_completed'] == 1,
      defaultLanguage: map['default_language'] ?? 'ar',
      defaultTheme: map['default_theme'] ?? 'system',
      analyticsEnabled: map['analytics_enabled'] == 1,
      crashReportingEnabled: map['crash_reporting_enabled'] == 1,
      autoUpdateEnabled: map['auto_update_enabled'] == 1,
      backupEnabled: map['backup_enabled'] == 1,
      lastBackupDate: map['last_backup_date'] != null 
          ? DateTime.parse(map['last_backup_date']) 
          : null,
      backupLocation: map['backup_location'],
      databaseSettings: DatabaseSettings.fromMap(map),
      aiSettings: AISettings.fromMap(map),
      gamificationSettings: GamificationSettings.fromMap(map),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'app_version': appVersion,
      'last_updated': lastUpdated.toIso8601String(),
      'first_launch': firstLaunch ? 1 : 0,
      'onboarding_completed': onboardingCompleted ? 1 : 0,
      'default_language': defaultLanguage,
      'default_theme': defaultTheme,
      'analytics_enabled': analyticsEnabled ? 1 : 0,
      'crash_reporting_enabled': crashReportingEnabled ? 1 : 0,
      'auto_update_enabled': autoUpdateEnabled ? 1 : 0,
      'backup_enabled': backupEnabled ? 1 : 0,
      'last_backup_date': lastBackupDate?.toIso8601String(),
      'backup_location': backupLocation,
      ...databaseSettings.toMap(),
      ...aiSettings.toMap(),
      ...gamificationSettings.toMap(),
    };
  }

  AppSettings copyWith({
    String? appVersion,
    DateTime? lastUpdated,
    bool? firstLaunch,
    bool? onboardingCompleted,
    String? defaultLanguage,
    String? defaultTheme,
    bool? analyticsEnabled,
    bool? crashReportingEnabled,
    bool? autoUpdateEnabled,
    bool? backupEnabled,
    DateTime? lastBackupDate,
    String? backupLocation,
    DatabaseSettings? databaseSettings,
    AISettings? aiSettings,
    GamificationSettings? gamificationSettings,
  }) {
    return AppSettings(
      appVersion: appVersion ?? this.appVersion,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      firstLaunch: firstLaunch ?? this.firstLaunch,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
      defaultTheme: defaultTheme ?? this.defaultTheme,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportingEnabled: crashReportingEnabled ?? this.crashReportingEnabled,
      autoUpdateEnabled: autoUpdateEnabled ?? this.autoUpdateEnabled,
      backupEnabled: backupEnabled ?? this.backupEnabled,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      backupLocation: backupLocation ?? this.backupLocation,
      databaseSettings: databaseSettings ?? this.databaseSettings,
      aiSettings: aiSettings ?? this.aiSettings,
      gamificationSettings: gamificationSettings ?? this.gamificationSettings,
    );
  }
}

// إعدادات قاعدة البيانات
class DatabaseSettings {
  final String databaseVersion;
  final bool autoVacuum;
  final int cacheSize;
  final bool foreignKeys;
  final bool journalMode;
  final int maxConnections;
  final bool readOnly;
  final int timeout;
  final bool walMode;

  DatabaseSettings({
    this.databaseVersion = '1.0',
    this.autoVacuum = true,
    this.cacheSize = 2000,
    this.foreignKeys = true,
    this.journalMode = true,
    this.maxConnections = 1,
    this.readOnly = false,
    this.timeout = 30,
    this.walMode = true,
  });

  factory DatabaseSettings.fromMap(Map<String, dynamic> map) {
    return DatabaseSettings(
      databaseVersion: map['db_version'] ?? '1.0',
      autoVacuum: map['db_auto_vacuum'] == 1,
      cacheSize: map['db_cache_size'] ?? 2000,
      foreignKeys: map['db_foreign_keys'] == 1,
      journalMode: map['db_journal_mode'] == 1,
      maxConnections: map['db_max_connections'] ?? 1,
      readOnly: map['db_read_only'] == 1,
      timeout: map['db_timeout'] ?? 30,
      walMode: map['db_wal_mode'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'db_version': databaseVersion,
      'db_auto_vacuum': autoVacuum ? 1 : 0,
      'db_cache_size': cacheSize,
      'db_foreign_keys': foreignKeys ? 1 : 0,
      'db_journal_mode': journalMode ? 1 : 0,
      'db_max_connections': maxConnections,
      'db_read_only': readOnly ? 1 : 0,
      'db_timeout': timeout,
      'db_wal_mode': walMode ? 1 : 0,
    };
  }
}

// إعدادات الذكاء الاصطناعي
class AISettings {
  final bool enabled;
  final bool smartSuggestions;
  final bool patternRecognition;
  final bool autoCategorization;
  final bool smartScheduling;
  final bool conflictDetection;
  final bool naturalLanguageProcessing;
  final bool imageAnalysis;
  final bool voiceAnalysis;
  final double confidenceThreshold;
  final int maxSuggestions;
  final bool learningEnabled;
  final bool privacyMode;

  AISettings({
    this.enabled = true,
    this.smartSuggestions = true,
    this.patternRecognition = true,
    this.autoCategorization = true,
    this.smartScheduling = true,
    this.conflictDetection = true,
    this.naturalLanguageProcessing = true,
    this.imageAnalysis = true,
    this.voiceAnalysis = true,
    this.confidenceThreshold = 0.7,
    this.maxSuggestions = 5,
    this.learningEnabled = true,
    this.privacyMode = false,
  });

  factory AISettings.fromMap(Map<String, dynamic> map) {
    return AISettings(
      enabled: map['ai_enabled'] == 1,
      smartSuggestions: map['ai_smart_suggestions'] == 1,
      patternRecognition: map['ai_pattern_recognition'] == 1,
      autoCategorization: map['ai_auto_categorization'] == 1,
      smartScheduling: map['ai_smart_scheduling'] == 1,
      conflictDetection: map['ai_conflict_detection'] == 1,
      naturalLanguageProcessing: map['ai_nlp'] == 1,
      imageAnalysis: map['ai_image_analysis'] == 1,
      voiceAnalysis: map['ai_voice_analysis'] == 1,
      confidenceThreshold: map['ai_confidence_threshold']?.toDouble() ?? 0.7,
      maxSuggestions: map['ai_max_suggestions'] ?? 5,
      learningEnabled: map['ai_learning_enabled'] == 1,
      privacyMode: map['ai_privacy_mode'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ai_enabled': enabled ? 1 : 0,
      'ai_smart_suggestions': smartSuggestions ? 1 : 0,
      'ai_pattern_recognition': patternRecognition ? 1 : 0,
      'ai_auto_categorization': autoCategorization ? 1 : 0,
      'ai_smart_scheduling': smartScheduling ? 1 : 0,
      'ai_conflict_detection': conflictDetection ? 1 : 0,
      'ai_nlp': naturalLanguageProcessing ? 1 : 0,
      'ai_image_analysis': imageAnalysis ? 1 : 0,
      'ai_voice_analysis': voiceAnalysis ? 1 : 0,
      'ai_confidence_threshold': confidenceThreshold,
      'ai_max_suggestions': maxSuggestions,
      'ai_learning_enabled': learningEnabled ? 1 : 0,
      'ai_privacy_mode': privacyMode ? 1 : 0,
    };
  }
}

// إعدادات التحفيز والألعاب
class GamificationSettings {
  final bool enabled;
  final bool pointsSystem;
  final bool levelsSystem;
  final bool badgesSystem;
  final bool streaksSystem;
  final bool achievementsSystem;
  final bool leaderboards;
  final bool socialSharing;
  final int pointsPerTask;
  final int pointsPerDay;
  final int pointsPerWeek;
  final int pointsPerMonth;
  final int pointsForStreak;
  final int pointsForEarlyCompletion;
  final int pointsForDifficulty;
  final bool soundEffects;
  final bool visualEffects;
  final bool celebrationAnimations;

  GamificationSettings({
    this.enabled = true,
    this.pointsSystem = true,
    this.levelsSystem = true,
    this.badgesSystem = true,
    this.streaksSystem = true,
    this.achievementsSystem = true,
    this.leaderboards = false,
    this.socialSharing = false,
    this.pointsPerTask = 10,
    this.pointsPerDay = 50,
    this.pointsPerWeek = 200,
    this.pointsPerMonth = 500,
    this.pointsForStreak = 25,
    this.pointsForEarlyCompletion = 15,
    this.pointsForDifficulty = 5,
    this.soundEffects = true,
    this.visualEffects = true,
    this.celebrationAnimations = true,
  });

  factory GamificationSettings.fromMap(Map<String, dynamic> map) {
    return GamificationSettings(
      enabled: map['gamification_enabled'] == 1,
      pointsSystem: map['points_system'] == 1,
      levelsSystem: map['levels_system'] == 1,
      badgesSystem: map['badges_system'] == 1,
      streaksSystem: map['streaks_system'] == 1,
      achievementsSystem: map['achievements_system'] == 1,
      leaderboards: map['leaderboards'] == 1,
      socialSharing: map['social_sharing'] == 1,
      pointsPerTask: map['points_per_task'] ?? 10,
      pointsPerDay: map['points_per_day'] ?? 50,
      pointsPerWeek: map['points_per_week'] ?? 200,
      pointsPerMonth: map['points_per_month'] ?? 500,
      pointsForStreak: map['points_for_streak'] ?? 25,
      pointsForEarlyCompletion: map['points_for_early'] ?? 15,
      pointsForDifficulty: map['points_for_difficulty'] ?? 5,
      soundEffects: map['sound_effects'] == 1,
      visualEffects: map['visual_effects'] == 1,
      celebrationAnimations: map['celebration_animations'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'gamification_enabled': enabled ? 1 : 0,
      'points_system': pointsSystem ? 1 : 0,
      'levels_system': levelsSystem ? 1 : 0,
      'badges_system': badgesSystem ? 1 : 0,
      'streaks_system': streaksSystem ? 1 : 0,
      'achievements_system': achievementsSystem ? 1 : 0,
      'leaderboards': leaderboards ? 1 : 0,
      'social_sharing': socialSharing ? 1 : 0,
      'points_per_task': pointsPerTask,
      'points_per_day': pointsPerDay,
      'points_per_week': pointsPerWeek,
      'points_per_month': pointsPerMonth,
      'points_for_streak': pointsForStreak,
      'points_for_early': pointsForEarlyCompletion,
      'points_for_difficulty': pointsForDifficulty,
      'sound_effects': soundEffects ? 1 : 0,
      'visual_effects': visualEffects ? 1 : 0,
      'celebration_animations': celebrationAnimations ? 1 : 0,
    };
  }
}

