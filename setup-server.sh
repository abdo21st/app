#!/bin/bash

# سكريبت إعداد السيرفر لتطبيق إدارة المهام
echo "🔧 بدء إعداد السيرفر..."

# التحقق من صلاحيات المدير
if [ "$EUID" -ne 0 ]; then
    echo "❌ يرجى تشغيل السكريبت بصلاحيات المدير (sudo)"
    exit 1
fi

# تحديث النظام
echo "📦 تحديث النظام..."
apt update && apt upgrade -y

# تثبيت الحزم المطلوبة
echo "📦 تثبيت الحزم المطلوبة..."
apt install -y curl wget git unzip software-properties-common apt-transport-https ca-certificates gnupg lsb-release

# تثبيت Docker
echo "🐳 تثبيت Docker..."
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
rm get-docker.sh

# إضافة المستخدم الحالي إلى مجموعة docker
echo "👤 إضافة المستخدم إلى مجموعة docker..."
usermod -aG docker $SUDO_USER

# تثبيت Docker Compose
echo "🐳 تثبيت Docker Compose..."
curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# إنشاء رابط رمزي
ln -sf /usr/local/bin/docker-compose /usr/bin/docker-compose

# تثبيت Nginx
echo "🌐 تثبيت Nginx..."
apt install -y nginx

# إعداد Nginx
echo "⚙️ إعداد Nginx..."
cat > /etc/nginx/sites-available/task-manager << EOF
server {
    listen 80;
    server_name _;
    
    location / {
        proxy_pass http://localhost:80;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# تفعيل الموقع
ln -sf /etc/nginx/sites-available/task-manager /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# إعادة تشغيل Nginx
systemctl restart nginx
systemctl enable nginx

# إعداد جدار الحماية
echo "🔥 إعداد جدار الحماية..."
ufw --force enable
ufw allow 22
ufw allow 80
ufw allow 443

# تثبيت Certbot للـ SSL
echo "🔒 تثبيت Certbot..."
apt install -y certbot python3-certbot-nginx

# إنشاء مجلد التطبيق
echo "📁 إنشاء مجلد التطبيق..."
mkdir -p /opt/task-manager-app
chown $SUDO_USER:$SUDO_USER /opt/task-manager-app

# إعداد خدمة التحديث التلقائي
echo "🔄 إعداد التحديث التلقائي..."
cat > /etc/systemd/system/task-manager-update.service << EOF
[Unit]
Description=Task Manager App Auto Update
After=network.target

[Service]
Type=oneshot
User=$SUDO_USER
WorkingDirectory=/opt/task-manager-app
ExecStart=/opt/task-manager-app/update.sh
EOF

cat > /etc/systemd/system/task-manager-update.timer << EOF
[Unit]
Description=Task Manager App Auto Update Timer
Requires=task-manager-update.service

[Timer]
OnCalendar=daily
Persistent=true

[Install]
WantedBy=timers.target
EOF

# تفعيل الخدمة
systemctl daemon-reload
systemctl enable task-manager-update.timer

# إنشاء سكريبت التحديث
cat > /opt/task-manager-app/update.sh << 'EOF'
#!/bin/bash
cd /opt/task-manager-app
git pull
./deploy.sh
EOF

chmod +x /opt/task-manager-app/update.sh

echo "✅ تم إعداد السيرفر بنجاح!"
echo ""
echo "📋 الخطوات التالية:"
echo "1. أعد تشغيل الجلسة: newgrp docker"
echo "2. انسخ ملفات التطبيق إلى: /opt/task-manager-app"
echo "3. شغل: ./deploy.sh"
echo ""
echo "🔧 أوامر مفيدة:"
echo "- عرض حالة Docker: docker ps"
echo "- عرض سجلات التطبيق: docker-compose logs -f"
echo "- إيقاف التطبيق: docker-compose down"
echo "- إعادة تشغيل التطبيق: docker-compose restart"

