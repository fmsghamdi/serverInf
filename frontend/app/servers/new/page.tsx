'use client';

import { useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';

export default function AddServerPage() {
  const router = useRouter();
  const [loading, setLoading] = useState(false);
  const [currentStep, setCurrentStep] = useState(1);

  const [formData, setFormData] = useState({
    // Basic Info
    hostname: '',
    fqdn: '',
    description: '',
    serverType: '0',
    environment: '3',
    status: '0',
    
    // Owner Info
    ownerName: '',
    ownerEmail: '',
    ownerDepartment: '',
    ownerPhone: '',
    
    // Location
    locationName: '',
    datacenter: '',
    rack: '',
    rackPosition: '',
    
    // Hardware
    manufacturer: '',
    model: '',
    serialNumber: '',
    cpuModel: '',
    cpuCores: '',
    cpuThreads: '',
    ramGB: '',
    totalDiskGB: '',
    
    // Operating System
    osName: '',
    osVersion: '',
    osBuildNumber: '',
    osArchitecture: 'x64',
    osLicenseKey: '',
    
    // Network
    primaryIP: '',
    primaryMAC: '',
    subnetMask: '',
    defaultGateway: '',
    dnsServers: '',
    vlan: '',
    
    // Security
    edrInstalled: false,
    edrVendor: '',
    edrVersion: '',
    firewallEnabled: false,
    lastPatchDate: '',
    
    // Active Directory
    adJoined: false,
    adDomain: '',
    adOU: '',
    
    // Additional
    purchaseDate: '',
    warrantyExpiry: '',
    maintenanceContract: '',
    tags: '',
    notes: ''
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    try {
      const response = await fetch('http://localhost:5000/api/v1/servers', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          ...formData,
          serverType: parseInt(formData.serverType),
          environment: parseInt(formData.environment),
          status: parseInt(formData.status),
          cpuCores: formData.cpuCores ? parseInt(formData.cpuCores) : undefined,
          cpuThreads: formData.cpuThreads ? parseInt(formData.cpuThreads) : undefined,
          ramGB: formData.ramGB ? parseFloat(formData.ramGB) : undefined,
          totalDiskGB: formData.totalDiskGB ? parseFloat(formData.totalDiskGB) : undefined
        })
      });

      if (response.ok) {
        router.push('/servers?added=true');
      } else {
        alert('فشل في إضافة الخادم');
      }
    } catch (error) {
      alert('خطأ في الاتصال');
    } finally {
      setLoading(false);
    }
  };

  const nextStep = () => setCurrentStep(Math.min(currentStep + 1, 5));
  const prevStep = () => setCurrentStep(Math.max(currentStep - 1, 1));

  return (
    <div className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-5xl mx-auto">
        {/* Header */}
        <div className="mb-8 flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold text-gray-800">➕ إضافة خادم جديد</h1>
            <p className="text-gray-600 mt-1">أدخل جميع تفاصيل الخادم</p>
          </div>
          <Link
            href="/servers"
            className="px-4 py-2 bg-gray-600 text-white rounded-lg hover:bg-gray-700"
          >
            ← إلغاء
          </Link>
        </div>

        {/* Progress Steps */}
        <div className="bg-white rounded-xl shadow-lg p-6 mb-6">
          <div className="flex items-center justify-between">
            {[
              { num: 1, title: 'معلومات أساسية', icon: '📝' },
              { num: 2, title: 'المالك والموقع', icon: '👤' },
              { num: 3, title: 'العتاد والنظام', icon: '💻' },
              { num: 4, title: 'الشبكة والأمان', icon: '🔒' },
              { num: 5, title: 'معلومات إضافية', icon: '📋' }
            ].map((step) => (
              <div key={step.num} className="flex-1">
                <div className="flex flex-col items-center">
                  <div className={`w-12 h-12 rounded-full flex items-center justify-center text-xl font-bold mb-2 ${
                    currentStep >= step.num 
                      ? 'bg-blue-600 text-white' 
                      : 'bg-gray-200 text-gray-500'
                  }`}>
                    {currentStep > step.num ? '✓' : step.icon}
                  </div>
                  <div className={`text-xs text-center ${
                    currentStep >= step.num ? 'text-blue-600 font-semibold' : 'text-gray-500'
                  }`}>
                    {step.title}
                  </div>
                </div>
                {step.num < 5 && (
                  <div className={`h-1 mt-6 ${
                    currentStep > step.num ? 'bg-blue-600' : 'bg-gray-200'
                  }`} />
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Form */}
        <form onSubmit={handleSubmit}>
          <div className="bg-white rounded-xl shadow-lg p-8 mb-6">
            
            {/* Step 1: Basic Info */}
            {currentStep === 1 && (
              <div className="space-y-6">
                <h3 className="text-xl font-semibold text-gray-800 mb-4">📝 معلومات أساسية</h3>
                
                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      اسم الخادم * <span className="text-red-500">إجباري</span>
                    </label>
                    <input
                      type="text"
                      required
                      value={formData.hostname}
                      onChange={(e) => setFormData({...formData, hostname: e.target.value})}
                      placeholder="SERVER01"
                      className="w-full px-4 py-2 border rounded-lg focus:ring-2 focus:ring-blue-500"
                    />
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      FQDN
                    </label>
                    <input
                      type="text"
                      value={formData.fqdn}
                      onChange={(e) => setFormData({...formData, fqdn: e.target.value})}
                      placeholder="server01.company.local"
                      className="w-full px-4 py-2 border rounded-lg"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    الوصف / الغرض
                  </label>
                  <textarea
                    value={formData.description}
                    onChange={(e) => setFormData({...formData, description: e.target.value})}
                    placeholder="خادم تطبيقات الويب الرئيسي"
                    rows={3}
                    className="w-full px-4 py-2 border rounded-lg"
                  />
                </div>

                <div className="grid grid-cols-3 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      نوع الخادم *
                    </label>
                    <select
                      value={formData.serverType}
                      onChange={(e) => setFormData({...formData, serverType: e.target.value})}
                      className="w-full px-4 py-2 border rounded-lg"
                    >
                      <option value="0">Physical</option>
                      <option value="1">Virtual</option>
                    </select>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      البيئة *
                    </label>
                    <select
                      value={formData.environment}
                      onChange={(e) => setFormData({...formData, environment: e.target.value})}
                      className="w-full px-4 py-2 border rounded-lg"
                    >
                      <option value="0">Development</option>
                      <option value="1">Testing</option>
                      <option value="2">Staging</option>
                      <option value="3">Production</option>
                    </select>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2">
                      الحالة *
                    </label>
                    <select
                      value={formData.status}
                      onChange={(e) => setFormData({...formData, status: e.target.value})}
                      className="w-full px-4 py-2 border rounded-lg"
                    >
                      <option value="0">Active</option>
                      <option value="1">Inactive</option>
                      <option value="2">Maintenance</option>
                      <option value="3">Decommissioned</option>
                    </select>
                  </div>
                </div>
              </div>
            )}

            {/* Step 2: Owner & Location */}
            {currentStep === 2 && (
              <div className="space-y-6">
                <h3 className="text-xl font-semibold text-gray-800 mb-4">👤 المالك والموقع</h3>
                
                <div className="bg-blue-50 p-4 rounded-lg mb-4">
                  <h4 className="font-semibold text-blue-900 mb-2">معلومات المسؤول</h4>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-2
