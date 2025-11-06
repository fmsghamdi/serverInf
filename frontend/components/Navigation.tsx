'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';

export default function Navigation() {
  const pathname = usePathname();

  const navItems = [
    { href: '/dashboard', label: 'لوحة التحكم', icon: '📊' },
    { href: '/servers', label: 'الخوادم', icon: '🖥️' },
    { href: '/discovery', label: 'الاكتشاف', icon: '🔍' },
    { href: '/settings', label: 'الإعدادات', icon: '⚙️' },
  ];

  return (
    <nav className="bg-white shadow-lg">
      <div className="max-w-7xl mx-auto px-4">
        <div className="flex items-center justify-between h-16">
          <div className="flex items-center space-x-8 space-x-reverse">
            <Link href="/" className="text-2xl font-bold text-blue-600">
              🖥️ Server Inventory
            </Link>
            
            <div className="hidden md:flex space-x-4 space-x-reverse">
              {navItems.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  className={`px-4 py-2 rounded-lg transition-colors ${
                    pathname === item.href
                      ? 'bg-blue-600 text-white'
                      : 'text-gray-700 hover:bg-gray-100'
                  }`}
                >
                  <span className="mr-2">{item.icon}</span>
                  {item.label}
                </Link>
              ))}
            </div>
          </div>

          <div className="flex items-center space-x-4 space-x-reverse">
            <span className="text-sm text-gray-600">مرحباً، Admin</span>
            <div className="w-8 h-8 bg-blue-600 rounded-full flex items-center justify-center text-white font-bold">
              A
            </div>
          </div>
        </div>
      </div>
    </nav>
  );
}
