import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WebPrayerTimesService {
  static final WebPrayerTimesService _instance = WebPrayerTimesService._internal();
  factory WebPrayerTimesService() => _instance;
  WebPrayerTimesService._internal();

  // الحصول على أوقات الصلاة من API
  Future<Map<String, String>> getPrayerTimes({
    required double latitude,
    required double longitude,
    int method = 4, // طريقة الحساب (4 = Umm al-Qura)
  }) async {
    if (kIsWeb) {
      try {
        final date = DateTime.now();
        final year = date.year;
        final month = date.month;
        final day = date.day;
        
        final url = 'http://api.aladhan.com/v1/timings/$day-$month-$year?latitude=$latitude&longitude=$longitude&method=$method';
        
        final response = await http.get(Uri.parse(url));
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final timings = data['data']['timings'];
          
          return {
            'Fajr': timings['Fajr'],
            'Dhuhr': timings['Dhuhr'],
            'Asr': timings['Asr'],
            'Maghrib': timings['Maghrib'],
            'Isha': timings['Isha'],
          };
        }
      } catch (e) {
        print('خطأ في الحصول على أوقات الصلاة: $e');
      }
    }
    
    // أوقات افتراضية في حالة الخطأ
    return {
      'Fajr': '05:30',
      'Dhuhr': '12:00',
      'Asr': '15:30',
      'Maghrib': '18:00',
      'Isha': '19:30',
    };
  }

  // حساب الوقت المتبقي للصلاة التالية
  Future<Map<String, dynamic>> getNextPrayerTime({
    required double latitude,
    required double longitude,
  }) async {
    final prayerTimes = await getPrayerTimes(
      latitude: latitude,
      longitude: longitude,
    );
    
    final now = DateTime.now();
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    final prayers = [
      {'name': 'الفجر', 'time': prayerTimes['Fajr']!},
      {'name': 'الظهر', 'time': prayerTimes['Dhuhr']!},
      {'name': 'العصر', 'time': prayerTimes['Asr']!},
      {'name': 'المغرب', 'time': prayerTimes['Maghrib']!},
      {'name': 'العشاء', 'time': prayerTimes['Isha']!},
    ];
    
    for (final prayer in prayers) {
      if (prayer['time']!.compareTo(currentTime) > 0) {
        return {
          'name': prayer['name'],
          'time': prayer['time'],
          'remaining': _calculateTimeDifference(currentTime, prayer['time']!),
        };
      }
    }
    
    // إذا لم توجد صلاة قادمة، فالصلاة التالية هي الفجر غداً
    return {
      'name': 'الفجر',
      'time': prayerTimes['Fajr'],
      'remaining': 'غداً',
    };
  }

  // حساب الفرق الزمني
  String _calculateTimeDifference(String currentTime, String prayerTime) {
    final current = _parseTime(currentTime);
    final prayer = _parseTime(prayerTime);
    
    final currentMinutes = current['hour'] * 60 + current['minute'];
    final prayerMinutes = prayer['hour'] * 60 + prayer['minute'];
    
    final difference = prayerMinutes - currentMinutes;
    
    if (difference <= 0) return '0 دقيقة';
    
    final hours = difference ~/ 60;
    final minutes = difference % 60;
    
    if (hours > 0) {
      return '$hours ساعة و $minutes دقيقة';
    } else {
      return '$minutes دقيقة';
    }
  }

  // تحليل الوقت من نص
  Map<String, int> _parseTime(String time) {
    final parts = time.split(':');
    return {
      'hour': int.parse(parts[0]),
      'minute': int.parse(parts[1]),
    };
  }
}

