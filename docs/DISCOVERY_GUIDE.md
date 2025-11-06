# 🔍 دليل اكتشاف الخوادم التلقائي

## 📋 نظرة عامة

النظام يدعم عدة طرق لاكتشاف وجمع بيانات الخوادم تلقائياً من شبكتك:

---

## 🎯 الطرق المتاحة

### 1️⃣ WMI/WinRM (Windows Servers)
**الأفضل لـ:** Windows Servers

**المتطلبات:**
- WinRM مفعّل على الخوادم
- حساب Domain Admin أو Local Admin
- Firewall يسمح بـ WinRM (Port 5985/5986)

**ما يتم جمعه:**
- ✅ Hostname & FQDN
- ✅ CPU, RAM, Disk
- ✅ Operating System
- ✅ Network Interfaces & IPs
- ✅ Installed Software
- ✅ Services & Processes
- ✅ Last Boot Time

**مثال PowerShell:**
```powershell
# تفعيل WinRM على الخادم
Enable-PSRemoting -Force

# السماح من أجهزة معينة
Set-Item WSMan:\localhost\Client\TrustedHosts -Value "10.0.0.*" -Force

# اختبار الاتصال
Test-WSMan -ComputerName SERVER01
```

**كود C# في النظام:**
```csharp
// سيتم استخدام System.Management
var scope = new ManagementScope($"\\\\{hostname}\\root\\cimv2");
scope.Connect();

// جمع معلومات OS
var query = new ObjectQuery("SELECT * FROM Win32_OperatingSystem");
var searcher = new ManagementObjectSearcher(scope, query);
```

---

### 2️⃣ SSH (Linux Servers)
**الأفضل لـ:** Linux/Unix Servers

**المتطلبات:**
- SSH مفعّل على الخوادم (Port 22)
- SSH Keys أو Username/Password
- sudo access للمستخدم

**ما يتم جمعه:**
- ✅ Hostname & FQDN
- ✅ CPU, RAM, Disk
- ✅ OS Version & Distribution
- ✅ Network Interfaces
- ✅ Installed Packages
- ✅ Uptime

**Commands المستخدمة:**
```bash
# معلومات النظام
uname -a
cat /etc/os-release

# CPU
lscpu
cat /proc/cpuinfo

# RAM
free -h
cat /proc/meminfo

# Disk
df -h

# Network
ip addr show
ifconfig

# Hostname
hostname
hostname -f
```

**كود C# في النظام:**
```csharp
// سيتم استخدام SSH.NET library
using (var client = new SshClient(hostname, username, password))
{
    client.Connect();
    var cmd = client.CreateCommand("uname -a");
    var result = cmd.Execute();
    client.Disconnect();
}
```

---

### 3️⃣ SNMP (Network Devices)
**الأفضل لـ:** Network Devices, Some Servers

**المتطلبات:**
- SNMP v2c أو v3 مفعّل
- Community String معروف
- Firewall يسمح بـ SNMP (Port 161)

**ما يتم جمعه:**
- ✅ System Description
- ✅ Hostname
- ✅ Uptime
- ✅ Network Interfaces
- ✅ Basic System Info

**OIDs المستخدمة:**
```
1.3.6.1.2.1.1.1.0  - sysDescr
1.3.6.1.2.1.1.5.0  - sysName
1.3.6.1.2.1.1.3.0  - sysUpTime
1.3.6.1.2.1.2.2.1  - ifTable (interfaces)
```

---

### 4️⃣ Active Directory Integration
**الأفضل لـ:** Domain-joined Servers

**المتطلبات:**
- Domain Controller accessible
- Domain credentials
- LDAP access (Port 389/636)

**ما يتم جمعه:**
- ✅ قائمة جميع Computer Objects
- ✅ Operating System
- ✅ Last Logon Time
- ✅ OU Membership
- ✅ DNS Name

**LDAP Query:**
```ldap
(&(objectClass=computer)(operatingSystem=*Server*))
```

**كود C# في النظام:**
```csharp
using System.DirectoryServices;

var entry = new DirectoryEntry("LDAP://DC=domain,DC=com");
var searcher = new DirectorySearcher(entry);
searcher.Filter = "(&(objectClass=computer)(operatingSystem=*Server*))";
```

---

### 5️⃣ VMware vCenter API
**الأفضل لـ:** Virtual Machines

**المتطلبات:**
- vCenter Server
- API Access Credentials
- vSphere PowerCLI (optional)

**ما يتم جمعه:**
- ✅ VM Name & UUID
- ✅ Host & Cluster
- ✅ CPU & RAM allocation
- ✅ Guest OS
- ✅ Power State
- ✅ Network Adapters
- ✅ Datastores

**PowerCLI Example:**
```powershell
Connect-VIServer -Server vcenter.company.com

Get-VM | Select Name, PowerState, NumCpu, MemoryGB, @{N="OS";E={$_.Guest.OSFullName}}
```

---

### 6️⃣ Network Scanning
**الأفضل لـ:** Initial Discovery

**المتطلبات:**
- Network access
- ICMP (Ping) allowed

**ما يتم جمعه:**
- ✅ IP Addresses (Live)
- ✅ Hostname (via DNS)
- ✅ Open Ports
- ✅ Basic OS Detection

