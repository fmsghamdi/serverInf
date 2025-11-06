'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';

interface Server {
  id: string;
  hostname: string;
  fqdn?: string;
  serverType: number;
  environment: number;
  status: number;
  ownerName?: string;
  locationName?: string;
  createdAt: string;
}

export default function ServersPage() {
  const [servers, setServers] = useState<Server[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');

  useEffect(() => {
    fetchServers();
  }, []);

  const fetchServers = async () => {
    try {
      const response = await fetch('http://localhost:5000/api/v1/servers');
      const data = await response.json();
      setServers(data);
    } catch (error) {
      console.error('Error fetching servers:', error);
    } finally {
      setLoading(false);
    }
  };

  const filteredServers = servers.filter(server =>
    server.hostname.toLowerCase().includes(searchTerm.toLowerCase()) ||
    server.fqdn?.toLowerCase().includes(searchTerm.toLowerCase())
  );

  const getStatusBadge = (status: number) => {
    const statuses = ['Active', 'Inactive', 'Maintenance', 'Decommissioned'];
    const colors = ['bg-green-100 text-green-800', 'bg-gray-100 text-gray-800', 'bg-yellow-100 text-yellow-800', 'bg-red-100 text-red-800'];
    return (
      <span className={`px-2 py-1 rounded-full text-xs font-medium ${colors[status]}`}>
        {statuses[status]}
      </span>
    );
  };

  const getEnvironmentBadge = (env: number) => {
    const environments = ['Development', 'Testing', 'Staging', 'Production'];
    const colors = ['bg-blue-100 text-blue-800', 'bg-purple-100 text-purple-800', 'bg-orange-100 text-orange-800', 'bg-red-100 text-red-800'];
    return (
      <span className={`px-2 py-1 rounded-full text-xs font-medium ${colors[env]}`}>
        {environments[env]}
      </span>
    );
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="text-center">
          <div className="text-4xl mb-4">⏳</div>
          <div className="text-xl text-gray-600">جاري التحميل...</div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="mb-8 flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold text-gray-800">🖥️ قائمة الخوادم</h1>
            <p className="text-gray-600 mt-1">إدارة جميع الخوادم في المؤسسة</p>
          </div>
          <div className="flex gap-3">
            <Link
              href="/dashboard"
              className="px-4 py-2 bg-gray-600 text-white rounded-lg hover:bg-gray-700 transition-colors"
            >
              ← العودة للوحة التحكم
            </Link>
            <Link
              href="/servers/new"
              className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
            >
              ➕ إضافة خادم جديد
            </Link>
          </div>
        </div>

        {/* Search and Stats */}
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <div className="flex items-center justify-between mb-4">
            <div className="flex-1 max-w-md">
              <div className="relative">
                <input
                  type="text"
                  placeholder="🔍 بحث عن خادم..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                />
              </div>
            </div>
            <div className="text-sm text-gray-600">
              عرض <span className="font-semibold text-blue-600">{filteredServers.length}</span> من أصل <span className="font-semibold">{servers.length}</span> خادم
            </div>
          </div>
        </div>

        {/* Servers Table */}
        {filteredServers.length === 0 ? (
          <div className="bg-white rounded-lg shadow p-12 text-center">
            <div className="text-6xl mb-4">📭</div>
            <h3 className="text-xl font-semibold text-gray-700 mb-2">لا توجد خوادم</h3>
            <p className="text-gray-500 mb-6">ابدأ بإضافة خادم جديد للنظام</p>
            <Link
              href="/servers/new"
              className="inline-block px-6 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
            >
              ➕ إضافة خادم جديد
            </Link>
          </div>
        ) : (
          <div className="bg-white rounded-lg shadow overflow-hidden">
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-gray-200">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      اسم الخادم
                    </th>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      البيئة
                    </th>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      الحالة
                    </th>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      المسؤول
                    </th>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      الموقع
                    </th>
                    <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                      إجراءات
                    </th>
                  </tr>
                </thead>
                <tbody className="bg-white divide-y divide-gray-200">
                  {filteredServers.map((server) => (
                    <tr key={server.id} className="hover:bg-gray-50 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center">
                          <div className="text-2xl mr-3">🖥️</div>
                          <div>
                            <div className="text-sm font-medium text-gray-900">{server.hostname}</div>
                            {server.fqdn && (
                              <div className="text-xs text-gray-500">{server.fqdn}</div>
                            )}
                          </div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {getEnvironmentBadge(server.environment)}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {getStatusBadge(server.status)}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {server.ownerName ? (
                          <span className="text-sm text-gray-900">👤 {server.ownerName}</span>
                        ) : (
                          <span className="text-sm text-gray-400">⚠️ غير محدد</span>
                        )}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {server.locationName ? (
                          <span className="text-sm text-gray-900">📍 {server.locationName}</span>
                        ) : (
                          <span className="text-sm text-gray-400">-</span>
                        )}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                        <div className="flex gap-2">
                          <button className="text-blue-600 hover:text-blue-900">
                            👁️ عرض
                          </button>
                          <button className="text-green-600 hover:text-green-900">
                            ✏️ تعديل
                          </button>
                          <button className="text-red-600 hover:text-red-900">
                            🗑️ حذف
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
