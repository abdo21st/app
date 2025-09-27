import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/user.dart';

class PrayerTimesService {
  static final PrayerTimesService _instance = PrayerTimesService._internal();
  factory PrayerTimesService() => _instance;
  PrayerTimesService._internal();

  // واجهة برمجة التطبيقات لأوقات الصلاة
  static const String _apiUrl = 'http://api.aladhan.com/v1/timings';
  
  // طرق الحساب المختلفة
  static const Map<String, int> _calculationMethods = {
    'Umm al-Qura': 0,
    'Muslim World League': 1,
    'Egyptian General Authority': 2,
    'University of Islamic Sciences': 3,
    'Islamic Society of North America': 4,
    'Kuwait': 5,
    'Qatar': 6,
    'Majlis Ugama Islam Singapura': 7,
    'Union Organization': 8,
    'Diyanet İşleri Başkanlığı': 9,
    'Spiritual Administration': 10,
    'Institute of Geophysics': 11,
    'Shia Ithna-Ansari': 12,
    'Shia': 13,
    'Tehran': 14,
    'Shia Ithna-Ansari (Leva Institute)': 15,
  };

  // الحصول على أوقات الصلاة
  Future<PrayerTimes?> getPrayerTimes({
    required double latitude,
    required double longitude,
    DateTime? date,
    int method = 0,
  }) async {
    try {
      final targetDate = date ?? DateTime.now();
      final dateString = '${targetDate.day}-${targetDate.month}-${targetDate.year}';
      
      final url = '$_apiUrl/$dateString?latitude=$latitude&longitude=$longitude&method=$method';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parsePrayerTimes(data, targetDate);
      } else {
        print('خطأ في الحصول على أوقات الصلاة: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('خطأ في خدمة أوقات الصلاة: $e');
      return null;
    }
  }

  // الحصول على أوقات الصلاة للمستخدم
  Future<PrayerTimes?> getPrayerTimesForUser(User user, {DateTime? date}) async {
    if (!user.preferences.prayerTimes.enabled) {
      return null;
    }

    return await getPrayerTimes(
      latitude: user.preferences.prayerTimes.latitude,
      longitude: user.preferences.prayerTimes.longitude,
      date: date,
      method: user.preferences.prayerTimes.calculationMethod,
    );
  }

  // الحصول على الموقع الحالي
  Future<Position?> getCurrentLocation() async {
    try {
      // التحقق من إذن الموقع
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('خدمة الموقع غير مفعلة');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('تم رفض إذن الموقع');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('تم رفض إذن الموقع نهائياً');
        return null;
      }

      // الحصول على الموقع
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      print('خطأ في الحصول على الموقع: $e');
      return null;
    }
  }

  // تحديث موقع المستخدم
  Future<bool> updateUserLocation(User user) async {
    try {
      final position = await getCurrentLocation();
      if (position != null) {
        // تحديث موقع المستخدم في قاعدة البيانات
        // هذا يتطلب تحديث قاعدة البيانات
        return true;
      }
      return false;
    } catch (e) {
      print('خطأ في تحديث موقع المستخدم: $e');
      return false;
    }
  }

  // تحليل استجابة واجهة برمجة التطبيقات
  PrayerTimes? _parsePrayerTimes(Map<String, dynamic> data, DateTime date) {
    try {
      final timings = data['data']['timings'];
      
      return PrayerTimes(
        date: date,
        fajr: _parseTime(timings['Fajr']),
        sunrise: _parseTime(timings['Sunrise']),
        dhuhr: _parseTime(timings['Dhuhr']),
        asr: _parseTime(timings['Asr']),
        maghrib: _parseTime(timings['Maghrib']),
        isha: _parseTime(timings['Isha']),
        city: data['data']['meta']['timezone'] ?? '',
        country: data['data']['meta']['timezone'] ?? '',
        latitude: data['data']['meta']['latitude']?.toDouble() ?? 0.0,
        longitude: data['data']['meta']['longitude']?.toDouble() ?? 0.0,
      );
    } catch (e) {
      print('خطأ في تحليل أوقات الصلاة: $e');
      return null;
    }
  }