**Tools:**
- Ping sweep
- nmap (optional)
- DNS queries

---

## 🚀 كيفية الاستخدام

### خطوة 1: إعداد Credentials

```json
// في appsettings.json
{
  "Discovery": {
    "Windows": {
      "Username": "domain\\admin",
      "Password": "encrypted_password"
    },
    "Linux": {
      "Username": "root",
      "PrivateKeyPath": "/path/to/key"
    },
    "ActiveDirectory": {
      "Domain": "company.com",
      "Username": "ad_user",
      "Password": "encrypted_password"
    },
    "VMware": {
      "VCenterServer": "vcenter.company.com",
      "Username": "administrator@vsphere.local",
      "Password": "encrypted_password"
    }
  }
}
```

### خطوة 2: استخدام API

```bash
# Scan network range
POST /api/v1/discovery/scan
{
  "ipRange": "10.0.0.0/24",
  "methods": ["WMI", "SSH", "SNMP"]
}

# Discover from Active Directory
POST /api/v1/discovery/ad
{
  "domain": "company.com",
  "ou": "OU=Servers,DC=company,DC=com"
}

# Discover from vCenter
POST /api/v1/discovery/vcenter
{
  "server": "vcenter.company.com"
}
```

### خطوة 3: Schedule Automatic Discovery

```csharp
// سيتم إضافة Hangfire Job
RecurringJob.AddOrUpdate(
    "discover-servers",
    () => discoveryService.DiscoverAllAsync(),
    Cron.Daily
);
```

---

## ⚙️ Configuration

### appsettings.json كامل

```json
{
  "Discovery": {
    "Enabled": true,
    "ScheduleEnabled": true,
    "ScheduleCron": "0 0 * * *",
    "Methods": {
      "WMI": {
        "Enabled": true,
        "Timeout": 30,
        "Username": "domain\\svc_discovery",
        "Password": "encrypted"
      },
      "SSH": {
        "Enabled": true,
        "Timeout": 30,
        "Port": 22,
        "Username": "discovery",
        "PrivateKeyPath": "/keys/id_rsa"
      },
      "SNMP": {
        "Enabled": true,
        "Version": "v2c",
        "Community": "public",
        "Timeout": 10
      },
      "ActiveDirectory": {
        "Enabled": true,
        "Domain": "company.com",
        "LdapServer": "dc01.company.com",
        "Username": "svc_ldap",
        "Password": "encrypted",
        "SearchBase": "OU=Servers,DC=company,DC=com"
      },
      "VMware": {
        "Enabled": false,
        "VCenterServer": "vcenter.company.com",
        "Username": "readonly@vsphere.local",
        "Password": "encrypted"
      }
    },
    "NetworkRanges": [
      "10.0.0.0/24",
      "192.168.1.0/24"
    ]
  }
}
```

---

## 📋 مثال عملي كامل

### السيناريو:
شركة لديها:
- 50 Windows Server
- 20 Linux Server  
- Active Directory
- VMware vCenter

### الحل:

**1. Active Directory Discovery (Primary)**
```bash
POST /api/v1/discovery/ad
```
→ يكتشف جميع الخوادم في Domain

**2. VMware Discovery (للـ VMs)**
```bash
POST /api/v1/discovery/vcenter
```
→ يجمع تفاصيل الـ Virtual Machines

**3. Detailed Info Collection**
- Windows: via WMI
- Linux: via SSH

**4. Schedule Daily Updates**
```csharp
Cron.Daily at 2:00 AM
```

---

## 🔒 الأمان

### Best Practices:

1. **Credentials Encryption**
   - استخدم Data Protection API
   - خزّن Passwords مشفرة
   - استخدم Azure Key Vault (Production)

2. **Least Privilege**
   - حساب خدمة مخصص للـ Discovery
   - Read-only access فقط
   - لا تستخدم Domain Admin

3. **Network Security**
   - Firewall rules محددة
   - VPN/Jump Server للـ Access
   - IP Whitelist

4. **Audit Logging**
   - سجل كل Discovery attempt
   - Track who/what/when
   - Alert on failures

---

## 📊 مثال PowerShell Script

```powershell
# Discovery Script
param(
    [string]$ApiUrl = "http://localhost:5000/api/v1/discovery",
    [string]$IpRange = "10.0.0.0/24"
)

# Scan Network
$body = @{
    ipRange = $IpRange
    methods = @("WMI", "SNMP")
} | ConvertTo-Json

Invoke-RestMethod -Uri "$ApiUrl/scan" -Method POST -Body $body -ContentType "application/json"

Write-Host "✅ Discovery started for $IpRange"
```

---

## 🎯 الخلاصة

النظام يدعم:
- ✅ Windows (WMI/WinRM)
- ✅ Linux (SSH)
- ✅ SNMP
- ✅ Active Directory
- ✅ VMware vCenter
- ✅ Network Scanning

**الأفضل للبدء:**
1. Active Directory (إذا موجود)
2. WMI للـ Windows
3. SSH للـ Linux
4. Schedule daily updates

---

## 📞 للمساعدة

راجع:
- `backend/src/ServerInventory.Infrastructure/Services/DiscoveryService.cs`
- `backend/src/ServerInventory.API/Controllers/DiscoveryController.cs`
- API Documentation في Swagger
