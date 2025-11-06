# 🚀 دليل سريع: كيف تسحب بيانات خوادمك؟

## 📋 الخلاصة السريعة

لديك 3 طرق لسحب بيانات الخوادم:

1. **PowerShell Script** (الأسهل - Windows فقط) ⭐
2. **Manual Entry** (عبر Swagger UI)
3. **Custom Integration** (عبر API مباشرة)

---

## 🎯 الطريقة 1: PowerShell Script (موصى بها!)

### المتطلبات:
- ✅ Windows PowerShell 5.1+
- ✅ حساب Admin على الخوادم المستهدفة
- ✅ WMI/WinRM مفعّل على الخوادم
- ✅ Backend API يعمل

### الخطوات:

#### 1. شغّل Backend API
```powershell
cd backend\src\ServerInventory.API
dotnet run
```

#### 2. افتح PowerShell كـ Admin

#### 3. استخدم Script

**خيار A: من Active Directory (الأفضل!)**
```powershell
cd scripts
.\Discover-WindowsServers.ps1 -UseActiveDirectory
```

**خيار B: قائمة محددة من الخوادم**
```powershell
.\Discover-WindowsServers.ps1 -ComputerNames "SERVER01","SERVER02","SERVER03"
```

**خيار C: من OU محدد في AD**
```powershell
.\Discover-WindowsServers.ps1 -UseActiveDirectory -SearchBase "OU=Servers,DC=company,DC=com"
```

### ما يحدث:
1. 🔍 Script يكتشف الخوادم
2. 📊 يجمع البيانات من كل خادم:
   - Hostname, FQDN
   - CPU, RAM, Disk
   - Operating System
   - Network Interfaces
   - وأكثر!
3. 📤 يرسل البيانات للـ API
4. ✅ تظهر في Dashboard!

### مثال على Output:
```
╔════════════════════════════════════════════╗
║   Server Discovery & Inventory Script    ║
╚════════════════════════════════════════════╝

🔍 Discovering servers from Active Directory...
✅ Found 25 servers in AD

📋 Processing 25 servers...

  📊 Collecting data from SERVER01...
  ✅ Data collected successfully
  ✅ Sent to API successfully (ID: abc-123)

  📊 Collecting data from SERVER02...
  ✅ Data collected successfully
  ✅ Sent to API successfully (ID: def-456)

...

╔════════════════════════════════════════════╗
║              Summary Report               ║
╠════════════════════════════════════════════╣
║  Total Servers:                        25 ║
║  ✅ Success:                            23 ║
║  ❌ Failed:                              2 ║
╚════════════════════════════════════════════╝
```

---

## 🎯 الطريقة 2: Manual Entry (Swagger UI)

### الخطوات:

1. **افتح Swagger:**
   ```
   http://localhost:5000/swagger
   ```

2. **اذهب لـ POST /api/v1/servers**

3. **اضغط "Try it out"**

4. **أدخل بيانات الخادم:**
   ```json
   {
     "hostname": "WEB-SERVER-01",
     "fqdn": "web01.company.local",
     "serverType": 0,
     "environment": 3,
     "status": 0
   }
   ```

5. **اضغط "Execute"**

6. **✅ تم! افتح Dashboard لرؤية الخادم**

---

## 🎯 الطريقة 3: Custom Integration

### مثال PowerShell بسيط:

```powershell
$server = @{
    hostname = "SERVER01"
    fqdn = "server01.company.local"
    serverType = 0
    environment = 3
    status = 0
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5000/api/v1/servers" `
    -Method POST `
    -Body $server `
    -ContentType "application/json"
```

### مثال Python:

```python
import requests

server = {
    "hostname": "SERVER01",
    "fqdn": "server01.company.local",
    "serverType": 0,
    "environment": 3,
    "status": 0
}

response = requests.post(
    "http://localhost:5000/api/v1/servers",
    json=server
)

print(f"✅ Server added: {response.json()['id']}")
```

### مثال cURL:

```bash
curl -X POST http://localhost:5000/api/v1/servers \
  -H "Content-Type: application/json" \
  -d '{
    "hostname": "SERVER01",
    "fqdn": "server01.company.local",
    "serverType": 0,
    "environment": 3,
    "status": 0
  }'
