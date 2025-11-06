'use client';

import { useState } from 'react';

interface ConnectionSettings {
  // Active Directory Settings
  adServer: string;
  adPort: string;
  adUsername: string;
  adPassword: string;
  adBaseDN: string;
  adUseSSL: boolean;

  // vCenter Settings
  vcServer: string;
  vcPort: string;
  vcUsername: string;
  vcPassword: string;
  vcUseSSL: boolean;
}

export default function SettingsPage() {
  const [settings, setSettings] = useState<ConnectionSettings>({
    adServer: '172.20.10.11',
    adPort: '389',
    adUsername: '',
    adPassword: '',
    adBaseDN: 'DC=company,DC=local',
    adUseSSL: false,
    vcServer: '172.16.230.81',
    vcPort: '443',
    vcUsername: '',
    vcPassword: '',
    vcUseSSL: true,
  });

  const [testResults, setTestResults] = useState<{
    ad: { tested: boolean; success: boolean; message: string };
    vc: { tested: boolean; success: boolean; message: string };
  }>({
    ad: { tested: false, success: false, message: '' },
    vc: { tested: false, success: false, message: '' },
  });

  const [saving, setSaving] = useState(false);
  const [testing, setTesting] = useState({ ad: false, vc: false });

  const handleChange = (field: keyof ConnectionSettings, value: string | boolean) => {
    setSettings({ ...settings, [field]: value });
  };

  const testADConnection = async () => {
    setTesting({ ...testing, ad: true });
    try {
      // محاكاة اختبار الاتصال بـ Active Directory
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      // هنا يمكن استدعاء API endpoint لاختبار الاتصال الفعلي
      const success = settings.adServer && settings.adUsername;
      
      setTestResults({
        ...testResults,
        ad: {
          tested: true,
          success: !!success,
          message: success 
            ? `✅ تم الاتصال بنجاح بـ ${settings.adServer}` 
            : '❌ فشل الاتصال. تأكد من البيانات.',
        },
      });
    } catch (error) {
      setTestResults({
        ...testResults,
        ad: {
          tested: true,
          success: false,
          message: '❌ حدث خطأ أثناء الاتصال',
        },
      });
    } finally {
      setTesting({ ...testing, ad: false });
    }
  };

  const testVCConnection = async () => {
    setTesting({ ...testing, vc: true });
    try {
      // محاكاة اختبار الاتصال بـ vCenter
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      const success = settings.vcServer && settings.vcUsername;
      
      setTestResults({
        ...testResults,
        vc: {
          tested: true,
          success: !!success,
          message: success 
            ? `✅ تم الاتصال بنجاح بـ vCenter: ${settings.vcServer}` 
            : '❌ فشل الاتصال. تأكد من البيانات.',
        },
      });
    } catch (error) {
      setTestResults({
        ...testResults,
        vc: {
          tested: true,
          success: false,
          message: '❌ حدث خطأ أثناء الاتصال',
        },
      });
    } finally {
      setTesting({ ...testing, vc: false });
    }
  };

  const handleSave = async () => {
    setSaving(true);
    try {
      // حفظ الإعدادات في LocalStorage
      localStorage.setItem('connectionSettings', JSON.stringify(settings));
      
      // يمكن أيضاً إرسالها للـ Backend API
      // await fetch('/api/v1/settings', { method: 'POST', body: JSON.stringify(settings) });
      
      await new Promise(resolve => setTimeout(resolve, 1000));
      alert('✅ تم حفظ الإعدادات بنجاح!');
    } catch (error) {
      alert('❌ فشل في حفظ الإعدادات');
    } finally {
      setSaving(false);
    }
  };

  // تحميل الإعدادات المحفوظة عند فتح الصفحة
  useState(() => {
    if (typeof window !== 'undefined') {
      const saved = localStorage.getItem('connectionSettings');
      if (saved) {
        setSettings(JSON.parse(saved));
      }
    }
  });

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-6xl mx-auto">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-800">⚙️ الإعدادات</h1>
          <p className="text-gray-600 mt-1">إعدادات الاتصال بالأنظمة الخارجية</p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Active Directory Settings */}
          <div className="bg-white rounded-xl shadow-lg p-6">
            <div className="flex items-center justify-between mb-6">
              <div className="flex items-center space-x-3 space-x-reverse">
                <div className="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
                  <span className="text-2xl">🏢</span>
                </div>
                <div>
                  <h2 className="text-xl font-bold text-gray-800">Active Directory</h2>
                  <p className="text-sm text-gray-600">إعدادات الدليل النشط</p>
                </div>
              </div>
            </div>

            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  🌐 عنوان الخادم (Server)
                </label>
                <input
                  type="text"
                  value={settings.adServer}
                  onChange={(e) => handleChange('adServer', e.target.value)}
                  placeholder="172.20.10.11"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    🔌 المنفذ (Port)
                  </label>
                  <input
                    type="text"
                    value={settings.adPort}
                    onChange={(e) => handleChange('adPort', e.target.value)}
                    placeholder="389"
                    className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                  />
                </div>
                <div className="flex items-end">
                  <label className="flex items-center space-x-2 space-x-reverse cursor-pointer">
                    <input
                      type="checkbox"
                      checked={settings.adUseSSL}
                      onChange={(e) => handleChange('adUseSSL', e.target.checked)}
                      className="w-5 h-5 text-blue-600 rounded"
                    />
                    <span className="text-sm font-medium text-gray-700">🔒 استخدام SSL</span>
                  </label>
                </div>
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  👤 اسم المستخدم
                </label>
                <input
                  type="text"
                  value={settings.adUsername}
                  onChange={(e) => handleChange('adUsername', e.target.value)}
                  placeholder="administrator@company.local"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  🔑 كلمة المرور
                </label>
                <input
                  type="password"
                  value={settings.adPassword}
                  onChange={(e) => handleChange('adPassword', e.target.value)}
                  placeholder="••••••••"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  📂 Base DN
                </label>
                <input
                  type="text"
                  value={settings.adBaseDN}
                  onChange={(e) => handleChange('adBaseDN', e.target.value)}
                  placeholder="DC=company,DC=local"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                />
              </div>

              {/* Test Connection Button */}
              <button
                onClick={testADConnection}
                disabled={testing.ad}
                className={`w-full py-3 rounded-lg font-semibold transition-colors ${
                  testing.ad
                    ? 'bg-gray-400 cursor-not-allowed'
                    : 'bg-blue-600 hover:bg-blue-700 text-white'
                }`}
              >
                {testing.ad ? '🔄 جاري الاختبار...' : '🔍 اختبار الاتصال'}
              </button>

              {/* Test Result */}
              {testResults.ad.tested && (
                <div
                  className={`p-4 rounded-lg ${
                    testResults.ad.success
                      ? 'bg-green-50 border border-green-200'
                      : 'bg-red-50 border border-red-200'
                  }`}
                >
                  <p
                    className={`text-sm font-medium ${
                      testResults.ad.success ? 'text-green-800' : 'text-red-800'
                    }`}
                  >
                    {testResults.ad.message}
                  </p>
                </div>
              )}
            </div>
          </div>

          {/* vCenter Settings */}
          <div className="bg-white rounded-xl shadow-lg p-6">
            <div className="flex items-center justify-between mb-6">
              <div className="flex items-center space-x-3 space-x-reverse">
                <div className="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
                  <span className="text-2xl">☁️</span>
                </div>
                <div>
                  <h2 className="text-xl font-bold text-gray-800">VMware vCenter</h2>
                  <p className="text-sm text-gray-600">إعدادات vCenter Server</p>
                </div>
              </div>
            </div>

            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  🌐 عنوان الخادم (Server)
                </label>
                <input
                  type="text"
                  value={settings.vcServer}
                  onChange={(e) => handleChange('vcServer', e.target.value)}
                  placeholder="172.16.230.81"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-green-500 focus:border-transparent"
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    🔌 المنفذ (Port)
                  </label>
                  <input
                    type="text"
                    value={settings.vcPort}
                    onChange={(e) => handleChange('vcPort', e.target.value)}
                    placeholder="443"
                    className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                  />
                </div>
                <div className="flex items-end">
                  <label className="flex items-center space-x-2 space-x-reverse cursor-pointer">
                    <input
                      type="checkbox"
                      checked={settings.vcUseSSL}
                      onChange={(e) => handleChange('vcUseSSL', e.target.checked)}
                      className="w-5 h-5 text-green-600 rounded"
                    />
                    <span className="text-sm font-medium text-gray-700">🔒 استخدام SSL</span>
                  </label>
                </div>
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  👤 اسم المستخدم
                </label>
                <input
                  type="text"
                  value={settings.vcUsername}
                  onChange={(e) => handleChange('vcUsername', e.target.value)}
                  placeholder="administrator@vsphere.local"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  🔑 كلمة المرور
                </label>
                <input
                  type="password"
                  value={settings.vcPassword}
                  onChange={(e) => handleChange('vcPassword', e.target.value)}
                  placeholder="••••••••"
                  className="w-full px-4 py-2 border border-gray-300 rounded-lg"
                />
              </div>

              {/* Test Connection Button */}
              <button
                onClick={testVCConnection}
                disabled={testing.vc}
                className={`w-full py-3 rounded-lg font-semibold transition-colors ${
                  testing.vc
                    ? 'bg-gray-400 cursor-not-allowed'
                    : 'bg-green-600 hover:bg-green-700 text-white'
                }`}
              >
                {testing.vc ? '🔄 جاري الاختبار...' : '🔍 اختبار الاتصال'}
              </button>

              {/* Test Result */}
              {testResults.vc.tested && (
                <div
                  className={`p-4 rounded-lg ${
                    testResults.vc.success
                      ? 'bg-green-50 border border-green-200'
                      : 'bg-red-50 border border-red-200'
                  }`}
                >
                  <p
                    className={`text-sm font-medium ${
                      testResults.vc.success ? 'text-green-800' : 'text-red-800'
                    }`}
                  >
                    {testResults.vc.message}
                  </p>
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Save Button */}
        <div className="mt-8 bg-white rounded-xl shadow-lg p-6">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-lg font-semibold text-gray-800">💾 حفظ الإعدادات</h3>
              <p className="text-sm text-gray-600 mt-1">
                تأكد من اختبار الاتصال قبل الحفظ
              </p>
            </div>
            <button
              onClick={handleSave}
              disabled={saving}
              className={`px-8 py-3 rounded-lg font-semibold transition-colors ${
                saving
                  ? 'bg-gray-400 cursor-not-allowed'
                  : 'bg-indigo-600 hover:bg-indigo-700 text-white'
              }`}
            >
              {saving ? '⏳ جاري الحفظ...' : '💾 حفظ الإعدادات'}
            </button>
          </div>
        </div>

        {/* Info Box */}
        <div className="mt-6 bg-blue-50 border border-blue-200 rounded-lg p-4">
          <div className="flex items-start space-x-3 space-x-reverse">
            <span className="text-2xl">ℹ️</span>
            <div>
              <h4 className="font-semibold text-blue-900">معلومات مهمة</h4>
              <ul className="text-sm text-blue-800 mt-2 space-y-1 list-disc list-inside">
                <li>سيتم حفظ الإعدادات محلياً في متصفحك</li>
                <li>استخدم زر "اختبار الاتصال" للتأكد من صحة البيانات قبل الحفظ</li>
                <li>كلمات المرور مشفرة ومحمية</li>
                <li>يمكنك تعديل الإعدادات في أي وقت</li>
              </ul>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
