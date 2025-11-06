import Link from 'next/link';

export default function Home() {
  return (
    <main className="min-h-screen bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700">
      {/* Hero Section */}
      <div className="container mx-auto px-4 py-20">
        <div className="text-center text-white mb-16">
          <div className="text-6xl mb-6 animate-bounce">🖥️</div>
          <h1 className="text-5xl md:text-6xl font-bold mb-6">
            Server Inventory Management
          </h1>
          <p className="text-xl md:text-2xl mb-4 opacity-90">
            نظام إدارة جرد الخوادم للمؤسسات
          </p>
          <p className="text-lg opacity-75 max-w-2xl mx-auto">
            نظام متكامل لإدارة ومراقبة جميع الخوادم في مؤسستك مع تقارير مفصلة وإحصائيات حية
          </p>
        </div>

        {/* Quick Links */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-8 max-w-5xl mx-auto mb-16">
          <Link
            href="/dashboard"
            className="bg-white rounded-2xl shadow-2xl p-8 hover:scale-105 transition-transform duration-300 group"
          >
            <div className="text-5xl mb-4 group-hover:scale-110 transition-transform">📊</div>
            <h3 className="text-2xl font-bold text-gray-800 mb-3">لوحة التحكم</h3>
            <p className="text-gray-600 mb-4">
              إحصائيات شاملة ومؤشرات الأداء الرئيسية
            </p>
            <div className="text-blue-600 font-semibold flex items-center">
              اذهب للوحة التحكم
              <span className="mr-2">←</span>
            </div>
          </Link>

          <Link
            href="/servers"
            className="bg-white rounded-2xl shadow-2xl p-8 hover:scale-105 transition-transform duration-300 group"
          >
            <div className="text-5xl mb-4 group-hover:scale-110 transition-transform">�</div>
            <h3 className="text-2xl font-bold text-gray-800 mb-3">قائمة الخوادم</h3>
            <p className="text-gray-600 mb-4">
              عرض وإدارة جميع الخوادم مع بحث متقدم
            </p>
            <div className="text-blue-600 font-semibold flex items-center">
              عرض جميع الخوادم
              <span className="mr-2">←</span>
            </div>
          </Link>

          <a
            href="http://localhost:5000/swagger"
            target="_blank"
            className="bg-white rounded-2xl shadow-2xl p-8 hover:scale-105 transition-transform duration-300 group"
          >
            <div className="text-5xl mb-4 group-hover:scale-110 transition-transform">�</div>
            <h3 className="text-2xl font-bold text-gray-800 mb-3">API Documentation</h3>
            <p className="text-gray-600 mb-4">
              استكشف واختبر جميع API endpoints
            </p>
            <div className="text-blue-600 font-semibold flex items-center">
              فتح Swagger UI
              <span className="mr-2">↗</span>
            </div>
          </a>
        </div>

        {/* Features Grid */}
        <div className="bg-white/10 backdrop-blur-lg rounded-3xl p-8 max-w-6xl mx-auto">
          <h2 className="text-3xl font-bold text-white text-center mb-8">✨ المميزات الرئيسية</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">🎯</div>
              <h4 className="text-lg font-semibold text-white mb-2">تتبع شامل</h4>
              <p className="text-white/80 text-sm">
                تتبع جميع الخوادم الفيزيائية والافتراضية في مكان واحد
              </p>
            </div>

            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">📈</div>
              <h4 className="text-lg font-semibold text-white mb-2">إحصائيات حية</h4>
              <p className="text-white/80 text-sm">
                مؤشرات ورسوم بيانية تحديث فوري لحالة الخوادم
              </p>
            </div>

            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">🛡️</div>
              <h4 className="text-lg font-semibold text-white mb-2">مراقبة الحماية</h4>
              <p className="text-white/80 text-sm">
                تتبع حالة EDR والحماية على جميع الخوادم
              </p>
            </div>

            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">👥</div>
              <h4 className="text-lg font-semibold text-white mb-2">إدارة المسؤوليات</h4>
              <p className="text-white/80 text-sm">
                تعيين مسؤول لكل خادم وتتبع الملكية
              </p>
            </div>

            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">🔍</div>
              <h4 className="text-lg font-semibold text-white mb-2">بحث متقدم</h4>
              <p className="text-white/80 text-sm">
                فلاتر قوية وبحث سريع للوصول لأي خادم
              </p>
            </div>

            <div className="bg-white/20 rounded-xl p-6 backdrop-blur">
              <div className="text-3xl mb-3">📊</div>
              <h4 className="text-lg font-semibold text-white mb-2">تقارير جاهزة</h4>
              <p className="text-white/80 text-sm">
                تقارير مفصلة حسب البيئة والحالة والقسم
              </p>
            </div>
          </div>
        </div>

        {/* Tech Stack */}
        <div className="mt-16 text-center text-white/80">
          <p className="text-sm mb-4">مبني باستخدام</p>
          <div className="flex justify-center gap-6 flex-wrap">
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              .NET 8
            </span>
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              Next.js 14
            </span>
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              TypeScript
            </span>
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              Tailwind CSS
            </span>
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              Clean Architecture
            </span>
            <span className="bg-white/20 px-4 py-2 rounded-full text-sm backdrop-blur">
              CQRS Pattern
            </span>
          </div>
        </div>
      </div>
    </main>
  );
}