```

---

## 🔧 تكوين WinRM (إذا لم يكن مفعّل)

على كل خادم تريد اكتشافه، شغّل PowerShell كـ Admin:

```powershell
# تفعيل WinRM
Enable-PSRemoting -Force

# السماح للأجهزة في شبكتك
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "10.0.0.*" -Force

# إعادة تشغيل الخدمة
Restart-Service WinRM
```

---

## 📊 بعد السحب

1. **افتح Dashboard:**
   ```
   http://localhost:3000/dashboard
   ```

2. **شاهد الإحصائيات:**
   - إجمالي الخوادم
   - خوادم بدون مسؤول
   - خوادم بدون حماية
   - وأكثر!

3. **شاهد قائمة الخوادم:**
   ```
   http://localhost:3000/servers
   ```

4. **ابحث وفلتر:**
   - بحث بالاسم
   - فلتر بالبيئة
   - فلتر بالحالة

---

## 🔄 جدولة Discovery التلقائي

### استخدم Task Scheduler:

1. افتح Task Scheduler
2. Create Basic Task
3. Name: "Server Discovery"
4. Trigger: Daily at 2:00 AM
5. Action: Start a program
6. Program: `powershell.exe`
7. Arguments: 
   ```
   -File "C:\path\to\Discover-WindowsServers.ps1" -UseActiveDirectory
   ```

### أو استخدم Scheduled Job:

```powershell
$trigger = New-JobTrigger -Daily -At "2:00AM"
$options = New-ScheduledJobOption -RunElevated

Register-ScheduledJob -Name "ServerDiscovery" `
    -Trigger $trigger `
    -ScheduledJobOption $options `
    -ScriptBlock {
        Set-Location "C:\path\to\project"
        .\scripts\Discover-WindowsServers.ps1 -UseActiveDirectory
    }
```

---

## ❓ Troubleshooting

### المشكلة: "Access Denied"
**الحل:** تأكد أنك تشغل PowerShell كـ Admin وحسابك له صلاحيات

### المشكلة: "Cannot connect to server"
**الحل:** 
1. تأكد WinRM مفعّل على الخادم
2. تأكد Firewall يسمح بـ WinRM (Port 5985)
3. اختبر: `Test-WSMan -ComputerName SERVER01`

### المشكلة: "API connection failed"
**الحل:** 
1. تأكد Backend API يعمل
2. اختبر: `Invoke-WebRequest http://localhost:5000/swagger`

### المشكلة: "No servers found in AD"
**الحل:** 
1. تأكد حسابك له صلاحيات قراءة AD
2. جرب `-SearchBase` محدد
3. اختبر LDAP query يدوياً

---

## 📞 المساعدة

للمزيد من المعلومات:
- `docs/DISCOVERY_GUIDE.md` - دليل تفصيلي
- `http://localhost:5000/swagger` - API Documentation
- PowerShell Script Comments - شرح داخلي

---

## ✨ نصائح احترافية

1. **ابدأ بخوادم قليلة:**
   ```powershell
   .\Discover-WindowsServers.ps1 -ComputerNames "SERVER01"
   ```

2. **اختبر الاتصال أولاً:**
   ```powershell
   Test-Connection SERVER01
   Test-WSMan SERVER01
   ```

3. **استخدم AD للأعداد الكبيرة:**
   - أسرع وأكثر كفاءة
   - لا تحتاج قوائم يدوية

4. **جدول التحديثات:**
   - يومياً في وقت قليل الاستخدام
   - تحديثات دورية تلقائية

5. **راقب الأخطاء:**
   - تحقق من Summary Report
   - تابع الخوادم الفاشلة

---

## 🎉 مبروك!

الآن عندك نظام كامل لإدارة جرد الخوادم!

**التالي:**
- 📊 شاهد Dashboard
- 📋 استعرض Servers List
- 🔍 ابحث وفلتر
- 📈 شاهد التقارير
- 🔄 جدول التحديثات

**استمتع بنظامك! 🚀**
