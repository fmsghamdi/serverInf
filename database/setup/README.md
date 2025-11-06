# 🗄️ تعليمات إنشاء قاعدة البيانات

## الطريقة الأولى: SQL Server Management Studio (موصى بها)

1. افتح **SQL Server Management Studio (SSMS)**

2. اتصل بـ SQL Server:
   - Server name: `localhost` أو `(localdb)\MSSQLLocalDB`
   - Authentication: Windows Authentication

3. افتح ملف SQL:
   - File → Open → File
   - اختر: `database/setup/quick_setup.sql`

4. شغّل السكريبت:
   - اضغط F5 أو Execute
   - انتظر حتى يظهر: "Database setup completed successfully!"

## الطريقة الثانية: Command Line (sqlcmd)

```bash
sqlcmd -S localhost -E -i "database/setup/quick_setup.sql"
```

## الطريقة الثالثة: PowerShell

```powershell
# من المجلد الرئيسي للمشروع
Invoke-Sqlcmd -ServerInstance "localhost" -InputFile "database\setup\quick_setup.sql"
```

## ✅ التحقق من النجاح

بعد التشغيل، تحقق من:

```sql
USE ServerInventoryDB;

-- عرض الجداول
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES;

-- عرض الخوادم
SELECT * FROM Servers;

-- عرض الإحصائيات
SELECT COUNT(*) AS TotalServers FROM Servers;
SELECT COUNT(*) AS ServersWithoutOwner FROM Servers WHERE OwnerId IS NULL;
SELECT COUNT(*) AS ServersWithoutEDR FROM Servers s 
LEFT JOIN EDRStatus e ON s.Id = e.ServerId 
WHERE e.Id IS NULL OR e.IsInstalled = 0;
```

## 📦 البيانات التجريبية المدرجة

- ✅ 5 Servers (2 Physical, 3 Virtual)
- ✅ 3 Locations
- ✅ 3 Owners
- ✅ 5 Tags
- ✅ Hardware, OS, EDR data للخوادم

## ⚠️ ملاحظات

- هذا السكريبت سيحذف قاعدة البيانات إذا كانت موجودة مسبقاً
- مناسب لبيئة التطوير فقط
- للإنتاج، استخدم Migrations بدلاً من ذلك
