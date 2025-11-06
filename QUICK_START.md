# 🚀 دليل البدء السريع
## Server Inventory Management System

هذا الدليل السريع سيساعدك على البدء بالمشروع في خطوات بسيطة.

---

## 📋 المتطلبات الأساسية

### للـ Backend:
- ✅ .NET 8.0 SDK
- ✅ SQL Server 2019+ أو SQL Server Express
- ✅ Visual Studio 2022 أو VS Code + C# Extension

### للـ Frontend:
- ✅ Node.js 18+ و npm/yarn
- ✅ VS Code (مستحسن)

### اختياري:
- Docker Desktop (للتشغيل بـ Docker)
- Git

---

## 🎯 البدء السريع (5 دقائق)

### الخطوة 1: استنساخ المشروع

```bash
# إذا كان المشروع على Git
git clone <repository-url>
cd serverInf

# أو إذا كان لديك المجلد محلياً
cd serverInf
```

### الخطوة 2: إعداد قاعدة البيانات

```bash
# افتح SQL Server Management Studio أو استخدم sqlcmd
sqlcmd -S localhost -E

# أنشئ قاعدة بيانات جديدة
CREATE DATABASE ServerInventoryDB;
GO

# شغّل السكريبتات
USE ServerInventoryDB;
GO
-- قم بتشغيل محتوى database/schemas/01_create_tables.sql
-- ثم database/schemas/02_create_indexes.sql
```

### الخطوة 3: إعداد Backend

```bash
cd backend

# استعادة الحزم
dotnet restore

# بناء المشروع
dotnet build

# تشغيل التطبيق
cd src/ServerInventory.API
dotnet run
```

Backend سيعمل على: `https://localhost:5001` و `http://localhost:5000`

### الخطوة 4: إعداد Frontend

```bash
# في terminal جديد
cd frontend

# تثبيت الحزم
npm install
# أو
yarn install

# تشغيل التطبيق
npm run dev
# أو
yarn dev
```

Frontend سيعمل على: `http://localhost:3000`

---

## 🐳 التشغيل باستخدام Docker (البديل الأسرع)

```bash
# في المجلد الرئيسي للمشروع
docker-compose up -d

# للتحقق من الحالة
docker-compose ps

# لإيقاف الخدمات
docker-compose down
```

**الخدمات ستعمل على:**
- Backend API: http://localhost:5000
- Frontend: http://localhost:3000
- SQL Server: localhost:1433
- Redis: localhost:6379

---

## 📝 الإعدادات الأساسية

### Backend Configuration

قم بتحديث `appsettings.json` في `backend/src/ServerInventory.API/`:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=ServerInventoryDB;Trusted_Connection=True;TrustServerCertificate=True;"
  },
  "Jwt": {
    "Key": "your-super-secret-key-minimum-32-characters-long",
    "Issuer": "ServerInventory",
    "Audience": "ServerInventoryUsers",
    "ExpireMinutes": 60
  },
  "Redis": {
    "Configuration": "localhost:6379"
  }
}
```

### Frontend Configuration

أنشئ `.env.local` في مجلد `frontend/`:

```env
NEXT_PUBLIC_API_URL=http://localhost:5000/api/v1
NEXT_PUBLIC_APP_NAME=Server Inventory
```

---

## 🧪 اختبار النظام

### 1. اختبار Backend API

```bash
# باستخدام curl
curl http://localhost:5000/api/v1/health

# أو افتح المتصفح على
http://localhost:5000/swagger
```

### 2. اختبار Frontend

افتح المتصفح على:
```
http://localhost:3000
```

---

## 📦 هيكل المشروع

```
serverInf/
├── backend/
│   ├── ServerInventory.sln           # Visual Studio Solution
│   └── src/
│       ├── ServerInventory.Domain/    # ✅ جاهز (19 ملف)
│       ├── ServerInventory.Application/  # ⏳ يحتاج تطوير
│       ├── ServerInventory.Infrastructure/  # ⏳ يحتاج تطوير
│       └── ServerInventory.API/       # ⏳ يحتاج تطوير
│
├── frontend/
│   ├── package.json                   # ✅ جاهز
│   ├── app/                          # يحتاج إنشاء
│   ├── components/                   # يحتاج إنشاء
│   └── lib/                          # يحتاج إنشاء
│
├── database/
│   └── schemas/                      # ✅ جاهز (SQL scripts)
│
├── docs/                             # ✅ جاهز (10 ملفات)
│   ├── architecture/
│   ├── api/
│   ├── MVP_DEVELOPMENT_PLAN.md
│   └── DEVELOPMENT_GUIDE.md
│
└── docker-compose.yml                # ✅ جاهز
```

---

## 🔧 الخطوات التالية للتطوير

### 1. إكمال Application Layer (3-5 أيام)

```bash
cd backend/src/ServerInventory.Application