  // تحويل نص الوقت إلى DateTime
  DateTime _parseTime(String timeString) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    return DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, hour, minute);
  }

  // التحقق من التداخل مع أوقات الصلاة
  bool hasConflictWithPrayerTimes(PrayerTimes prayerTimes, DateTime startTime, DateTime endTime) {
    final prayerTimesList = [
      prayerTimes.fajr,
      prayerTimes.dhuhr,
      prayerTimes.asr,
      prayerTimes.maghrib,
      prayerTimes.isha,
    ];

    for (DateTime prayerTime in prayerTimesList) {
      // إضافة 30 دقيقة لكل صلاة (مدة الصلاة)
      final prayerEndTime = prayerTime.add(Duration(minutes: 30));
      
      if (startTime.isBefore(prayerEndTime) && endTime.isAfter(prayerTime)) {
        return true;
      }
    }
    
    return false;
  }

  // الحصول على اسم الصلاة الحالية
  String getCurrentPrayerName(PrayerTimes prayerTimes) {
    final now = DateTime.now();
    
    if (now.isBefore(prayerTimes.fajr)) {
      return 'العشاء';
    } else if (now.isBefore(prayerTimes.sunrise)) {
      return 'الفجر';
    } else if (now.isBefore(prayerTimes.dhuhr)) {
      return 'الشروق';
    } else if (now.isBefore(prayerTimes.asr)) {
      return 'الظهر';
    } else if (now.isBefore(prayerTimes.maghrib)) {
      return 'العصر';
    } else if (now.isBefore(prayerTimes.isha)) {
      return 'المغرب';
    } else {
      return 'العشاء';
    }
  }

  // الحصول على وقت الصلاة التالية
  DateTime getNextPrayerTime(PrayerTimes prayerTimes) {
    final now = DateTime.now();
    
    if (now.isBefore(prayerTimes.fajr)) {
      return prayerTimes.fajr;
    } else if (now.isBefore(prayerTimes.sunrise)) {
      return prayerTimes.sunrise;
    } else if (now.isBefore(prayerTimes.dhuhr)) {
      return prayerTimes.dhuhr;
    } else if (now.isBefore(prayerTimes.asr)) {
      return prayerTimes.asr;
    } else if (now.isBefore(prayerTimes.maghrib)) {
      return prayerTimes.maghrib;
    } else if (now.isBefore(prayerTimes.isha)) {
      return prayerTimes.isha;
    } else {
      // إذا كان الوقت بعد العشاء، نعيد الفجر في اليوم التالي
      return prayerTimes.fajr.add(Duration(days: 1));
    }
  }

  // حساب الوقت المتبقي للصلاة التالية
  Duration getTimeUntilNextPrayer(PrayerTimes prayerTimes) {
    final nextPrayer = getNextPrayerTime(prayerTimes);
    return nextPrayer.difference(DateTime.now());
  }

  // التحقق من وجود تداخل مع أوقات النوم
  bool hasConflictWithSleepTimes(PrayerTimes prayerTimes, SleepSettings sleepSettings) {
    if (!sleepSettings.enabled) return false;
    
    final now = DateTime.now();
    final sleepStart = sleepSettings.sleepStart.toDateTime(now);
    final sleepEnd = sleepSettings.sleepEnd.toDateTime(now);
    
    // إذا كان وقت النوم يتجاوز منتصف الليل
    if (sleepStart.isAfter(sleepEnd)) {
      sleepEnd.add(Duration(days: 1));
    }
    
    // التحقق من التداخل مع أوقات الصلاة
    final prayerTimesList = [
      prayerTimes.fajr,
      prayerTimes.dhuhr,
      prayerTimes.asr,
      prayerTimes.maghrib,
      prayerTimes.isha,
    ];

    for (DateTime prayerTime in prayerTimesList) {
      if (prayerTime.isAfter(sleepStart) && prayerTime.isBefore(sleepEnd)) {
        return true;
      }
    }
    
    return false;
  }

  // الحصول على اقتراحات للجدولة
  List<String> getSchedulingSuggestions(PrayerTimes prayerTimes, SleepSettings sleepSettings) {
    final suggestions = <String>[];
    
    // اقتراحات بناءً على أوقات الصلاة
    final now = DateTime.now();
    
    if (now.isBefore(prayerTimes.fajr)) {
      suggestions.add('وقت مثالي للمهام التي تتطلب تركيزاً عالياً');
    } else if (now.isAfter(prayerTimes.fajr) && now.isBefore(prayerTimes.dhuhr)) {
      suggestions.add('وقت جيد للمهام الإبداعية والقراءة');
    } else if (now.isAfter(prayerTimes.dhuhr) && now.isBefore(prayerTimes.asr)) {
      suggestions.add('وقت مثالي للمهام الإدارية والاجتماعات');
    } else if (now.isAfter(prayerTimes.asr) && now.isBefore(prayerTimes.maghrib)) {
      suggestions.add('وقت جيد للمهام التي لا تتطلب تركيزاً عالياً');
    } else if (now.isAfter(prayerTimes.maghrib) && now.isBefore(prayerTimes.isha)) {
      suggestions.add('وقت مناسب للمهام العائلية والشخصية');
    } else {
      suggestions.add('وقت مناسب للمراجعة والتخطيط للغد');
    }
    
    // اقتراحات بناءً على أوقات النوم
    if (sleepSettings.enabled) {
      final sleepStart = sleepSettings.sleepStart.toDateTime(now);
      final sleepEnd = sleepSettings.sleepEnd.toDateTime(now);
      
      if (now.isAfter(sleepStart) || now.isBefore(sleepEnd)) {
        suggestions.add('حان وقت النوم. تجنب المهام التي تتطلب تركيزاً عالياً');
      }
    }
    
    return suggestions;
  }
}

