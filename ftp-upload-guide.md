# دليل رفع الملفات عبر FTP

## الطريقة 1: استخدام FileZilla (واجهة رسومية)

1. **حمل FileZilla من: https://filezilla-project.org/**
2. **اتصل بالسيرفر:**
   - Host: 102.213.180.7
   - Port: 21
   - Username: [اسم المستخدم]
   - Password: [كلمة المرور]
3. **انتقل إلى مجلد `/opt/task-manager-app`**
4. **اسحب الملفات من الكمبيوتر إلى السيرفر**

## الطريقة 2: استخدام PowerShell FTP

```powershell
# الاتصال بـ FTP
$ftp = [System.Net.FtpWebRequest]::Create("ftp://102.213.180.7/opt/task-manager-app/")
$ftp.Credentials = New-Object System.Net.NetworkCredential("username", "password")
$ftp.Method = [System.Net.WebRequestMethods+Ftp]::UploadFile

# رفع ملف
$file = "C:\Users\phabd\OneDrive\Desktop\مشاريع\app\Dockerfile"
$ftp.UploadFile($file)
```

## الطريقة 3: استخدام WinSCP

1. **حمل WinSCP من: https://winscp.net/**
2. **اتصل بالسيرفر:**
   - Host name: 102.213.180.7
   - Port: 21
   - User name: [اسم المستخدم]
   - Password: [كلمة المرور]
3. **انسخ الملفات**

## الطريقة 4: استخدام لوحة التحكم

1. **ادخل إلى لوحة تحكم الاستضافة**
2. **استخدم File Manager**
3. **أنشئ مجلد `/opt/task-manager-app`**
4. **ارفع الملفات عبر واجهة الرفع**

