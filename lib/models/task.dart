class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskCategory category;
  final int points;
  final String? imagePath;
  final String? voiceNotePath;
  final String? extractedText;
  final DateTime createdAt;
  final DateTime? completedAt;
  final bool isRecurring;
  final RecurrenceType? recurrenceType;
  final int? recurrenceInterval;
  final List<String> tags;
  final String? location;
  final bool hasReminder;
  final DateTime? reminderTime;
  final int difficulty; // 1-5 scale
  final String? parentTaskId; // for subtasks
  final int? userId; // user who owns this task

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.pending,
    this.category = TaskCategory.general,
    this.points = 0,
    this.imagePath,
    this.voiceNotePath,
    this.extractedText,
    this.userId,
    required this.createdAt,
    this.completedAt,
    this.isRecurring = false,
    this.recurrenceType,
    this.recurrenceInterval,
    this.tags = const [],
    this.location,
    this.hasReminder = false,
    this.reminderTime,
    this.difficulty = 1,
    this.parentTaskId,
  });

  // تحويل من Map (من قاعدة البيانات)
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      startTime: DateTime.parse(map['start_time']),
      endTime: DateTime.parse(map['end_time']),
      priority: TaskPriority.values[map['priority']],
      status: TaskStatus.values[map['status']],
      category: TaskCategory.values[map['category']],
      points: map['points'] ?? 0,
      imagePath: map['image_path'],
      voiceNotePath: map['voice_note_path'],
      extractedText: map['extracted_text'],
      createdAt: DateTime.parse(map['created_at']),
      completedAt: map['completed_at'] != null 
          ? DateTime.parse(map['completed_at']) 
          : null,
      isRecurring: map['is_recurring'] == 1,
      recurrenceType: map['recurrence_type'] != null 
          ? RecurrenceType.values[map['recurrence_type']] 
          : null,
      recurrenceInterval: map['recurrence_interval'],
      tags: map['tags'] != null ? map['tags'].split(',') : [],
      location: map['location'],
      hasReminder: map['has_reminder'] == 1,
      reminderTime: map['reminder_time'] != null 
          ? DateTime.parse(map['reminder_time']) 
          : null,
      difficulty: map['difficulty'] ?? 1,
      parentTaskId: map['parent_task_id'],
      userId: map['user_id'],
    );
  }

  // تحويل إلى Map (لحفظ في قاعدة البيانات)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'priority': priority.index,
      'status': status.index,
      'category': category.index,
      'points': points,
      'image_path': imagePath,
      'voice_note_path': voiceNotePath,
      'extracted_text': extractedText,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'is_recurring': isRecurring ? 1 : 0,
      'recurrence_type': recurrenceType?.index,
      'recurrence_interval': recurrenceInterval,
      'tags': tags.join(','),
      'location': location,
      'has_reminder': hasReminder ? 1 : 0,
      'reminder_time': reminderTime?.toIso8601String(),
      'difficulty': difficulty,
      'parent_task_id': parentTaskId,
      'user_id': userId,
    };
  }

  // نسخ المهمة مع تعديل بعض الخصائص
  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    TaskPriority? priority,
    TaskStatus? status,
    TaskCategory? category,
    int? points,
    String? imagePath,
    String? voiceNotePath,
    String? extractedText,
    DateTime? createdAt,
    DateTime? completedAt,
    bool? isRecurring,
    RecurrenceType? recurrenceType,
    int? recurrenceInterval,
    List<String>? tags,
    String? location,
    bool? hasReminder,
    DateTime? reminderTime,
    int? difficulty,
    String? parentTaskId,
    int? userId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      points: points ?? this.points,
      imagePath: imagePath ?? this.imagePath,
      voiceNotePath: voiceNotePath ?? this.voiceNotePath,
      extractedText: extractedText ?? this.extractedText,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      tags: tags ?? this.tags,
      location: location ?? this.location,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderTime: reminderTime ?? this.reminderTime,
      difficulty: difficulty ?? this.difficulty,
      parentTaskId: parentTaskId ?? this.parentTaskId,
      userId: userId ?? this.userId,
    );
  }

  // حساب النقاط بناءً على الخصائص
  int calculatePoints() {
    int basePoints = 10;
    
    // نقاط إضافية للأولوية
    switch (priority) {
      case TaskPriority.high:
        basePoints += 20;
        break;
      case TaskPriority.medium:
        basePoints += 10;
        break;
      case TaskPriority.low:
        basePoints += 5;
        break;
    }
    
    // نقاط إضافية للصعوبة
    basePoints += difficulty * 5;
    
    // نقاط إضافية للإنجاز المبكر
    if (status == TaskStatus.completed && completedAt != null) {
      if (completedAt!.isBefore(endTime)) {
        basePoints += 15;
      }
    }
    
    return basePoints;
  }

  // التحقق من التداخل مع مهمة أخرى
  bool hasConflictWith(Task other) {
    if (id == other.id) return false;
    
    return startTime.isBefore(other.endTime) && 
           endTime.isAfter(other.startTime);
  }

  // التحقق من انتهاء المهمة
  bool get isOverdue {
    return status != TaskStatus.completed && 
           DateTime.now().isAfter(endTime);
  }

  // مدة المهمة بالساعات
  double get durationInHours {
    return endTime.difference(startTime).inHours.toDouble();
  }
}

// أولوية المهمة
enum TaskPriority {
  low,
  medium,
  high,
}

// حالة المهمة
enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled,
  overdue,
}

// فئة المهمة
enum TaskCategory {
  general,
  work,
  personal,
  health,
  education,
  family,
  finance,
  shopping,
  travel,
  entertainment,
}

// نوع التكرار
enum RecurrenceType {
  daily,
  weekly,
  monthly,
  yearly,
}
