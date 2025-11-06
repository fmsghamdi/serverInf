'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';

interface DashboardStats {
  totalServers: number;
  serversWithoutOwner: number;
  serversWithoutEDR: number;
  staleServers: number;
  byStatus: { status: string; count: number }[];
  byEnvironment: { environment: string; count: number }[];
  byType: { type: string; count: number }[];
}

export default function Dashboard() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchStats();
  }, []);

  const fetchStats = async () => {
    try {
      const response = await fetch('http://localhost:5000/api/v1/dashboard/stats');
      const data = await response.json();
      setStats(data);
    } catch (error) {
      console.error('Error fetching stats:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="text-2xl">⏳ Loading...</div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-4xl font-bold text-gray-800 mb-2">
            📊 لوحة التحكم - Server Inventory
          </h1>
          <p className="text-gray-600">نظرة شاملة على جميع الخوادم في المؤسسة</p>
        </div>

        {/* Quick Stats Cards */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
          {/* Total Servers */}
          <div className="bg-white rounded-xl shadow-lg p-6 border-l-4 border-blue-500 hover:shadow-xl transition-shadow">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-gray-500 text-sm font-medium">إجمالي الخوادم</p>
                <p className="text-3xl font-bold text-blue-600 mt-2">
                  {stats?.totalServers || 0}
                </p>
              </div>
              <div className="text-4xl">🖥️</div>
            </div>
          </div>

          {/* Without Owner */}
          <div className="bg-white rounded-xl shadow-lg p-6 border-l-4 border-orange-500 hover:shadow-xl transition-shadow">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-gray-500 text-sm font-medium">بدون مسؤول</p>
                <p className="text-3xl font-bold text-orange-600 mt-2">
                  {stats?.serversWithoutOwner || 0}
                </p>
              </div>
              <div className="text-4xl">⚠️</div>
            </div>
            <Link href="/dashboard/no-owner" className="text-xs text-orange-600 hover:underline mt-2 block">
              عرض التفاصيل →
            </Link>
          </div>

          {/* Without EDR */}
          <div className="bg-white rounded-xl shadow-lg p-6 border-l-4 border-red-500 hover:shadow-xl transition-shadow">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-gray-500 text-sm font-medium">بدون حماية</p>
                <p className="text-3xl font-bold text-red-600 mt-2">
                  {stats?.serversWithoutEDR || 0}
                </p>
              </div>
              <div className="text-4xl">🛡️</div>
            </div>
            <Link href="/dashboard/no-edr" className="text-xs text-red-600 hover:underline mt-2 block">
              عرض التفاصيل →
            </Link>
          </div>

          {/* Stale Servers */}
          <div className="bg-white rounded-xl shadow-lg p-6 border-l-4 border-yellow-500 hover:shadow-xl transition-shadow">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-gray-500 text-sm font-medium">خوادم قديمة</p>
                <p className="text-3xl font-bold text-yellow-600 mt-2">
                  {stats?.staleServers || 0}
                </p>
              </div>
              <div className="text-4xl">⏰</div>
            </div>
            <p className="text-xs text-gray-500 mt-2">لم تحدث منذ 30+ يوم</p>
          </div>
        </div>

        {/* Charts Row */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          {/* By Status */}
          <div className="bg-white rounded-xl shadow-lg p-6">
            <h3 className="text-lg font-semibold text-gray-800 mb-4">📈 حسب الحالة</h3>
            <div className="space-y-3">
              {stats?.byStatus.map((item, index) => (
                <div key={index} className="flex items-center justify-between">
                  <div className="flex items-center">
                    <div className="w-3 h-3 rounded-full bg-blue-500 mr-2"></div>
                    <span className="text-sm text-gray-700">{item.status}</span>
                  </div>
                  <span className="font-semibold text-gray-800">{item.count}</span>
                </div>
              ))}
            </div>
          </div>

          {/* By Environment */}
          <div className="bg-white rounded-xl shadow-lg p-6">
            <h3 className="text-lg font-semibold text-gray-800 mb-4">🌍 حسب البيئة</h3>
            <div className="space-y-3">
              {stats?.byEnvironment.map((item, index) => (
                <div key={index} className="flex items-center justify-between">
                  <div className="flex items-center">
                    <div className="w-3 h-3 rounded-full bg-green-500 mr-2"></div>
                    <span className="text-sm text-gray-700">{item.environment}</span>
                  </div>
                  <span className="font-semibold text-gray-800">{item.count}</span>
                </div>
              ))}
            </div>
          </div>

          {/* By Type */}
          <div className="bg-white rounded-xl shadow-lg p-6">
            <h3 className="text-lg font-semibold text-gray-800 mb-4">💻 حسب النوع</h3>
            <div className="space-y-3">
              {stats?.byType.map((item, index) => (
                <div key={index} className="flex items-center justify-between">
                  <div className="flex items-center">
                    <div className="w-3 h-3 rounded-full bg-purple-500 mr-2"></div>
                    <span className="text-sm text-gray-700">{item.type}</span>
                  </div>
                  <span className="font-semibold text-gray-800">{item.count}</span>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Quick Actions */}
        <div className="bg-white rounded-xl shadow-lg p-6">
          <h3 className="text-lg font-semibold text-gray-800 mb-4">⚡ إجراءات سريعة</h3>
          <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
            <Link
              href="/servers"
              className="p-4 bg-blue-50 hover:bg-blue-100 rounded-lg transition-colors text-center"
            >
              <div className="text-3xl mb-2">📋</div>
              <div className="text-sm font-medium text-blue-900">جميع الخوادم</div>
            </Link>
            <Link
              href="/servers/new"
              className="p-4 bg-green-50 hover:bg-green-100 rounded-lg transition-colors text-center"
            >
              <div className="text-3xl mb-2">➕</div>
              <div className="text-sm font-medium text-green-900">إضافة خادم</div>
            </Link>
            <a
              href="http://localhost:5000/swagger"
              target="_blank"
              className="p-4 bg-purple-50 hover:bg-purple-100 rounded-lg transition-colors text-center"
            >
              <div className="text-3xl mb-2">🔌</div>
              <div className="text-sm font-medium text-purple-900">API Docs</div>
            </a>
            <button
              onClick={fetchStats}
              className="p-4 bg-gray-50 hover:bg-gray-100 rounded-lg transition-colors text-center"
            >
              <div className="text-3xl mb-2">🔄</div>
              <div className="text-sm font-medium text-gray-900">تحديث</div>
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
