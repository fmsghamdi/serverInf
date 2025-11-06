# API Documentation
## Server Inventory Management System

**Base URL:** `https://api.serverinventory.com/api/v1`

**Authentication:** Bearer Token (JWT) or Azure AD OAuth2

---

## Table of Contents

1. [Authentication](#authentication)
2. [Servers API](#servers-api)
3. [Owners API](#owners-api)
4. [Discovery API](#discovery-api)
5. [Reports API](#reports-api)
6. [EDR Status API](#edr-status-api)
7. [Dashboard API](#dashboard-api)
8. [Users & Roles API](#users--roles-api)
9. [Notifications API](#notifications-api)
10. [Integration API](#integration-api)
11. [Error Handling](#error-handling)
12. [Rate Limiting](#rate-limiting)

---

## Authentication

### Login
```http
POST /auth/login
Content-Type: application/json

{
  "username": "user@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "refresh_token_here",
  "expiresIn": 3600,
  "user": {
    "id": "guid",
    "username": "user@example.com",
    "displayName": "John Doe",
    "role": "Engineer",
    "permissions": ["servers.read", "servers.write"]
  }
}
```

### Azure AD Login
```http
GET /auth/azure-ad/login
```
Redirects to Azure AD login page.

### Refresh Token
```http
POST /auth/refresh
Content-Type: application/json

{
  "refreshToken": "refresh_token_here"
}
```

### Logout
```http
POST /auth/logout
Authorization: Bearer {token}
```

---

## Servers API

### Get All Servers
```http
GET /servers?page=1&pageSize=50&status=Active&environment=Production
Authorization: Bearer {token}
```

**Query Parameters:**
- `page` (int, default: 1): Page number
- `pageSize` (int, default: 50, max: 100): Items per page
- `status` (string): Active, Inactive, Maintenance, Decommissioned
- `environment` (string): Production, Development, Testing, Staging, DR, QA
- `serverType` (string): Physical, Virtual, Cloud
- `ownerId` (guid): Filter by owner
- `locationId` (guid): Filter by location
- `hasEDR` (bool): Filter servers with/without EDR
- `hasOwner` (bool): Filter servers with/without owner
- `search` (string): Search in hostname, FQDN
- `sortBy` (string): Field to sort by
- `sortOrder` (string): asc, desc

**Response:**
```json
{
  "data": [
    {
      "id": "guid",
      "hostname": "srv-web-01",
      "fqdn": "srv-web-01.contoso.com",
      "domainName": "contoso.com",
      "serverType": "Virtual",
      "environment": "Production",
      "status": "Active",
      "owner": {
        "id": "guid",
        "name": "John Doe",
        "email": "john.doe@contoso.com",
        "department": "IT Operations"
      },
      "location": {
        "id": "guid",
        "name": "DC-RUH-01",
        "city": "Riyadh",
        "dataCenter": "Primary DC"
      },
      "operatingSystem": {
        "name": "Windows Server 2022",
        "version": "21H2",
        "architecture": "x64"
      },
      "hardware": {
        "cpuCores": 8,
        "ramTotalGB": 32,
        "cpuModel": "Intel Xeon E5-2680"
      },
      "edrStatus": {
        "vendor": "CrowdStrike",
        "isInstalled": true,
        "complianceStatus": "Compliant",
        "lastSeenAt": "2025-10-28T10:00:00Z"
      },
      "networkInterfaces": [
        {
          "interfaceName": "Ethernet0",
          "ipAddress": "10.20.30.40",
          "macAddress": "00:15:5D:00:00:01",
          "isPrimary": true
        }
      ],
      "lastDiscoveredAt": "2025-10-28T09:00:00Z",
      "createdAt": "2025-01-15T08:00:00Z"
    }
  ],
  "pagination": {
    "currentPage": 1,
    "pageSize": 50,
    "totalPages": 10,
    "totalCount": 500,
    "hasNext": true,
    "hasPrevious": false
  }
}
```

### Get Server by ID
```http
GET /servers/{id}
Authorization: Bearer {token}
```

**Response:**
```json
{
  "id": "guid",
  "hostname": "srv-web-01",
  "fqdn": "srv-web-01.contoso.com",
  "serialNumber": "VMware-56 4d 1a 2b...",
  "manufacturer": "VMware, Inc.",
  "model": "Virtual Machine",
  "serverType": "Virtual",
  "environment": "Production",
  "status": "Active",
  "purchaseDate": "2024-01-15",
  "warrantyExpiry": "2027-01-15",
  "owner": { /* full owner object */ },
  "location": { /* full location object */ },
  "operatingSystem": {
    "name": "Windows Server 2022",
    "version": "21H2",
    "architecture": "x64",
    "buildNumber": "20348",
    "installDate": "2024-02-01",
    "lastBootTime": "2025-10-20T08:00:00Z",
    "licenseStatus": "Licensed"
  },
  "hardware": {
    "cpuModel": "Intel Xeon E5-2680 v4",
    "cpuCores": 8,
    "cpuThreads": 16,
    "cpuSpeed": 2.40,
    "ramTotalGB": 32.00,
    "ramUsedGB": 18.50,
    "biosVersion": "6.00",
    "biosManufacturer": "Phoenix Technologies LTD"
  },
  "storageDevices": [
    {
      "driveLetter": "C:",
      "fileSystem": "NTFS",
      "totalSizeGB": 100,
      "usedSizeGB": 45,
      "freeSpaceGB": 55,
      "usagePercent": 45,
      "isSystemDrive": true,
      "driveType": "SSD"
    }
  ],
  "networkInterfaces": [ /* array */ ],
  "edrStatus": { /* full EDR object */ },
  "activeDirectoryInfo": {
    "isDomainJoined": true,
    "domainName": "contoso.com",
    "organizationalUnit": "OU=Servers,OU=Production,DC=contoso,DC=com",
    "lastSyncAt": "2025-10-28T08:00:00Z"
  },
  "applications": [
    {
      "name": "Microsoft SQL Server",
      "version": "2022",
      "vendor": "Microsoft",
      "installDate": "2024-03-01",
      "installPath": "C:\\Program Files\\Microsoft SQL Server"
    }
  ],
  "tags": [
    {
      "name": "Web Server",
      "color": "#3B82F6",
      "category": "Role"
    }
  ],
  "complianceChecks": [
    {
      "checkType": "EDR",
      "checkName": "EDR Agent Installed",
      "status": "Pass",
      "lastCheckedAt": "2025-10-28T10:00:00Z"
    }
  ],
  "notes": "Production web server for customer portal",
  "lastDiscoveredAt": "2025-10-28T09:00:00Z",
  "createdAt": "2025-01-15T08:00:00Z",
  "lastModifiedAt": "2025-10-28T09:05:00Z"
}
```

### Create Server
```http
POST /servers
Authorization: Bearer {token}
Content-Type: application/json

{
  "hostname": "srv-app-05",
  "fqdn": "srv-app-05.contoso.com",
  "serverType": "Virtual",
  "environment": "Production",
  "status": "Active",
  "ownerId": "guid",
  "locationId": "guid",
  "operatingSystem": {
    "name": "Windows Server 2022",
    "version": "21H2",
    "architecture": "x64"
  },
  "hardware": {
    "cpuCores": 4,
    "ramTotalGB": 16
  },
  "networkInterfaces": [
    {
      "interfaceName": "Ethernet0",
      "ipAddress": "10.20.30.50",
      "macAddress": "00:15:5D:00:00:05"
    }
  ],
  "tags": ["Web Server", "Production"],
  "notes": "Application server for internal tools"
}
```

**Response:** 201 Created
```json
{
  "id": "newly-created-guid",
  "hostname": "srv-app-05",
  /* full server object */
}
```

### Update Server
```http
PUT /servers/{id}
Authorization: Bearer {token}
Content-Type: application/json

{
  "status": "Maintenance",
  "ownerId": "new-owner-guid",
  "notes": "Updated notes"
}
```

**Response:** 200 OK

### Patch Server (Partial Update)
```http
PATCH /servers/{id}
Authorization: Bearer {token}
Content-Type: application/json-patch+json

[
  {
    "op": "replace",
    "path": "/status",
    "value": "Active"
  },
  {
    "op": "replace",
    "path": "/ownerId",
    "value": "guid"
  }
]
```

### Delete Server (Soft Delete)
```http
DELETE /servers/{id}
Authorization: Bearer {token}
```

**Response:** 204 No Content

### Assign Owner
```http
POST /servers/{id}/assign-owner
Authorization: Bearer {token}
Content-Type: application/json

{
  "ownerId": "guid"
}
```

### Add Tags
```http
POST /servers/{id}/tags
Authorization: Bearer {token}
Content-Type: application/json

{
  "tagIds": ["guid1", "guid2"]
}
```

### Get Server Audit History
```http
GET /servers/{id}/audit-history?page=1&pageSize=20
Authorization: Bearer {token}
```

**Response:**
```json
{
  "data": [
    {
      "id": "guid",
      "action": "Updated",
      "changes": {
        "status": {
          "before": "Active",
          "after": "Maintenance"
        }
      },
      "changedBy": "John Doe",
      "changedAt": "2025-10-28T10:00:00Z",
      "ipAddress": "192.168.1.100"
    }
  ],
  "pagination": { /* pagination object */ }
}
```

---

## Owners API

### Get All Owners
```http
GET /owners?page=1&pageSize=50&department=IT
Authorization: Bearer {token}
```

**Response:**
```json
{
  "data": [
    {
      "id": "guid",
      "name": "John Doe",
      "email": "john.doe@contoso.com",
      "department": "IT Operations",
      "phone": "+966501234567",
      "title": "Senior Systems Administrator",
      "manager": {
        "id": "guid",
        "name": "Jane Smith",
        "email": "jane.smith@contoso.com"
      },
      "serverCount": 25,
      "isActive": true
    }
  ],
  "pagination": { /* pagination object */ }
}
```

### Get Owner by ID
```http
GET /owners/{id}
Authorization: Bearer {token}
```

### Get Owner's Servers
```http
GET /owners/{id}/servers?page=1&pageSize=50
Authorization: Bearer {token}
```

### Create Owner
```http
POST /owners
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Ahmed Ali",
  "email": "ahmed.ali@contoso.com",
  "department": "Database Administration",
  "phone": "+966502345678",
  "title": "Database Administrator",
  "managerId": "guid"
}
```

### Update Owner
```http
PUT /owners/{id}
Authorization: Bearer {token}
Content-Type: application/json
```

### Sync from Active Directory
```http
POST /owners/sync-from-ad
Authorization: Bearer {token}
Content-Type: application/json

{
  "ouPath": "OU=IT,DC=contoso,DC=com",
  "syncMode": "Incremental"
}
```

---

## Discovery API

### Get All Discovery Jobs
```http
GET /discovery/jobs?page=1&pageSize=20&status=Completed
Authorization: Bearer {token}
```

**Response:**
```json
{
  "data": [
    {
      "id": "guid",
      "jobType": "Full",
      "status": "Completed",
      "startedAt": "2025-10-28T08:00:00Z",
      "completedAt": "2025-10-28T08:45:00Z",
      "duration": 2700,
      "serversTargeted": 100,
      "serversDiscovered": 95,
      "serversUpdated": 85,
      "errorCount": 5,
      "triggeredBy": "admin@contoso.com"
    }
  ],
  "pagination": { /* pagination object */ }
}
```

### Get Discovery Job Details
```http
GET /discovery/jobs/{id}
Authorization: Bearer {token}
```

### Start Discovery Job
```http
POST /discovery/jobs
Authorization: Bearer {token}
Content-Type: application/json

{
  "jobType": "Targeted",
  "configuration": {
    "targets": [
      {
        "type": "IPRange",
        "value": "10.20.30.0/24"
      },
      {
        "type": "Hostname",
        "value": "srv-web-01.contoso.com"
      }
    ],
    "methods": ["WMI", "SSH"],
    "credentialIds": ["guid1", "guid2"],
    "parallelism": 10,
    "timeout": 300
  }
}
```

**Response:** 202 Accepted
```json
{
  "id": "guid",
  "status": "Pending",
  "message": "Discovery job queued successfully"
}
```

### Get Discovery Results
```http
GET /discovery/jobs/{id}/results?page=1&pageSize=50&status=Failed
Authorization: Bearer {token}
```

### Cancel Discovery Job
```http
POST /discovery/jobs/{id}/cancel
Authorization: Bearer {token}
```

### Get Discovery Credentials
```http
GET /discovery/credentials
Authorization: Bearer {token}
```

### Create Discovery Credential
```http
POST /discovery/credentials
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Windows Domain Admin",
  "credentialType": "Windows",
  "username": "CONTOSO\\DiscoveryAdmin",
  "password": "encrypted_password",
  "domain": "CONTOSO",
  "description": "Domain admin for server discovery"
}
```

---

## Reports API

### Get All Reports
```http
GET /reports?page=1&pageSize=20&type=Security
Authorization: Bearer {token}
```

**Response:**
```json
{
  "data": [
    {
      "id": "guid",
      "name": "Servers Without EDR",
      "description": "List of all servers without EDR protection",
      "type": "Security",
      "format": "PDF",
      "isScheduled": true,
      "schedule": "0 8 * * MON",
      "createdBy": "admin@contoso.com",
      "createdAt": "2025-01-15T10:00:00Z"
    }
  ],
  "pagination": { /* pagination object */ }
}
```

### Get Report by ID
```http
GET /reports/{id}
Authorization: Bearer {token}
```

### Create Report
```http
POST /reports
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Monthly Server Inventory",
  "description": "Complete server inventory report",
  "type": "Inventory",
  "format": "Excel",
  "query": {
    "filters": {
      "status": "Active",
      "environment": "Production"
    },
    "fields": ["hostname", "owner", "location", "operatingSystem"]
  },
  "isScheduled": true,
  "schedule": "0 9 1 * *",
  "recipients": ["manager@contoso.com", "team@contoso.com"]
}
```

### Execute Report
```http
POST /reports/{id}/execute
Authorization: Bearer {token}
Content-Type: application/json

{
  "format": "PDF",
  "parameters": {
    "startDate": "2025-10-01",
    "endDate": "2025-10-31"
  }
}
```

**Response:** 202 Accepted
```json
{
  "executionId": "guid",
  "status": "Processing",
  "message": "Report generation started"
}
```

### Get Report Execution Status
```http
GET /reports/executions/{executionId}
Authorization: Bearer {token}
```

**Response:**
```json
{
  "id": "guid",
  "reportId": "guid",
  "status": "Success",
  "filePath": "/reports/2025/10/monthly-inventory-20251028.pdf",
  "downloadUrl": "https://api.serverinventory.com/api/v1/reports/executions/guid/download",
  "fileSize": 2048576,
  "recordCount": 500,
  "executedAt": "2025-10-28T10:00:00Z",
  "duration": 45
}
```

### Download Report
```http
GET /reports/executions/{executionId}/download
Authorization: Bearer {token}
```

**Response:** Binary file (PDF/Excel/CSV)

### Get Report Executions History
```http
GET /reports/{id}/executions?page=1&pageSize=20
Authorization: Bearer {token}
```

---

## EDR Status API

### Get EDR Overview
```http
GET /edr/overview
Authorization: Bearer {token}
```

**Response:**
```json
{
  "totalServers": 500,
  "serversWithEDR": 450,
  "serversWithoutEDR": 50,
  "complianceRate": 90.0,
  "byVendor": [
    {
      "vendor": "CrowdStrike",
      "count": 300,
      "compliant": 295,
      "nonCompliant": 5
    },
    {
      "vendor": "Defender",
      "count": 150,
      "compliant": 145,
      "nonCompliant": 5
    }
  ],
  "byStatus": {
    "compliant": 440,
    "nonCompliant": 10,
    "partial": 0,
    "unknown": 0,
    "notInstalled": 50
  }
}
```

### Get Servers Without EDR
```http
GET /edr/servers-without-edr?page=1&pageSize=50
Authorization: Bearer {token}
```

### Get Non-Compliant Servers
```http
GET /edr/non-compliant?page=1&pageSize=50&severity=Critical
Authorization: Bearer {token}
```

### Update EDR Status
```http
PUT /edr/{serverId}
Authorization: Bearer {token}
Content-Type: application/json

{
  "vendor": "CrowdStrike",
  "agentVersion": "7.15.17303",
  "isInstalled": true,
  "isRunning": true,
  "complianceStatus": "Compliant",
  "lastSeenAt": "2025-10-28T10:00:00Z"
}
```

### Sync from EDR Console
```http
POST /edr/sync
Authorization: Bearer {token}
Content-Type: application/json

{
  "vendor": "CrowdStrike",
  "syncMode": "Full"
}
```

---

## Dashboard API

### Get Dashboard KPIs
```http
GET /dashboard/kpis
Authorization: Bearer {token}
```

**Response:**
```json
{
  "totalActiveServers": 500,
  "serversWithoutOwner": 25,
  "serversWithoutEDR": 50,
  "staleServers": 15,
  "physicalServers": 200,
  "virtualServers": 300,
  "productionServers": 350,
  "complianceRate": 90.0,
  "discoverySuccessRate": 95.0,
  "lastDiscoveryRun": "2025-10-28T08:00:00Z"
}
```

### Get Server Distribution
```http
GET /dashboard/distribution?groupBy=environment
Authorization: Bearer {token}
```

**Response:**
```json
{
  "groupBy": "environment",
  "data": [
    {
      "key": "Production",
      "count": 350,
      "percentage": 70.0
    },
    {
      "key": "Development",
      "count": 100,
      "percentage": 20.0
    },
    {
      "key": "Testing",
      "count": 50,
      "percentage": 10.0
    }
  ]
}
```

### Get Trending Data
```http
GET /dashboard/trends?metric=serverCount&period=30days
Authorization: Bearer {token}
```

**Response:**
```json
{
  "metric": "serverCount",
  "perio
