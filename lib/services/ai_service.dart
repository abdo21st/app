import 'dart:convert';
import 'dart:math';
import '../models/task.dart';
import '../models/user.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  // ========== تحليل النص الطبيعي ==========

  // استخراج المعلومات من النص
  Future<TaskInfo> extractTaskInfo(String text) async {
    final taskInfo = TaskInfo();
    
    // استخراج العنوان
    taskInfo.title = _extractTitle(text);
    
    // استخراج الوصف
    taskInfo.description = _extractDescription(text);
    
    // استخراج التاريخ والوقت
    final dateTimeInfo = _extractDateTime(text);
    taskInfo.startTime = dateTimeInfo['startTime'];
    taskInfo.endTime = dateTimeInfo['endTime'];
    
    // استخراج الأولوية
    taskInfo.priority = _extractPriority(text);
    
    // استخراج الفئة
    taskInfo.category = _extractCategory(text);
    
    // استخراج الصعوبة
    taskInfo.difficulty = _extractDifficulty(text);
    
    // استخراج العلامات
    taskInfo.tags = _extractTags(text);
    
    // استخراج الموقع
    taskInfo.location = _extractLocation(text);
    
    return taskInfo;
  }

  // استخراج العنوان من النص
  String _extractTitle(String text) {
    // البحث عن كلمات مفتاحية تشير إلى العنوان
    final lines = text.split('\n');
    for (String line in lines) {
      line = line.trim();
      if (line.isNotEmpty && line.length > 3) {
        // إذا كان السطر قصيراً نسبياً، قد يكون عنواناً
        if (line.length < 50) {
          return line;
        }
      }
    }
    
    // إذا لم نجد عنواناً مناسباً، نأخذ أول سطر
    return lines.isNotEmpty ? lines.first.trim() : text;
  }

  // استخراج الوصف من النص
  String _extractDescription(String text) {
    final lines = text.split('\n');
    if (lines.length > 1) {
      return lines.skip(1).join('\n').trim();
    }
    return text;
  }

  // استخراج التاريخ والوقت
  Map<String, DateTime?> _extractDateTime(String text) {
    DateTime? startTime;
    DateTime? endTime;
    
    // البحث عن أنماط التاريخ والوقت
    final now = DateTime.now();
    
    // البحث عن كلمات مثل "غداً"، "بعد غد"، "الأسبوع القادم"
    if (text.contains('غداً') || text.contains('غدا')) {
      startTime = DateTime(now.year, now.month, now.day + 1, 9, 0);
      endTime = DateTime(now.year, now.month, now.day + 1, 17, 0);
    } else if (text.contains('بعد غد') || text.contains('بعد غدا')) {
      startTime = DateTime(now.year, now.month, now.day + 2, 9, 0);
      endTime = DateTime(now.year, now.month, now.day + 2, 17, 0);
    } else if (text.contains('الأسبوع القادم') || text.contains('الأسبوع المقبل')) {
      final nextWeek = now.add(Duration(days: 7));
      startTime = DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 9, 0);
      endTime = DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 17, 0);
    }
    
    // البحث عن أوقات محددة
    final timePattern = RegExp(r'(\d{1,2}):(\d{2})');
    final timeMatch = timePattern.firstMatch(text);
    if (timeMatch != null) {
      final hour = int.parse(timeMatch.group(1)!);
      final minute = int.parse(timeMatch.group(2)!);
      
      if (startTime == null) {
        startTime = DateTime(now.year, now.month, now.day, hour, minute);
        endTime = startTime.add(Duration(hours: 1));
      } else {
        startTime = DateTime(startTime.year, startTime.month, startTime.day, hour, minute);
        endTime = startTime.add(Duration(hours: 1));
      }
    }
    
    // البحث عن أيام الأسبوع
    final dayPattern = RegExp(r'(الاثنين|الثلاثاء|الأربعاء|الخميس|الجمعة|السبت|الأحد)');
    final dayMatch = dayPattern.firstMatch(text);
    if (dayMatch != null) {
      final dayName = dayMatch.group(1)!;
      final dayOfWeek = _getDayOfWeek(dayName);
      final daysUntilTarget = (dayOfWeek - now.weekday) % 7;
      final targetDate = now.add(Duration(days: daysUntilTarget));
      
      if (startTime == null) {
        startTime = DateTime(targetDate.year, targetDate.month, targetDate.day, 9, 0);
        endTime = DateTime(targetDate.year, targetDate.month, targetDate.day, 17, 0);
      } else {
        startTime = DateTime(targetDate.year, targetDate.month, targetDate.day, startTime.hour, startTime.minute);
        endTime = startTime.add(Duration(hours: 1));
      }
    }
    
    // إذا لم نجد وقتاً محدداً، نضع وقتاً افتراضياً
    if (startTime == null) {
      startTime = DateTime(now.year, now.month, now.day + 1, 9, 0);
      endTime = DateTime(now.year, now.month, now.day + 1, 17, 0);
    }
    
    return {
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  // استخراج الأولوية
  TaskPriority _extractPriority(String text) {
    final highPriorityWords = ['مهم', 'عاجل', 'فوري', 'ضروري', 'حاسم'];
    final lowPriorityWords = ['عادي', 'غير مهم', 'لاحقاً', 'لاحقا'];
    
    final lowerText = text.toLowerCase();
    
    for (String word in highPriorityWords) {
      if (lowerText.contains(word)) {
        return TaskPriority.high;
      }
    }
    
    for (String word in lowPriorityWords) {
      if (lowerText.contains(word)) {
        return TaskPriority.low;
      }
    }
    
    return TaskPriority.medium;
  }

  // استخراج الفئة
  TaskCategory _extractCategory(String text) {
    final lowerText = text.toLowerCase();
    
    // كلمات مفتاحية لكل فئة
    final categoryKeywords = {
      TaskCategory.work: ['عمل', 'مكتب', 'اجتماع', 'مشروع', 'تقرير', 'عرض'],
      TaskCategory.personal: ['شخصي', 'نفسي', 'ذاتي', 'تطوير', 'قراءة'],
      TaskCategory.health: ['صحة', 'رياضة', 'تمارين', 'طبيب', 'دواء', 'نوم'],
      TaskCategory.education: ['دراسة', 'تعلم', 'كتاب', 'دورة', 'امتحان', 'بحث'],
      TaskCategory.family: ['عائلة', 'أطفال', 'زوج', 'زوجة', 'والدين', 'أهل'],
      TaskCategory.finance: ['مال', 'بنك', 'دفع', 'فاتورة', 'استثمار', 'راتب'],
      TaskCategory.shopping: ['تسوق', 'شراء', 'متجر', 'سوق', 'مول'],
      TaskCategory.travel: ['سفر', 'رحلة', 'مطار', 'فندق', 'تذكرة'],
      TaskCategory.entertainment: ['ترفيه', 'فيلم', 'لعبة', 'موسيقى', 'حفلة'],
    };
    
    for (var entry in categoryKeywords.entries) {
      for (String keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          return entry.key;
        }
      }
    }
    
    return TaskCategory.general;
  }

  // استخراج الصعوبة
  int _extractDifficulty(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('سهل') || lowerText.contains('بسيط')) {
      return 1;
    } else if (lowerText.contains('متوسط') || lowerText.contains('عادي')) {
      return 2;
    } else if (lowerText.contains('صعب') || lowerText.contains('معقد')) {
      return 4;
    } else if (lowerText.contains('صعب جداً') || lowerText.contains('صعب جدا')) {
      return 5;
    }
    
    return 3; // متوسط افتراضي
  }

  // استخراج العلامات
  List<String> _extractTags(String text) {
    final tags = <String>[];
    final lowerText = text.toLowerCase();
    
    // كلمات مفتاحية للعلامات
    final tagKeywords = {
      'مهم': ['مهم', 'ضروري'],
      'عاجل': ['عاجل', 'فوري'],
      'متابعة': ['متابعة', 'متابعه'],
      'مراجعة': ['مراجعة', 'مراجعه'],
      'تحديث': ['تحديث', 'تحديث'],
      'اجتماع': ['اجتماع', 'لقاء'],
      'مكالمة': ['مكالمة', 'اتصال'],
      'بريد': ['بريد', 'إيميل', 'email'],
      'وثيقة': ['وثيقة', 'مستند', 'ملف'],
    };
    
    for (var entry in tagKeywords.entries) {
      for (String keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          tags.add(entry.key);
          break;
        }
      }
    }
    
    return tags;
  }

  // استخراج الموقع
  String? _extractLocation(String text) {
    final locationKeywords = ['في', 'عند', 'مكان', 'موقع', 'مكتب', 'منزل', 'مدرسة', 'جامعة'];
    
    for (String keyword in locationKeywords) {
      final index = text.indexOf(keyword);
      if (index != -1) {
        final afterKeyword = text.substring(index + keyword.length).trim();
        final words = afterKeyword.split(' ');
        if (words.isNotEmpty) {
          return words.take(2).join(' '); // أول كلمتين بعد الكلمة المفتاحية
        }
      }
    }
    
    return null;
  }

  // ========== نظام الاقتراحات الذكية ==========

  // توليد اقتراحات ذكية
  Future<List<Suggestion>> generateSuggestions({
    required User user,
    required List<Task> tasks,
    required DateTime currentTime,
  }) async {
    final suggestions = <Suggestion>[];
    
    // اقتراحات بناءً على أنماط المستخدم
    suggestions.addAll(await _generatePatternBasedSuggestions(user, tasks));
    
    // اقتراحات بناءً على الوقت الحالي
    suggestions.addAll(await _generateTimeBasedSuggestions(currentTime, tasks));
    
    // اقتراحات بناءً على المهام غير المكتملة
    suggestions.addAll(await _generateIncompleteTaskSuggestions(tasks));
    
    // اقتراحات بناءً على الإنتاجية
    suggestions.addAll(await _generateProductivitySuggestions(user, tasks));
    
    // ترتيب الاقتراحات حسب الأولوية
    suggestions.sort((a, b) => b.priority.compareTo(a.priority));
    
    return suggestions.take(5).toList(); // أفضل 5 اقتراحات
  }

  // اقتراحات بناءً على الأنماط
  Future<List<Suggestion>> _generatePatternBasedSuggestions(User user, List<Task> tasks) async {
    final suggestions = <Suggestion>[];
    
    // تحليل أنماط المهام
    final categoryStats = _analyzeCategoryPatterns(tasks);
    final timeStats = _analyzeTimePatterns(tasks);
    
    // اقتراح تحسين الأنماط
    if (categoryStats.isNotEmpty) {
      final mostUsedCategory = categoryStats.entries.first.key;
      suggestions.add(Suggestion(
        title: 'تحسين التنظيم',
        description: 'لاحظت أنك تستخدم فئة "$mostUsedCategory" بكثرة. هل تريد إنشاء قوالب مهام لهذه الفئة؟',
        type: SuggestionType.organization,
        priority: 3,
      ));
    }
    
    return suggestions;
  }

  // اقتراحات بناءً على الوقت
  Future<List<Suggestion>> _generateTimeBasedSuggestions(DateTime currentTime, List<Task> tasks) async {
    final suggestions = <Suggestion>[];
    
    final hour = currentTime.hour;
    
    if (hour >= 6 && hour < 9) {
      suggestions.add(Suggestion(
        title: 'صباح الخير!',
        description: 'وقت مثالي للمهام التي تتطلب تركيزاً عالياً. جرب تقنية بومودورو (25 دقيقة عمل، 5 دقائق راحة).',
        type: SuggestionType.productivity,
        priority: 4,
      ));
    } else if (hour >= 9 && hour < 12) {
      suggestions.add(Suggestion(
        title: 'وقت الإنتاجية',
        description: 'هذا هو أفضل وقت لإنجاز المهام الصعبة. ركز على المهام ذات الأولوية العالية.',
        type: SuggestionType.productivity,
        priority: 4,
      ));
    } else if (hour >= 12 && hour < 14) {
      suggestions.add(Suggestion(
        title: 'وقت الغداء',
        description: 'خذ استراحة لتناول الغداء. هذا سيساعدك على العودة بنشاط أكبر.',
        type: SuggestionType.health,
        priority: 3,
      ));
    } else if (hour >= 14 && hour < 18) {
      suggestions.add(Suggestion(
        title: 'بعد الظهر',
        description: 'وقت جيد للمهام الإدارية والاجتماعات. تجنب المهام التي تتطلب تركيزاً عالياً.',
        type: SuggestionType.productivity,
        priority: 3,
      ));
    } else if (hour >= 18 && hour < 22) {
      suggestions.add(Suggestion(
        title: 'وقت المساء',
        description: 'راجع مهام اليوم وخطط للغد. هذا سيساعدك على البقاء منظماً.',
        type: SuggestionType.planning,
        priority: 4,
      ));
    } else {
      suggestions.add(Suggestion(
        title: 'وقت الراحة',
        description: 'حان وقت الراحة. تأكد من الحصول على قسط كافٍ من النوم.',
        type: SuggestionType.health,
        priority: 5,
      ));
    }
    
    return suggestions;
  }

  // اقتراحات للمهام غير المكتملة
  Future<List<Suggestion>> _generateIncompleteTaskSuggestions(List<Task> tasks) async {
    final suggestions = <Suggestion>[];
    
    final incompleteTasks = tasks.where((task) => task.status != TaskStatus.completed).toList();
    
    if (incompleteTasks.isNotEmpty) {
      suggestions.add(Suggestion(
        title: 'مهام غير مكتملة',
        description: 'لديك ${incompleteTasks.length} مهمة غير مكتملة. هل تريد مراجعتها وإعادة ترتيب أولوياتها؟',
        type: SuggestionType.organization,
        priority: 4,
      ));
    }
    
    return suggestions;
  }

  // اقتراحات الإنتاجية
  Future<List<Suggestion>> _generateProductivitySuggestions(User user, List<Task> tasks) async {
    final suggestions = <Suggestion>[];
    
    // اقتراح تقسيم المهام الكبيرة
    final largeTasks = tasks.where((task) => task.durationInHours > 4).toList();
    if (largeTasks.isNotEmpty) {
      suggestions.add(Suggestion(
        title: 'تقسيم المهام الكبيرة',
        description: 'لديك مهام تستغرق أكثر من 4 ساعات. جرب تقسيمها إلى مهام أصغر.',
        type: SuggestionType.productivity,
        priority: 4,
      ));
    }
    
    // اقتراح تقنية بومودورو
    suggestions.add(Suggestion(
      title: 'تقنية بومودورو',
      description: 'جرب العمل لمدة 25 دقيقة ثم استراحة 5 دقائق. هذه التقنية تزيد الإنتاجية.',
      type: SuggestionType.productivity,
      priority: 3,
    ));
    
    return suggestions;
  }

  // ========== تحليل الأنماط ==========

  // تحليل أنماط الفئات
  Map<String, int> _analyzeCategoryPatterns(List<Task> tasks) {
    final categoryCount = <String, int>{};
    
    for (Task task in tasks) {
      final categoryName = task.category.name;
      categoryCount[categoryName] = (categoryCount[categoryName] ?? 0) + 1;
    }
    
    // ترتيب حسب الاستخدام
    final sortedCategories = categoryCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Map.fromEntries(sortedCategories);
  }

  // تحليل أنماط الوقت
  Map<String, int> _analyzeTimePatterns(List<Task> tasks) {
    final timeStats = <String, int>{};
    
    for (Task task in tasks) {
      final hour = task.startTime.hour;
      String timeSlot;
      
      if (hour >= 6 && hour < 12) {
        timeSlot = 'morning';
      } else if (hour >= 12 && hour < 18) {
        timeSlot = 'afternoon';
      } else {
        timeSlot = 'evening';
      }
      
      timeStats[timeSlot] = (timeStats[timeSlot] ?? 0) + 1;
    }
    
    return timeStats;
  }

  // ========== مساعدة المستخدم ==========

  // تحليل سبب عدم إنجاز المهمة
  Future<String> analyzeTaskFailure(Task task, String reason) async {
    final analysis = StringBuffer();
    
    analysis.writeln('تحليل سبب عدم إنجاز المهمة: "${task.title}"');
    analysis.writeln('السبب المذكور: $reason');
    analysis.writeln('');
    
    // تحليل بناءً على السبب
    switch (reason.toLowerCase()) {
      case 'مشغول جداً':
        analysis.writeln('💡 اقتراحات:');
        analysis.writeln('• راجع جدولك اليومي وتأكد من عدم المبالغة في التخطيط');
        analysis.writeln('• فكر في تفويض بعض المهام إذا أمكن');
        analysis.writeln('• قسم المهام الكبيرة إلى مهام أصغر');
        break;
        
      case 'نسيت':
        analysis.writeln('💡 اقتراحات:');
        analysis.writeln('• فعّل التذكيرات المتعددة للمهمة');
        analysis.writeln('• ضع المهمة في مكان مرئي');
        analysis.writeln('• استخدم تقنية "الربط" بربط المهمة بنشاط يومي');
        break;
        
      case 'صعبة':
        analysis.writeln('💡 اقتراحات:');
        analysis.writeln('• قسم المهمة إلى خطوات أصغر');
        analysis.writeln('• ابحث عن موارد أو مساعدة إضافية');
        analysis.writeln('• ابدأ بالجزء الأسهل من المهمة');
        break;
        
      case 'نقص الموارد':
        analysis.writeln('💡 اقتراحات:');
        analysis.writeln('• حدد الموارد المطلوبة بدقة');
        analysis.writeln('• ابحث عن بدائل أو حلول إبداعية');
        analysis.writeln('• اطلب المساعدة من الآخرين');
        break;
        
      case 'إرهاق':
        analysis.writeln('💡 اقتراحات:');
        analysis.writeln('• خذ استراحة كافية');
        analysis.writeln('• راجع جدول نومك');
        analysis.writeln('• مارس تمارين الاسترخاء');
        break;
        
      default:
        analysis.writeln('💡 اقتراحات عامة:');
        analysis.writeln('• راجع أولوياتك');
        analysis.writeln('• اطلب المساعدة إذا لزم الأمر');
        analysis.writeln('• لا تتردد في تعديل الجدول');
    }
    
    return analysis.toString();
  }

  // ========== مساعدة إضافية ==========

  // الحصول على يوم الأسبوع من النص العربي
  int _getDayOfWeek(String dayName) {
    switch (dayName) {
      case 'الاثنين': return 1;
      case 'الثلاثاء': return 2;
      case 'الأربعاء': return 3;
      case 'الخميس': return 4;
      case 'الجمعة': return 5;
      case 'السبت': return 6;
      case 'الأحد': return 7;
      default: return 1;
    }
  }
}

// فئة معلومات المهمة المستخرجة
class TaskInfo {
  String title = '';
  String description = '';
  DateTime? startTime;
  DateTime? endTime;
  TaskPriority priority = TaskPriority.medium;
  TaskCategory category = TaskCategory.general;
  int difficulty = 1;
  List<String> tags = [];
  String? location;
}

// فئة الاقتراح
class Suggestion {
  final String title;
  final String description;
  final SuggestionType type;
  final int priority; // 1-5

  Suggestion({
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
  });
}

// أنواع الاقتراحات
enum SuggestionType {
  productivity,
  organization,
  health,
  planning,
  motivation,
}

