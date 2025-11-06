# Server Inventory Management System

نظام متكامل لإدارة وجرد الخوادم في بيئة تقنية المعلومات للمؤسسات.

## 📋 نظرة عامة

نظام Web-based شامل لإدارة جرد الخوادم (Physical & Virtual) مع:
- اكتشاف تلقائي للخوادم عبر WMI/WinRM/SSH/SNMP
- تتبع المالكين (Owners) والمسؤوليات
- مراقبة حالة الحماية (EDR Status)
- تكامل مع Active Directory و EDR و CMDB
- لوحة تحكم تفاعلية وتقارير شاملة

## 🏗️ المعمارية

```
├── backend/                    # .NET 8 Web API
│   ├── src/
│   │   ├── ServerInventory.API/          # Web API Layer
│   │   ├── ServerInventory.Application/  # Business Logic
│   │   ├── ServerInventory.Domain/       # Domain Models
│   │   ├── ServerInventory.Infrastructure/ # Data & External Services
│   │   └── ServerInventory.Shared/       # Common Utilities
│   └── tests/
├── frontend/                   # React + Next.js 14
│   ├── src/
│   │   ├── app/              # App Router
│   │   ├── components/       # React Components
│   │   ├── lib/             # Utilities & API Client
│   │   └── types/           # TypeScript Types
├── database/                  # Database Scripts
│   ├── migrations/
│   ├── schemas/
│   └── seed-data/
├── docs/                      # Documentation
│   ├── architecture/
│   ├── api/
│   └── deployment/
└── docker/                    # Docker Configuration
```

## 🚀 المميزات الرئيسية

### 1. اكتشاف الخوادم
- ✅ WMI/WinRM للخوادم Windows
- ✅ SSH للخوادم Linux
- ✅ SNMP للأجهزة الشبكية
- ✅ Agent اختياري للمراقبة المستمرة

### 2. إدارة البيانات
- ✅ ETL Pipeline للتوحيد والتطبيع
- ✅ De-duplication ذكي (MAC/IP/FQDN)
- ✅ Audit Trail شامل

### 3. التقارير والتحليلات
- ✅ Dashboard تفاعلي مع KPIs
- ✅ تقارير قابلة للتخصيص (PDF/Excel/CSV)
- ✅ Saved Views (No Owner, No EDR, Stale)
- ✅ Scheduled Reports

### 4. التكاملات
- ✅ Active Directory / LDAP
- ✅ EDR Platforms (CrowdStrike/Defender)
- ✅ CMDB / vCenter
- ✅ Email & Teams Notifications

### 5. الأمان والصلاحيات
- ✅ SSO (ADFS / Azure AD)
- ✅ RBAC (Admin, Engineer, Viewer)
- ✅ تشفير البيانات الحساسة

## 🛠️ التقنيات المستخدمة

### Backend
- .NET 8 (C#)
- Entity Framework Core 8
- SQL Server 2022
- Redis (Caching)
- Hangfire (Background Jobs)
- MediatR (CQRS)
- FluentValidation
- Serilog (Logging)

### Frontend
- Next.js 14 (App Router)
- React 18
- TypeScript
- Tailwind CSS
- Shadcn/UI
- TanStack Query
- Recharts
- React Table

### Infrastructure
- Docker & Docker Compose
- NGINX (Reverse Proxy)
- Azure AD (Authentication)
- SMTP Server (Notifications)

## 📦 التثبيت والتشغيل

### المتطلبات
- .NET 8 SDK
- Node.js 20+
- SQL Server 2022
- Redis (optional)
- Docker (optional)

### خطوات التثبيت

1. **Clone Repository**
```bash
git clone <repository-url>
cd serverInf
```

2. **Backend Setup**
```bash
cd backend/src/ServerInventory.API
dotnet restore
dotnet ef database update
dotnet run
```

3. **Frontend Setup**
```bash
cd frontend
npm install
npm run dev
```

4. **Docker Compose (Recommended)**
```bash
docker-compose up -d
```

## 📊 لوحة التحكم (Dashboard)

### مؤشرات الأداء الرئيسية (KPIs)
- إجمالي عدد الخوادم
- خوادم بدون Owner
- خوادم بدون EDR
- خوادم غير نشطة (Stale)
- معدل التوافق الأمني

### Saved Views
- **No Owner**: خوادم بدون مسؤول محدد
- **No EDR**: خوادم غير محمية
- **Stale**: خوادم لم يتم تحديثها منذ 30+ يوم
- **Critical**: خوادم في حالة حرجة
- **Decommissioned**: خوادم تم إيقافها

## 📈 التقارير

### تقارير جاهزة
1. قائمة الخوادم حسب Owner
2. قائمة الخوادم بدون حماية
3. قائمة الخوادم بدون مسؤول
4. قائمة الخوادم المتوقفة
5. تحليل حسب نظام التشغيل
6. تحليل حسب القسم (Department)
7. تحليل البنية التحتية الحرجة

### تنسيقات التصدير
- PDF (تقارير تقديمية)
- Excel (تحليل متقدم)
- CSV (استيراد/تصدير)

## 🔔 التنبيهات

### أنواع التنبيهات
- خادم جديد تم اكتشافه
- خادم بدون Owner لأكثر من 7 أيام
- EDR غير مثبت أو متوقف
- خادم لم يتم تحديثه منذ 30 يوم
- تغييرات حرجة على الخوادم

### قنوات الإشعارات
- Email
- Microsoft Teams
- Webhooks

## 👥 المستخدمون والأدوار

### Admin
- إدارة كاملة للنظام
- إدارة المستخدمين والصلاحيات
- تكوين التكاملات
- عرض Audit Logs

### IT Engineer
- إضافة/تعديل الخوادم
- تعيين Owners
- تشغيل Discovery Jobs
- إنشاء التقارير

### Security Officer
- مراقبة EDR Status
- إدارة Compliance Checks
- عرض التقارير الأمنية

### Manager / Viewer
- عرض Dashboard
- عرض التقارير
- تلقي التنبيهات

## 🔐 الأمان

- Single Sign-On (SSO) مع Azure AD
- Role-Based Access Control (RBAC)
- تشفير البيانات (AES-256)
- Audit Logging شامل
- API Rate Limiting
- HTTPS Only
- Secure Password Storage

## 📚 الوثائق

- [Architecture Documentation](docs/architecture/README.md)
- [API Documentation](docs/api/README.md)
- [Database Schema](docs/database/README.md)
- [Deployment Guide](docs/deployment/README.md)
- [User Guide](docs/user-guide/README.md)

## 🧪 الاختبار

```bash
# Backend Tests
cd backend
dotnet test

# Frontend Tests
cd frontend
npm test

# Integration Tests
npm run test:e2e
```

## 📝 الترخيص

Internal Use Only - Proprietary Software

## 👨‍💻 المطورون

تم تطوير هذا النظام لإدارة البنية التحتية لتقنية المعلومات.

## 📞 الدعم

لأي استفسارات أو مشاكل تقنية، يرجى التواصل
