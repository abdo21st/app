# دليل نشر تطبيق إدارة المهام

## المتطلبات

### على السيرفر المحلي:
- Docker
- Docker Compose
- Git

### على VPS:
- Ubuntu 20.04+ أو CentOS 7+
- Docker
- Docker Compose
- Nginx (اختياري للبروكسي العكسي)
- SSL Certificate (للتشفير)

## خطوات النشر

### 1. إعداد السيرفر

```bash
# تحديث النظام
sudo apt update && sudo apt upgrade -y

# تثبيت Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# إضافة المستخدم إلى مجموعة docker
sudo usermod -aG docker $USER

# تثبيت Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# إعادة تشغيل الجلسة
newgrp docker
```

### 2. رفع الملفات إلى السيرفر

```bash
# نسخ الملفات إلى السيرفر
scp -r . user@your-server-ip:/home/user/task-manager-app/

# أو استخدام Git
git clone https://github.com/your-username/task-manager-app.git
cd task-manager-app
```

### 3. تشغيل التطبيق

```bash
# جعل سكريبت النشر قابل للتنفيذ
chmod +x deploy.sh

# تشغيل سكريبت النشر
./deploy.sh
```

### 4. إعداد Nginx (اختياري)

```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    location / {
        proxy_pass http://localhost:80;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### 5. إعداد SSL (HTTPS)

```bash
# تثبيت Certbot
sudo apt install certbot python3-certbot-nginx

# الحصول على شهادة SSL
sudo certbot --nginx -d your-domain.com
```

## إدارة التطبيق

### عرض السجلات
```bash
docker-compose logs -f
```

### إيقاف التطبيق
```bash
docker-compose down
```

### إعادة تشغيل التطبيق
```bash
docker-compose restart
```

### تحديث التطبيق
```bash
git pull
./deploy.sh
```

### النسخ الاحتياطي
```bash
# نسخ احتياطي للبيانات
docker-compose exec postgres pg_dump -U task_user task_manager > backup.sql

# استعادة النسخة الاحتياطية
docker-compose exec -T postgres psql -U task_user task_manager < backup.sql
```

## مراقبة الأداء

### عرض استخدام الموارد
```bash
docker stats
```

### مراقبة السجلات
```bash
# سجلات التطبيق
docker-compose logs task-manager-app

# سجلات قاعدة البيانات
docker-compose logs postgres

# سجلات Redis
docker-compose logs redis
```

## استكشاف الأخطاء

### مشاكل شائعة:

1. **التطبيق لا يعمل:**
   ```bash
   docker-compose ps
   docker-compose logs
   ```

2. **مشاكل في قاعدة البيانات:**
   ```bash
   docker-compose exec postgres psql -U task_user -d task_manager
   ```

3. **مشاكل في الشبكة:**
   ```bash
   docker network ls
   docker network inspect app_network
   ```

## الأمان

### إعدادات الأمان الموصى بها:

1. **تغيير كلمات المرور الافتراضية**
2. **إعداد جدار الحماية**
3. **تحديث النظام بانتظام**
4. **مراقبة السجلات**
5. **نسخ احتياطي منتظم**

### جدار الحماية:
```bash
# إعداد UFW
sudo ufw enable
sudo ufw allow 22
sudo ufw allow 80
sudo ufw allow 443
```

## الدعم

للحصول على المساعدة:
- تحقق من السجلات: `docker-compose logs`
- راجع التوثيق: [Flutter Web Deployment](https://flutter.dev/docs/deployment/web)
- تواصل مع فريق الدعم

