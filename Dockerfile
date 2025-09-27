# استخدام صورة Flutter الرسمية
FROM ghcr.io/cirruslabs/flutter:stable AS build

# تعيين مجلد العمل
WORKDIR /app

# نسخ ملفات المشروع
COPY . .

# تثبيت التبعيات
RUN flutter pub get

# بناء التطبيق للويب
RUN flutter build web --release --web-renderer html

# استخدام صورة nginx للخدمة
FROM nginx:alpine

# نسخ الملفات المبنية
COPY --from=build /app/build/web /usr/share/nginx/html

# نسخ ملف التكوين المخصص
COPY nginx.conf /etc/nginx/nginx.conf

# فتح المنفذ 80
EXPOSE 80

# تشغيل nginx
CMD ["nginx", "-g", "daemon off;"]

