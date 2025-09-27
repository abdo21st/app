import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/user.dart';

class WebAIService {
  static final WebAIService _instance = WebAIService._internal();
  factory WebAIService() => _instance;
  WebAIService._internal();

  // تحليل النص واستخراج معلومات المهمة
  Map<String, dynamic> analyzeText(String text) {
    if (kIsWeb) {
      final result = <String, dynamic>{};
      
      // استخراج العنوان
      result['title'] = _extractTitle(text);
      
      // استخراج الوصف
      result['description'] = _extractDescription(text);
      
      // استخراج الأولوية
      result['priority'] = _extractPriority(text);
      
      // استخراج الفئة
      result['category'] = _extractCategory(text);
      
      // استخراج التاريخ والوقت
      result['dateTime'] = _extractDateTime(text);
      
      // استخراج الصعوبة
      result['difficulty'] = _extractDifficulty(text);
      
      return result;
    }
    return {};
  }

  // استخراج العنوان
  String _extractTitle(String text) {
    final lines = text.split('\n');
    if (lines.isNotEmpty) {
      return lines.first.trim();
    }
    return text.length > 50 ? text.substring(0, 50) + '...' : text;
  }

  // استخراج الوصف
  String _extractDescription(String text) {
    if (text.length > 100) {
      return text.substring(0, 100) + '...';
    }
    return text;
  }

  // استخراج الأولوية
  TaskPriority _extractPriority(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('عاجل') || lowerText.contains('مهم جداً') || lowerText.contains('فوري')) {
      return TaskPriority.high;
    } else if (lowerText.contains('متوسط') || lowerText.contains('عادي')) {
      return TaskPriority.medium;
    } else {
      return TaskPriority.low;
    }
  }

  // استخراج الفئة
  TaskCategory _extractCategory(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('عمل') || lowerText.contains('مكتب') || lowerText.contains('شركة')) {
      return TaskCategory.work;
    } else if (lowerText.contains('صحة') || lowerText.contains('طبيب') || lowerText.contains('رياضة')) {
      return TaskCategory.health;
    } else if (lowerText.contains('تعليم') || lowerText.contains('دراسة') || lowerText.contains('مدرسة')) {
      return TaskCategory.education;
    } else if (lowerText.contains('عائلة') || lowerText.contains('أطفال') || lowerText.contains('زوجة')) {
      return TaskCategory.family;
    } else if (lowerText.contains('مال') || lowerText.contains('بنك') || lowerText.contains('دفع')) {
      return TaskCategory.finance;
    } else if (lowerText.contains('تسوق') || lowerText.contains('شراء') || lowerText.contains('متجر')) {
      return TaskCategory.shopping;
    } else if (lowerText.contains('سفر') || lowerText.contains('رحلة') || lowerText.contains('مطار')) {
      return TaskCategory.travel;
    } else if (lowerText.contains('ترفيه') || lowerText.contains('فيلم') || lowerText.contains('لعبة')) {
      return TaskCategory.entertainment;
    } else {
      return TaskCategory.personal;
    }
  }

  // استخراج التاريخ والوقت
  Map<String, dynamic> _extractDateTime(String text) {
    final result = <String, dynamic>{};
    final now = DateTime.now();
    
    // البحث عن كلمات الوقت
    if (text.contains('اليوم')) {
      result['date'] = now;
    } else if (text.contains('غداً') || text.contains('غدا')) {
      result['date'] = now.add(const Duration(days: 1));
    } else if (text.contains('بعد غد')) {
      result['date'] = now.add(const Duration(days: 2));
    } else if (text.contains('الأسبوع القادم')) {
      result['date'] = now.add(const Duration(days: 7));
    } else if (text.contains('الشهر القادم')) {
      result['date'] = DateTime(now.year, now.month + 1, now.day);
    }
    
    // البحث عن أوقات محددة
    final timeRegex = RegExp(r'(\d{1,2}):(\d{2})');
    final timeMatch = timeRegex.firstMatch(text);
    if (timeMatch != null) {
      final hour = int.parse(timeMatch.group(1)!);
      final minute = int.parse(timeMatch.group(2)!);
      result['time'] = {'hour': hour, 'minute': minute};
    }
    
    return result;
  }

  // استخراج الصعوبة
  int _extractDifficulty(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('سهل') || lowerText.contains('بسيط')) {
      return 1;
    } else if (lowerText.contains('متوسط') || lowerText.contains('عادي')) {
      return 3;
    } else if (lowerText.contains('صعب') || lowerText.contains('معقد')) {
      return 5;
    } else {
      return 2;
    }
  }

  // توليد اقتراحات ذكية
  List<String> generateSuggestions(List<Task> tasks, User user) {
    if (kIsWeb) {
      final suggestions = <String>[];
      
      // اقتراحات بناءً على المهام
      if (tasks.isEmpty) {
        suggestions.add('ابدأ بإضافة أول مهمة لك!');
        suggestions.add('خطط لمهام اليوم');
      } else {
        final completedTasks = tasks.where((task) => task.status == TaskStatus.completed).length;
        final totalTasks = tasks.length;
        final completionRate = totalTasks > 0 ? completedTasks / totalTasks : 0;
        
        if (completionRate < 0.5) {
          suggestions.add('حاول تقسيم المهام الكبيرة إلى مهام أصغر');
          suggestions.add('ركز على مهمة واحدة في كل مرة');
        } else if (completionRate > 0.8) {
          suggestions.add('ممتاز! أنت تنجز مهامك بكفاءة عالية');
          suggestions.add('فكر في إضافة مهام جديدة لتطوير مهاراتك');
        }
      }
      
      // اقتراحات بناءً على الوقت
      final hour = DateTime.now().hour;
      if (hour >= 6 && hour < 12) {
        suggestions.add('صباح الخير! وقت مثالي للمهام التي تتطلب تركيزاً');
      } else if (hour >= 12 && hour < 18) {
        suggestions.add('وقت الظهيرة مناسب للمهام المتوسطة');
      } else if (hour >= 18 && hour < 22) {
        suggestions.add('المساء وقت جيد للمهام الخفيفة والمراجعة');
      }
      
      return suggestions;
    }
    return [];
  }
}