# أنشئ المجلدات
mkdir Commands Queries DTOs Validators Mappings

# ابدأ بإنشاء Server Commands/Queries
```

**الملفات المطلوبة:**
- Commands/Servers/CreateServerCommand.cs
- Commands/Servers/CreateServerCommandHandler.cs
- Commands/Servers/CreateServerCommandValidator.cs
- Queries/Servers/GetAllServersQuery.cs
- Queries/Servers/GetAllServersQueryHandler.cs
- DTOs/ServerDto.cs
- Mappings/MappingProfile.cs

### 2. إكمال Infrastructure Layer (5-7 أيام)

```bash
cd backend/src/ServerInventory.Infrastructure

# أنشئ المجلدات
mkdir Data Data/Configurations Repositories Services
```

**الملفات المطلوبة:**
- Data/ApplicationDbContext.cs
- Data/Configurations/ServerConfiguration.cs
- Repositories/ServerRepository.cs
- Repositories/UnitOfWork.cs

**أنشئ Migration:**
```bash
cd backend/src/ServerInventory.Infrastructure
dotnet ef migrations add InitialCreate --startup-project ../ServerInventory.API
dotnet ef database update --startup-project ../ServerInventory.API
```

### 3. إكمال API Layer (3-5 أيام)

**الملفات المطلوبة:**
- Controllers/ServersController.cs
- Controllers/OwnersController.cs
- Controllers/DashboardController.cs
- Middleware/ErrorHandlingMiddleware.cs
- Program.cs
- appsettings.json

### 4. إكمال Frontend (7-10 أيام)

```bash
cd frontend

# تثبيت shadcn/ui
npx shadcn-ui@latest init

# إضافة components
npx shadcn-ui@latest add button
npx shadcn-ui@latest add card
npx shadcn-ui@latest add table
npx shadcn-ui@latest add dialog
npx shadcn-ui@latest add form
```

**المجلدات المطلوبة:**
- app/(dashboard)/page.tsx
- app/(dashboard)/servers/page.tsx
- components/dashboard/
- components/servers/
- lib/api.ts

---

## 📚 المراجع المفيدة

### التوثيق
- 📖 [DEVELOPMENT_GUIDE.md](docs/DEVELOPMENT_GUIDE.md) - دليل تطوير شامل
- 📐 [SYSTEM_DESIGN.md](docs/architecture/SYSTEM_DESIGN.md) - التصميم المعماري
- 🔌 [API_DOCUMENTATION.md](docs/api/API_DOCUMENTATION.md) - توثيق API
- 📅 [MVP_DEVELOPMENT_PLAN.md](docs/MVP_DEVELOPMENT_PLAN.md) - خطة التطوير

### قاعدة البيانات
- 🗄️ [01_create_tables.sql](database/schemas/01_create_tables.sql)
- 📊 [02_create_indexes.sql](database/schemas/02_create_indexes.sql)

---

## 🆘 حل المشاكل الشائعة

### مشكلة: لا يمكن الاتصال بـ SQL Server

```bash
# تحقق من أن SQL Server يعمل
# Windows:
services.msc  # ابحث عن SQL Server

# أو استخدم Docker SQL Server
docker run -e "ACCEPT_EULA=Y" -e "SA_PASSWORD=YourStrong@Passw0rd" -p 1433:1433 -d mcr.microsoft.com/mssql/server:2022-latest
```

### مشكلة: Backend لا يعمل

```bash
# تحقق من .NET SDK
dotnet --version  # يجب أن يكون 8.0.x

# نظف وأعد البناء
cd backend
dotnet clean
dotnet build
```

### مشكلة: Frontend لا يعمل

```bash
# احذف node_modules وأعد التثبيت
cd frontend
rm -rf node_modules package-lock.json
npm install

# أو
yarn install
```

---

## 📞 الدعم

للمزيد من المعلومات:
- 📧 راجع [DEVELOPMENT_GUIDE.md](docs/DEVELOPMENT_GUIDE.md)
- 🐛 للمشاكل: أنشئ Issue
- 💬 للأسئلة: راجع التوثيق

---

## ✅ Checklist للبدء

- [ ] تثبيت المتطلبات الأساسية
- [ ] إنشاء قاعدة البيانات
- [ ] تشغيل SQL Scripts
- [ ] تكوين appsettings.json
- [ ] تشغيل Backend (dotnet run)
- [ ] تثبيت npm packages
- [ ] تكوين .env.local
- [ ] تشغيل Frontend (npm run dev)
- [ ] فتح Swagger (http://localhost:5000/swagger)
- [ ] فتح Frontend (http://localhost:3000)

---

**تم إعداده بواسطة:** فريق التطوير  
**آخر تحديث:** 28 أكتوبر 2025  
**الإصدار:** 1.0

🎉 **مبروك! أنت جاهز للبدء بالتطوير!**
