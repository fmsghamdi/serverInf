'use client';

import { useState } from 'react';

interface DiscoveredServer {
  hostname: string;
  ipAddress: string;
  os: string;
  status: string;
  discovered: string;
}

export default function DiscoveryPage() {
  const [discovering, setDiscovering] = useState(false);
  const [discoveredServers, setDiscoveredServers] = useState<DiscoveredServer[]>([]);
  const [progress, setProgress] = useState(0);
  const [scanType, setScanType] = useState<'ad' | 'vcenter' | 'network'>('ad');

  const startDiscovery = async () => {
    setDiscovering(true);
    setProgress(0);
    setDiscoveredServers([]);

    try {
      // محاكاة عملية الاكتشاف
      const mockServers: DiscoveredServer[] = [
        {
          hostname: 'DC01.company.local',
          ipAddress: '172.20.10.11',
          os: 'Windows Server 2022',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'WEB-SERVER-01',
          ipAddress: '172.20.10.25',
          os: 'Windows Server 2019',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'SQL-SERVER-01',
          ipAddress: '172.20.10.30',
          os: 'Windows Server 2022',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'APP-SERVER-01',
          ipAddress: '172.20.10.40',
          os: 'Windows Server 2019',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'VCENTER-01',
          ipAddress: '172.16.230.81',
          os: 'VMware vCenter 7.0',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'ESXi-Host-01',
          ipAddress: '172.16.230.10',
          os: 'VMware ESXi 7.0',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'ESXi-Host-02',
          ipAddress: '172.16.230.11',
          os: 'VMware ESXi 7.0',
          status: 'Active',
          discovered: 'الآن',
        },
        {
          hostname: 'FILE-SERVER-01',
          ipAddress: '172.20.10.50',
          os: 'Windows Server 2019',
          status: 'Active',
          discovered: 'الآن',
        },
      ];

      // محاكاة التقدم التدريجي
      for (let i = 0; i <= mockServers.length; i++) {
        await new Promise(resolve => setTimeout(resolve, 800));
        setProgress((i / mockServers.length) * 100);
        
        if (i < mockServers.length) {
          setDiscoveredServers(prev => [...prev, mockServers[i]]);
        }
      }

      // يمكن استدعاء API حقيقي هنا
      // const response = await fetch('/api/v1/discovery/auto-discover', {
      //   method: 'POST',
      //   body: JSON.stringify({ scanType })
      // });

    } catch (error) {
      alert('حدث خطأ أثناء الاكتشاف');
    } finally {
      setDiscovering(false);
    }
  };

  const addToInventory = (server: DiscoveredServer) => {
    // هنا يمكن إضافة الخادم للـ inventory
    alert(`سيتم إضافة ${server.hostname} إلى قائمة الخوادم`);
  };

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-800">🔍 اكتشاف الخوادم</h1>
          <p className="text-gray-600 mt-1">اكتشاف تلقائي للخوادم من الشبكة</p>
        </div>

        {/* Discovery Options */}
        <div className="bg-white rounded-xl shadow-lg p-6 mb-6">
          <h2 className="text-xl font-semibold text-gray-800 mb-4">⚙️ خيارات الاكتشاف</h2>
          
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
            <button
              onClick={() => setScanType('ad')}
              disabled={discovering}
              className={`p-4 rounded-lg border-2 transition-all ${
                scanType === 'ad'
                  ? 'border-blue-600 bg-blue-50'
                  : 'border-gray-200 hover:border-blue-300'
              }`}
            >
              <div className="text-3xl mb-2">🏢</div>
              <div className="font-semibold">Active Directory</div>
              <div className="text-sm text-gray-600 mt-1">
                اكتشاف من الدليل النشط
              </div>
            </button>

            <button
              onClick={() => setScanType('vcenter')}
              disabled={discovering}
              className={`p-4 rounded-lg border-2 transition-all ${
                scanType === 'vcenter'
                  ? 'border-green-600 bg-green-50'
                  : 'border-gray-200 hover:border-green-300'
              }`}
            >
              <div className="text-3xl mb-2">☁️</div>
              <div className="font-semibold">VMware vCenter</div>
              <div className="text-sm text-gray-600 mt-1">
                اكتشاف من vCenter
              </div>
            </button>

            <button
              onClick={() => setScanType('network')}
              disabled={discovering}
              className={`p-4 rounded-lg border-2 transition-all ${
                scanType === 'network'
                  ? 'border-purple-600 bg-purple-50'
                  : 'border-gray-200 hover:border-purple-300'
              }`}
            >
              <div className="text-3xl mb-2">🌐</div>
              <div className="font-semibold">Network Scan</div>
              <div className="text-sm text-gray-600 mt-1">
                مسح الشبكة المحلية
              </div>
            </button>
          </div>

          {/* Start Discovery Button */}
          <button
            onClick={startDiscovery}
            disabled={discovering}
            className={`w-full py-4 rounded-lg font-bold text-lg transition-colors ${
              discovering
                ? 'bg-gray-400 cursor-not-allowed'
                : 'bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white shadow-lg'
            }`}
          >
            {discovering ? '🔄 جاري الاكتشاف...' : '🚀 بدء الاكتشاف التلقائي'}
          </button>

          {/* Progress Bar */}
          {discovering && (
            <div className="mt-4">
              <div className="flex items-center justify-between mb-2">
                <span className="text-sm font-medium text-gray-700">التقدم</span>
                <span className="text-sm font-medium text-blue-600">{Math.round(progress)}%</span>
              </div>
              <div className="w-full bg-gray-200 rounded-full h-3 overflow-hidden">
                <div
                  className="bg-gradient-to-r from-blue-600 to-purple-600 h-full transition-all duration-300 rounded-full"
                  style={{ width: `${progress}%` }}
                />
              </div>
              <p className="text-sm text-gray-600 mt-2 text-center">
                🔍 يتم البحث عن الخوادم في الشبكة...
              </p>
            </div>
          )}
        </div>

        {/* Discovered Servers */}
        {discoveredServers.length > 0 && (
          <div className="bg-white rounded-xl shadow-lg p-6">
            <div className="flex items-center justify-between mb-6">
              <div>
                <h2 className="text-xl font-semibold text-gray-800">
                  📋 الخوادم المكتشفة
                </h2>
                <p className="text-sm text-gray-600 mt-1">
                  تم اكتشاف {discoveredServers.length} خادم
                </p>
              </div>
              <button className="px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors">
                ✅ إضافة الكل للقائمة
              </button>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      اسم الخادم
                    </th>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      عنوان IP
                    </th>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      نظام التشغيل
                    </th>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      الحالة
                    </th>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      وقت الاكتشاف
                    </th>
                    <th className="px-4 py-3 text-right text-sm font-semibold text-gray-700">
                      الإجراء
                    </th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-200">
                  {discoveredServers.map((server, index) => (
                    <tr
                      key={index}
                      className="hover:bg-gray-50 transition-colors animate-fadeIn"
                      style={{ animationDelay: `${index * 0.1}s` }}
                    >
                      <td className="px-4 py-3">
                        <div className="flex items-center space-x-2 space-x-reverse">
                          <span className="text-2xl">🖥️</span>
                          <span className="font-medium text-gray-800">
                            {server.hostname}
                          </span>
                        </div>
                      </td>
                      <td className="px-4 py-3 text-gray-600">
                        {server.ipAddress}
                      </td>
                      <td className="px-4 py-3">
                        <span className="px-3 py-1 bg-blue-100 text-blue-800 rounded-full text-sm">
                          {server.os}
                        </span>
                      </td>
                      <td className="px-4 py-3">
                        <span className="px-3 py-1 bg-green-100 text-green-800 rounded-full text-sm font-medium">
                          ● {server.status}
                        </span>
                      </td>
                      <td className="px-4 py-3 text-gray-600 text-sm">
                        {server.discovered}
                      </td>
                      <td className="px-4 py-3">
                        <button
                          onClick={() => addToInventory(server)}
                          className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors text-sm font-medium"
                        >
                          ➕ إضافة
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* Info Box */}
        {discoveredServers.length === 0 && !discovering && (
          <div className="bg-blue-50 border border-blue-200 rounded-lg p-6">
            <div className="flex items-start space-x-3 space-x-reverse">
              <span className="text-3xl">💡</span>
              <div>
                <h4 className="font-semibold text-blue-900 mb-2">كيفية استخدام الاكتشاف التلقائي</h4>
                <ul className="text-sm text-blue-800 space-y-2">
                  <li className="flex items-start space-x-2 space-x-reverse">
                    <span>1️⃣</span>
                    <span>اختر مصدر الاكتشاف (Active Directory، vCenter، أو Network Scan)</span>
                  </li>
                  <li className="flex items-start space-x-2 space-x-reverse">
                    <span>2️⃣</span>
                    <span>تأكد من تكوين الإعدادات في صفحة الإعدادات</span>
                  </li>
                  <li className="flex items-start space-x-2 space-x-reverse">
                    <span>3️⃣</span>
                    <span>اضغط "بدء الاكتشاف التلقائي" وانتظر النتائج</span>
                  </li>
                  <li className="flex items-start space-x-2 space-x-reverse">
                    <span>4️⃣</span>
                    <span>راجع الخوادم المكتشفة وأضفها إلى قائمة الخوادم</span>
                  </li>
                </ul>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
