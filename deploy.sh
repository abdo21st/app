#!/bin/bash

# سكريبت نشر تطبيق إدارة المهام
echo "🚀 بدء عملية النشر..."

# التحقق من وجود Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker غير مثبت. يرجى تثبيت Docker أولاً."
    exit 1
fi

# التحقق من وجود Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose غير مثبت. يرجى تثبيت Docker Compose أولاً."
    exit 1
fi

# إيقاف الحاويات الموجودة
echo "🛑 إيقاف الحاويات الموجودة..."
docker-compose down

# حذف الصور القديمة
echo "🗑️ حذف الصور القديمة..."
docker image prune -f

# بناء الصور الجديدة
echo "🔨 بناء الصور الجديدة..."
docker-compose build --no-cache

# تشغيل التطبيق
echo "▶️ تشغيل التطبيق..."
docker-compose up -d

# التحقق من حالة التطبيق
echo "🔍 التحقق من حالة التطبيق..."
sleep 10

if docker-compose ps | grep -q "Up"; then
    echo "✅ تم نشر التطبيق بنجاح!"
    echo "🌐 التطبيق متاح على: http://your-domain.com"
    echo "📊 لعرض السجلات: docker-compose logs -f"
    echo "🛑 لإيقاف التطبيق: docker-compose down"
else
    echo "❌ فشل في نشر التطبيق. تحقق من السجلات:"
    docker-compose logs
    exit 1
fi

