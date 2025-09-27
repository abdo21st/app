# دليل الإعداد والتشغيل

## متطلبات النظام

### متطلبات التطوير
- **Flutter SDK**: 3.0.0 أو أحدث
- **Dart SDK**: 3.0.0 أو أحدث
- **Android Studio**: 2022.1 أو أحدث
- **Xcode**: 14.0 أو أحدث (للتطوير على iOS)
- **Git**: 2.30 أو أحدث

### متطلبات النظام
- **Android**: API 21 (Android 5.0) أو أحدث
- **iOS**: iOS 11.0 أو أحدث
- **RAM**: 4GB على الأقل
- **Storage**: 2GB مساحة فارغة

## خطوات الإعداد

### 1. تثبيت Flutter
```bash
# تحميل Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# إضافة Flutter إلى PATH
export PATH="$PATH:`pwd`/flutter/bin"

# التحقق من التثبيت
flutter doctor
```

### 2. تثبيت التبعيات
```bash
# الانتقال إلى مجلد المشروع
cd task-manager-app

# تثبيت التبعيات
flutter pub get

# تشغيل التطبيق
flutter run
```

### 3. إعداد قاعدة البيانات
قاعدة البيانات تُنشأ تلقائياً عند أول تشغيل للتطبيق. لا حاجة لإعداد إضافي.

### 4. إعداد الأذونات

#### Android
تأكد من وجود الأذونات التالية في `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

#### iOS
تأكد من وجود الأذونات التالية في `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>يحتاج التطبيق إلى الوصول للكاميرا</string>
<key>NSMicrophoneUsageDescription</key>
<string>يحتاج التطبيق إلى الوصول للميكروفون</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>يحتاج التطبيق إلى الموقع لحساب أوقات الصلاة</string>
```

## التشغيل

### تشغيل التطبيق
```bash
# تشغيل على Android
flutter run

# تشغيل على iOS
flutter run -d ios

# تشغيل على الويب
flutter run -d web
```

### بناء التطبيق للإنتاج
```bash
# بناء APK للإنتاج
flutter build apk --release

# بناء App Bundle
flutter build appbundle --release

# بناء iOS
flutter build ios --release
```

## إعدادات التطبيق

### 1. إعدادات المستخدم
- **الاسم**: اسم المستخدم
- **البريد الإلكتروني**: للنسخ الاحتياطي
- **الموقع**: لحساب أوقات الصلاة
- **أوقات النوم**: لتجنب جدولة المهام

### 2. إعدادات الإشعارات
- **تذكيرات المهام**: تفعيل/إلغاء
- **التذكيرات اليومية**: ملخص يومي
- **تذكيرات الصلاة**: أوقات الصلاة
- **الرسائل التحفيزية**: رسائل تحفيزية

### 3. إعدادات الذكاء الاصطناعي
- **التعرف على النص**: من الصور
- **تحويل الكلام**: إلى نص
- **الاقتراحات الذكية**: اقتراحات مخصصة
- **تحليل الأنماط**: فهم عادات المستخدم

## استكشاف الأخطاء

### مشاكل شائعة

#### 1. خطأ في التبعيات
```bash
# تنظيف المشروع
flutter clean

# إعادة تثبيت التبعيات
flutter pub get

# إعادة تشغيل
flutter run
```

#### 2. مشاكل في قاعدة البيانات
```bash
# حذف قاعدة البيانات
rm -rf build/
flutter clean
flutter pub get
```

#### 3. مشاكل في الأذونات
- تأكد من منح الأذونات المطلوبة
- أعد تشغيل التطبيق
- تحقق من إعدادات الجهاز

#### 4. مشاكل في الشبكة
- تأكد من اتصال الإنترنت
- تحقق من إعدادات الجدار الناري
- اختبر API endpoints

### سجلات الأخطاء
```bash
# عرض سجلات Android
flutter logs

# عرض سجلات iOS
flutter logs --device-id ios
```

## الأداء

### تحسين الأداء
- استخدم `flutter run --profile` للاختبار
- راقب استخدام الذاكرة
- اختبر على أجهزة مختلفة
- استخدم Flutter Inspector

### نصائح الأداء
- تجنب rebuilds غير ضرورية
- استخدم const constructors
- قلل من حجم الصور
- استخدم lazy loading

## الاختبار

### تشغيل الاختبارات
```bash
# جميع الاختبارات
flutter test

# اختبارات محددة
flutter test test/widget_test.dart

# اختبارات التكامل
flutter test integration_test/
```

### أنواع الاختبارات
- **Unit Tests**: اختبار الدوال
- **Widget Tests**: اختبار واجهة المستخدم
- **Integration Tests**: اختبار التطبيق كاملاً

## النشر

### Google Play Store
```bash
# بناء App Bundle
flutter build appbundle --release

# رفع إلى Play Console
# اتبع دليل Google Play Console
```

### Apple App Store
```bash
# بناء iOS
flutter build ios --release

# رفع إلى App Store Connect
# اتبع دليل Apple Developer
```

## الصيانة

### التحديثات
- حدث Flutter SDK بانتظام
- حدث التبعيات
- راجع changelog
- اختبر التحديثات

### النسخ الاحتياطي
- احتفظ بنسخة من الكود
- احتفظ بنسخة من قاعدة البيانات
- اختبر استعادة البيانات
- وثق التغييرات

## الدعم

### الحصول على المساعدة
- **GitHub Issues**: للمشاكل التقنية
- **GitHub Discussions**: للمناقشات العامة
- **Email**: support@taskmanagerapp.com
- **Documentation**: [رابط الوثائق]

### الإبلاغ عن المشاكل
- اكتب وصفاً واضحاً
- أرفق لقطات الشاشة
- اذكر خطوات إعادة الإنتاج
- أرفق سجلات الأخطاء

---

**ملاحظة**: هذا الدليل يتم تحديثه بانتظام. يرجى مراجعة أحدث إصدار قبل البدء.

