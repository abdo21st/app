import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/user.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static SharedPreferences? _prefs;

  // تهيئة الخدمة
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // حفظ المهام
  Future<void> saveTasks(List<Task> tasks) async {
    if (kIsWeb) {
      final tasksJson = tasks.map((task) => task.toMap()).toList();
      await _prefs?.setString('tasks', jsonEncode(tasksJson));
    }
  }

  // تحميل المهام
  Future<List<Task>> loadTasks() async {
    if (kIsWeb) {
      final tasksString = _prefs?.getString('tasks');
      if (tasksString != null) {
        final List<dynamic> tasksJson = jsonDecode(tasksString);
        return tasksJson.map((json) => Task.fromMap(json)).toList();
      }
    }
    return [];
  }

  // حفظ المستخدم
  Future<void> saveUser(User user) async {
    if (kIsWeb) {
      await _prefs?.setString('user', jsonEncode(user.toMap()));
    }
  }

  // تحميل المستخدم
  Future<User?> loadUser() async {
    if (kIsWeb) {
      final userString = _prefs?.getString('user');
      if (userString != null) {
        final userMap = jsonDecode(userString);
        return User.fromMap(userMap);
      }
    }
    return null;
  }

  // حفظ إعدادات
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    if (kIsWeb) {
      await _prefs?.setString('settings', jsonEncode(settings));
    }
  }

  // تحميل الإعدادات
  Future<Map<String, dynamic>?> loadSettings() async {
    if (kIsWeb) {
      final settingsString = _prefs?.getString('settings');
      if (settingsString != null) {
        return jsonDecode(settingsString);
      }
    }
    return null;
  }

  // حذف جميع البيانات
  Future<void> clearAll() async {
    if (kIsWeb) {
      await _prefs?.clear();
    }
  }
}

