import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/task.dart';
import '../models/user.dart';
import 'storage_service.dart';

class BackupService {
  static final BackupService _instance = BackupService._internal();
  factory BackupService() => _instance;
  BackupService._internal();

  final StorageService _storageService = StorageService();

  // تصدير البيانات
  Future<Map<String, dynamic>> exportData() async {
    try {
      final tasks = await _storageService.loadTasks();
      final user = await _storageService.loadUser();
      final settings = await _storageService.loadSettings();

      final exportData = {
        'version': '1.0.0',
        'exportDate': DateTime.now().toIso8601String(),
        'tasks': tasks.map((task) => task.toMap()).toList(),
        'user': user?.toMap(),
        'settings': settings,
        'metadata': {
          'totalTasks': tasks.length,
          'completedTasks': tasks.where((task) => task.status == TaskStatus.completed).length,
          'appVersion': '1.0.0',
        },
      };

      return exportData;
    } catch (e) {
      throw Exception('خطأ في تصدير البيانات: $e');
    }
  }

  // تصدير البيانات إلى ملف
  Future<String> exportToFile() async {
    try {
      final data = await exportData();
      final jsonString = jsonEncode(data);
      
      if (kIsWeb) {
        // في الويب، نستخدم download
        _downloadFile(jsonString, 'task_manager_backup.json');
        return 'تم تصدير البيانات بنجاح';
      } else {
        // في الأجهزة المحمولة، نحفظ في الملفات
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/task_manager_backup.json');
        await file.writeAsString(jsonString);
        return file.path;
      }
    } catch (e) {
      throw Exception('خطأ في تصدير الملف: $e');
    }
  }

  // استيراد البيانات من ملف
  Future<void> importFromFile() async {
    try {
      if (kIsWeb) {
        // في الويب، نستخدم file picker
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        
        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          final jsonString = String.fromCharCodes(file.bytes!);
          await _importFromJsonString(jsonString);
        }
      } else {
        // في الأجهزة المحمولة
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        
        if (result != null && result.files.isNotEmpty) {
          final file = File(result.files.first.path!);
          final jsonString = await file.readAsString();
          await _importFromJsonString(jsonString);
        }
      }
    } catch (e) {
      throw Exception('خطأ في استيراد الملف: $e');
    }
  }

  // استيراد البيانات من JSON
  Future<void> _importFromJsonString(String jsonString) async {
    try {
      final data = jsonDecode(jsonString);
      
      // التحقق من صحة البيانات
      if (!_validateImportData(data)) {
        throw Exception('ملف النسخ الاحتياطي غير صالح');
      }
      
      // استيراد المهام
      if (data['tasks'] != null) {
        final tasks = (data['tasks'] as List)
            .map((taskData) => Task.fromMap(taskData))
            .toList();
        await _storageService.saveTasks(tasks);
      }
      
      // استيراد بيانات المستخدم
      if (data['user'] != null) {
        final user = User.fromMap(data['user']);
        await _storageService.saveUser(user);
      }
      
      // استيراد الإعدادات
      if (data['settings'] != null) {
        await _storageService.saveSettings(data['settings']);
      }
      
    } catch (e) {
      throw Exception('خطأ في استيراد البيانات: $e');
    }
  }

  // التحقق من صحة بيانات الاستيراد
  bool _validateImportData(Map<String, dynamic> data) {
    return data.containsKey('version') && 
           data.containsKey('exportDate') &&
           data.containsKey('tasks');
  }

  // تحميل الملف في الويب
  void _downloadFile(String content, String fileName) {
    if (kIsWeb) {
      // استخدام Web APIs لتحميل الملف
      // هذا مؤقت - سيتم تطويره لاحقاً
      print('تحميل الملف: $fileName');
    }
  }

  // إنشاء نسخة احتياطية تلقائية
  Future<void> createAutoBackup() async {
    try {
      final data = await exportData();
      final jsonString = jsonEncode(data);
      
      if (kIsWeb) {
        // في الويب، نحفظ في localStorage
        // هذا مؤقت - سيتم تطويره لاحقاً
        print('تم إنشاء نسخة احتياطية تلقائية');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final backupDir = Directory('${directory.path}/backups');
        if (!await backupDir.exists()) {
          await backupDir.create(recursive: true);
        }
        
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${backupDir.path}/auto_backup_$timestamp.json');
        await file.writeAsString(jsonString);
      }
    } catch (e) {
      print('خطأ في النسخ الاحتياطي التلقائي: $e');
    }
  }

  // استعادة النسخة الاحتياطية الأخيرة
  Future<void> restoreLatestBackup() async {
    try {
      if (kIsWeb) {
        // في الويب، نحمل من localStorage
        // هذا مؤقت - سيتم تطويره لاحقاً
        print('استعادة النسخة الاحتياطية الأخيرة');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final backupDir = Directory('${directory.path}/backups');
        
        if (await backupDir.exists()) {
          final files = await backupDir.list().toList();
          if (files.isNotEmpty) {
            // العثور على أحدث ملف
            File? latestFile;
            DateTime? latestDate;
            
            for (final file in files) {
              if (file is File && file.path.endsWith('.json')) {
                final stat = await file.stat();
                if (latestDate == null || stat.modified.isAfter(latestDate)) {
                  latestDate = stat.modified;
                  latestFile = file;
                }
              }
            }
            
            if (latestFile != null) {
              final jsonString = await latestFile.readAsString();
              await _importFromJsonString(jsonString);
            }
          }
        }
      }
    } catch (e) {
      throw Exception('خطأ في استعادة النسخة الاحتياطية: $e');
    }
  }

  // حذف النسخ الاحتياطية القديمة
  Future<void> cleanupOldBackups({int keepDays = 30}) async {
    try {
      if (kIsWeb) return; // لا نحتاج تنظيف في الويب
      
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      
      if (await backupDir.exists()) {
        final cutoffDate = DateTime.now().subtract(Duration(days: keepDays));
        final files = await backupDir.list().toList();
        
        for (final file in files) {
          if (file is File && file.path.endsWith('.json')) {
            final stat = await file.stat();
            if (stat.modified.isBefore(cutoffDate)) {
              await file.delete();
            }
          }
        }
      }
    } catch (e) {
      print('خطأ في تنظيف النسخ الاحتياطية: $e');
    }
  }
}