// فئة أوقات الصلاة
class PrayerTimes {
  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final String city;
  final String country;
  final double latitude;
  final double longitude;

  PrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  // تحويل إلى Map للحفظ في قاعدة البيانات
  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'fajr': fajr.toIso8601String(),
      'sunrise': sunrise.toIso8601String(),
      'dhuhr': dhuhr.toIso8601String(),
      'asr': asr.toIso8601String(),
      'maghrib': maghrib.toIso8601String(),
      'isha': isha.toIso8601String(),
      'city': city,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // إنشاء من Map
  factory PrayerTimes.fromMap(Map<String, dynamic> map) {
    return PrayerTimes(
      date: DateTime.parse(map['date']),
      fajr: DateTime.parse(map['fajr']),
      sunrise: DateTime.parse(map['sunrise']),
      dhuhr: DateTime.parse(map['dhuhr']),
      asr: DateTime.parse(map['asr']),
      maghrib: DateTime.parse(map['maghrib']),
      isha: DateTime.parse(map['isha']),
      city: map['city'] ?? '',
      country: map['country'] ?? '',
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
    );
  }

  // الحصول على جميع أوقات الصلاة كقائمة
  List<Map<String, dynamic>> getAllPrayerTimes() {
    return [
      {'name': 'الفجر', 'time': fajr, 'arabic': 'الفجر'},
      {'name': 'الشروق', 'time': sunrise, 'arabic': 'الشروق'},
      {'name': 'الظهر', 'time': dhuhr, 'arabic': 'الظهر'},
      {'name': 'العصر', 'time': asr, 'arabic': 'العصر'},
      {'name': 'المغرب', 'time': maghrib, 'arabic': 'المغرب'},
      {'name': 'العشاء', 'time': isha, 'arabic': 'العشاء'},
    ];
  }

  // التحقق من وجود وقت صلاة في فترة معينة
  bool hasPrayerInPeriod(DateTime startTime, DateTime endTime) {
    final prayerTimesList = [fajr, dhuhr, asr, maghrib, isha];
    
    for (DateTime prayerTime in prayerTimesList) {
      if (prayerTime.isAfter(startTime) && prayerTime.isBefore(endTime)) {
        return true;
      }
    }
    
    return false;
  }

  // الحصول على أقرب وقت صلاة
  DateTime getNearestPrayerTime() {
    final now = DateTime.now();
    final prayerTimesList = [fajr, dhuhr, asr, maghrib, isha];
    
    DateTime nearest = prayerTimesList.first;
    Duration minDifference = now.difference(nearest).abs();
    
    for (DateTime prayerTime in prayerTimesList) {
      final difference = now.difference(prayerTime).abs();
      if (difference < minDifference) {
        minDifference = difference;
        nearest = prayerTime;
      }
    }
    
    return nearest;
  }
}

