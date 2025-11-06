# تصميم النظام المعماري
## Server Inventory Management System

## 1. نظرة عامة على المعمارية

### 1.1 النمط المعماري (Architecture Pattern)
النظام يستخدم **Clean Architecture** مع **Domain-Driven Design (DDD)** لضمان:
- فصل واضح للمسؤوليات (Separation of Concerns)
- قابلية الاختبار العالية (Testability)
- سهولة الصيانة والتوسع (Maintainability & Scalability)
- استقلالية الطبقات (Layer Independence)

### 1.2 الطبقات الرئيسية

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   React UI   │  │  REST API    │  │  Agent API   │     │
│  │  (Next.js)   │  │  (ASP.NET)   │  │  (Minimal)   │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                   APPLICATION LAYER                          │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Use Cases (CQRS with MediatR)                     │    │
│  │  • Commands: CreateServer, UpdateServer, etc.      │    │
│  │  • Queries: GetServerById, GetAllServers, etc.     │    │
│  │  • Validators: FluentValidation                    │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Application Services                               │    │
│  │  • DiscoveryService                                │    │
│  │  • ReportService                                   │    │
│  │  • NotificationService                             │    │
│  │  • IntegrationService (AD/EDR/CMDB)               │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                            │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Entities (Rich Domain Models)                     │    │
│  │  • Server (Aggregate Root)                         │    │
│  │  • Owner                                           │    │
│  │  • EDRStatus                                       │    │
│  │  • NetworkInterface                                │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Value Objects                                      │    │
│  │  • IPAddress, MACAddress, FQDN                     │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Domain Events                                      │    │
│  │  • ServerDiscovered, EDRStatusChanged, etc.        │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Repository Interfaces                              │    │
│  │  • IServerRepository, IOwnerRepository             │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Domain Services                                    │    │
│  │  • ServerDeduplicationService                      │    │
│  │  • ComplianceCheckService                          │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                  INFRASTRUCTURE LAYER                        │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Data Persistence                                   │    │
│  │  • EF Core DbContext                               │    │
│  │  • Repository Implementations                       │    │
│  │  • Migrations                                      │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  External Services                                  │    │
│  │  • ActiveDirectoryClient                           │    │
│  │  • EDRApiClient (CrowdStrike/Defender)            │    │
│  │  • CMDBClient                                      │    │
│  │  • EmailService                                    │    │
│  │  • TeamsWebhookClient                             │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Discovery Implementations                          │    │
│  │  • WmiDiscoveryService                             │    │
│  │  • SshDiscoveryService                             │    │
│  │  • SnmpDiscoveryService                            │    │
│  └────────────────────────────────────────────────────┘    │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Cross-Cutting Concerns                            │    │
│  │  • Logging (Serilog)                               │    │
│  │  • Caching (Redis)                                 │    │
│  │  • Background Jobs (Hangfire)                      │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## 2. مكونات النظام الرئيسية

### 2.1 Discovery Engine (محرك الاكتشاف)

```
┌─────────────────────────────────────────┐
│       Discovery Orchestrator            │
│  (Hangfire Recurring Job - Every 6h)   │
└─────────────────────────────────────────┘
                  ↓
    ┌─────────────┼─────────────┐
    ↓             ↓             ↓
┌─────────┐  ┌─────────┐  ┌─────────┐
│   WMI   │  │   SSH   │  │  SNMP   │
│Discovery│  │Discovery│  │Discovery│
└─────────┘  └─────────┘  └─────────┘
    ↓             ↓             ↓
┌─────────────────────────────────────────┐
│      Data Normalization Service         │
│  • Validate data integrity              │
│  • Convert to standard format           │
│  • Extract common attributes            │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│     Deduplication Service               │
│  • Match by MAC Address (Primary)       │
│  • Match by IP + Hostname (Secondary)   │
│  • Match by FQDN (Tertiary)             │
│  • Handle Edge Cases                    │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│        Data Enrichment Service          │
│  • Query Active Directory               │
│  • Check EDR Status                     │
│  • Lookup CMDB Info                     │
│  • GeoIP Location                       │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│         Persist to Database             │
│  • Create/Update Server Record          │
│  • Log Audit Trail                      │
│  • Trigger Domain Events                │
└─────────────────────────────────────────┘
```

### 2.2 Integration Architecture (معمارية التكامل)

```
┌──────────────────────────────────────────────────────┐
│            Integration Service Layer                  │
└──────────────────────────────────────────────────────┘
         ↓              ↓              ↓
┌────────────┐  ┌────────────┐  ┌────────────┐
│  AD Sync   │  │  EDR Sync  │  │ CMDB Sync  │
│  Service   │  │  Service   │  │  Service   │
└────────────┘  └────────────┘  └────────────┘
      ↓                ↓                ↓
┌────────────┐  ┌────────────┐  ┌────────────┐
│ LDAP/Graph │  │ REST APIs  │  │ REST APIs  │
│    API     │  │CrowdStrike │  │ServiceNow  │
│            │  │Defender ATP│  │  vCenter   │
└────────────┘  └────────────┘  └────────────┘

Integration Patterns:
• Scheduled Sync (Hangfire Jobs)
• Event-Driven Sync (Domain Events)
• On-Demand Sync (User Triggered)
• Webhook Receivers (Real-time Updates)
```

### 2.3 Reporting Engine (محرك التقارير)

```
┌──────────────────────────────────────────┐
│        Report Generation Service          │
└──────────────────────────────────────────┘
                  ↓
    ┌─────────────┼─────────────┐
    ↓             ↓             ↓
┌─────────┐  ┌─────────┐  ┌─────────┐
│   PDF   │  │  Excel  │  │   CSV   │
│ Engine  │  │ Engine  │  │ Engine  │
│(QuestPDF│  │(EPPlus) │  │(CsvHelp)│
└─────────┘  └─────────┘  └─────────┘

Report Types:
1. Inventory Reports
   • Full Server Inventory
   • Servers by Owner
   • Servers by Department
   • Servers by Location

2. Security Reports
   • Servers without EDR
   • EDR Compliance Status
   • Vulnerability Summary
   • Patch Status

3. Compliance Reports
   • Servers without Owner
   • Inactive Servers (30+ days)
   • Decommissioned Servers
   • Configuration Drift

4. Executive Reports
   • Infrastructure Overview
   • KPI Dashboard Export
   • Trend Analysis
   • Cost Allocation (if available)

Delivery Methods:
• Download (Immediate)
• Email (Scheduled/On-Demand)
• Teams Channel (Automated)
• File Share (Network Storage)
```

## 3. تدفق البيانات (Data Flow)

### 3.1 Server Discovery Flow

```
1. Scheduler triggers Discovery Job
   └─> Hangfire Job: "DiscoverServersJob"
   
2. Load discovery targets from Database
   └─> IP Ranges, Specific Hosts, AD OUs
   
3. Parallel Discovery Execution
   └─> Thread Pool with configurable concurrency
   
4. For each target:
   a. Detect OS (ping + port scan)
   b. Choose appropriate discovery method
   c. Gather system information
   d. Capture errors for retry
   
5. Data Normalization
   └─> Convert to standard ServerDto
   
6. Deduplication Check
   └─> Query existing servers by identifiers
   
7. Data Enrichment
   └─> AD sync, EDR check, CMDB lookup
   
8. Persist Changes
   └─> Create/Update database records
   
9. Generate Notifications
   └─> New servers, changes, errors
   
10. Update Job Statistics
    └─> Success count, errors, duration
```

### 3.2 User Request Flow (API)

```
HTTP Request
    ↓
API Controller/Endpoint
    ↓
Authentication Middleware (JWT/Azure AD)
    ↓
Authorization Middleware (RBAC)
    ↓
Request Validation (FluentValidation)
    ↓
MediatR Handler (Command/Query)
    ↓
Domain Service (if needed)
    ↓
Repository (Data Access)
    ↓
Database (EF Core)
    ↓
Response Mapping (AutoMapper)
    ↓
HTTP Response (JSON)
```

## 4. قاعدة البيانات

### 4.1 استراتيجية التخزين

**Primary Storage: SQL Server**
- Structured data (Servers, Owners, etc.)
- Complex relationships
- ACID compliance
- Advanced querying capabilities

**Cache Layer: Redis**
- Dashboard KPIs (5 min TTL)
- User sessions
- Frequently accessed data
- Discovery job status

**File Storage: Local/Azure Blob**
- Generated reports
- Export files
- Audit attachments
- Discovery logs

### 4.2 Indexes Strategy

**Performance-Critical Indexes:**
```sql
-- Servers table
CREATE INDEX IX_Servers_Hostname ON Servers(Hostname);
CREATE INDEX IX_Servers_Status ON Servers(Status);
CREATE INDEX IX_Servers_OwnerId ON Servers(OwnerId);
CREATE INDEX IX_Servers_LastDiscovered ON Servers(LastDiscoveredAt);

-- NetworkInterfaces table
CREATE UNIQUE INDEX IX_NetworkInterfaces_MAC ON NetworkInterfaces(MACAddress);
CREATE INDEX IX_NetworkInterfaces_IP ON NetworkInterfaces(IPAddress);
CREATE INDEX IX_NetworkInterfaces_ServerId ON NetworkInterfaces(ServerId);

-- Composite indexes for common queries
CREATE INDEX IX_Servers_Status_Owner ON Servers(Status, OwnerId);
CREATE INDEX IX_Servers_Environment_Status ON Servers(Environment, Status);
```

### 4.3 Partitioning Strategy (Future)

للأنظمة الكبيرة (100K+ servers):
```sql
-- Partition AuditLogs by date
CREATE PARTITION FUNCTION PF_AuditLogs_Date (datetime2)
AS RANGE RIGHT FOR VALUES 
  ('2024-01-01', '2024-02-01', '2024-03-01', ...);

-- Keep recent data hot, archive old data
```

## 5. الأمان (Security)

### 5.1 Authentication & Authorization

```
Authentication Flow:
1. User accesses application
2. Redirect to Azure AD login
3. User authenticates
4. Azure AD returns JWT token
5. Token validation on each request
6. Claims extraction (roles, permissions)

Authorization Levels:
• Admin: Full system access
• Engineer: CRUD operations, discovery
• Security Officer: Read + security operations
• Viewer: Read-only access

Permission Matrix:
┌─────────────────┬───────┬──────────┬─────────┬────────┐
│ Action          │ Admin │ Engineer │ SecOff  │ Viewer │
├─────────────────┼───────┼──────────┼─────────┼────────┤
│ View Servers    │  ✓    │    ✓     │    ✓    │   ✓    │
│ Create Server   │  ✓    │    ✓     │    ✗    │   ✗    │
│ Edit Server     │  ✓    │    ✓     │    ✗    │   ✗    │
│ Delete Server   │  ✓    │    ✗     │    ✗    │   ✗    │
│ Assign Owner    │  ✓    │    ✓     │    ✗    │   ✗    │
│ Run Discovery   │  ✓    │    ✓     │    ✗    │   ✗    │
│ View EDR Status │  ✓    │    ✓     │    ✓    │   ✓    │
│ Manage EDR      │  ✓    │    ✗     │    ✓    │   ✗    │
│ View Reports    │  ✓    │    ✓     │    ✓    │   ✓    │
│ Generate Report │  ✓    │    ✓     │    ✓    │   ✓    │
│ Schedule Report │  ✓    │    ✓     │    ✗    │   ✗    │
│ View Audit Logs │  ✓    │    ✗     │    ✗    │   ✗    │
│ Manage Users    │  ✓    │    ✗     │    ✗    │   ✗    │
│ System Config   │  ✓    │    ✗     │    ✗    │   ✗    │
└─────────────────┴───────┴──────────┴─────────┴────────┘
```

### 5.2 Data Protection

```
Encryption at Rest:
• SQL Server TDE (Transparent Data Encryption)
• Encrypted fields: Credentials, API Keys
• AES-256 for sensitive data

Encryption in Transit:
• HTTPS/TLS 1.3 only
• Certificate pinning for integrations
• Secure WebSocket connections

Secrets Management:
• Azure Key Vault integration
• Environment-specific secrets
• Rotation policies
• Audit access logs
```

### 5.3 API Security

```
Rate Limiting:
• 100 requests/minute per user
• 1000 requests/hour per IP
• Exponential backoff on violations

Input Validation:
• FluentValidation for all inputs
• SQL injection prevention (EF Core)
• XSS protection (output encoding)
• CSRF tokens for state-changing operations

API Versioning:
• URL-based: /api/v1/servers
• Header-based: api-version: 1.0
• Deprecation warnings
```

## 6. المراقبة والتشخيص (Monitoring)

### 6.1 Logging Strategy

```
Log Levels:
• Trace: Detailed discovery operations
• Debug: Development debugging
• Information: Key business events
• Warning: Recoverable errors
• Error: Unhandled exceptions
• Critical: System failures

Structured Logging (Serilog):
• JSON format
• Correlation IDs for tracing
• Performance metrics
• User context

Log Destinations:
• File (rotating, 100MB max)
• Database (critical errors only)
• Azure Application Insights
• ELK Stack (optional)
```

### 6.2 Metrics & KPIs

```
System Health Metrics:
• API response times (p50, p95, p99)
• Database query performance
• Discovery job success rate
• Cache hit ratio
• Error rate by endpoint

Business Metrics:
• Total servers in inventory
• Discovery coverage %
• Servers without owner
• EDR compliance rate
• Average time to assign owner
```

### 6.3 Alerting Rules

```
Critical Alerts:
• API down > 5 minutes
• Database connection failed
• Discovery job failed 3x consecutively
• Disk space < 10%
• CPU usage > 90% for 10 min

Warning Alerts:
• Slow API response (>2s)
• High error rate (>5%)
• EDR compliance < 95%
• Unassigned servers > 50
• Stale data > 7 days
```

## 7. قابلية التوسع (Scalability)

### 7.1 Horizontal Scaling

```
Application Tier:
• Stateless API instances
• Load balancer (NGINX/Azure LB)
• Session state in Redis
• Auto-scaling based on CPU/Memory

Background Jobs:
• Multiple Hangfire servers
• Job queue distribution
• Priority-based processing
• Parallel discovery execution
```

### 7.2 Vertical Scaling Considerations

```
Database:
• Connection pooling
• Read replicas for reports
• Indexed views for complex queries
• Materialized aggregates

Caching:
• Redis cluster for HA
• Cache invalidation strategy
• Distributed caching
• Local memory cache (L1)
```

## 8. استراتيجية النشر (Deployment)

### 8.1 Environments

```
Development → Staging → Production

Development:
• Local development
• Feature branches
• Unit tests
• Integration tests

Staging:
• Pre-production testing
• UAT environment
• Performance testing
• Security scanning

Production:
• Blue-Green deployment
• Canary releases
• Automated rollback
• Health checks
```

### 8.2 CI/CD Pipeline

```
Source Control (Git)
    ↓
Build (dotnet build, npm build)
    ↓
Test (Unit + Integration)
    ↓
Code Quality (SonarQube)
    ↓
Security Scan (OWASP)
    ↓
Docker Build
    ↓
Push to Registry
    ↓
Deploy to Staging
    ↓
Automated Tests
    ↓
Manual Approval
    ↓
Deploy to Production
    ↓
Post-Deployment Validation
```

## 9. خطة التعافي من الكوارث (DR)

### 9.1 Backup Strategy

```
Database Backups:
• Full backup: Daily at 2 AM
• Differential: Every 6 hours
• Transaction log: Every 15 minutes
• Retention: 30 days
• Off-site replication

Application Backups:
• Configuration files
• Custom reports
• User preferences
• Integration credentials
```

### 9.2 Recovery Objectives

```
RPO (Recovery Point Objective): 15 minutes
RTO (Recovery Time Objective): 2 hours

High Availability:
• Active-Passive SQL Server
• Redis Sentinel for cache
• Multi-region deployment (optional)
• Health monitoring & auto-failover
```

## 10. خارطة الطريق (Roadmap)

### Phase 1: MVP (2-3 months)
- ✅ Core server inventory
- ✅ Manual server entry
- ✅ Basic WMI/SSH discovery
- ✅ Simple dashboard
- ✅ Owner assignment
- ✅ Basic reports (PDF/Excel)

### Phase 2: Enhanced Features (3-4 months)
- ✅ EDR integration
- ✅ Active Directory sync
- ✅ Advanced discovery
- ✅ Scheduled reports
- ✅ Email notifications
- ✅ Audit logging

### Phase 3: Enterprise Features (4-6 months)
- ✅ CMDB integration
- ✅ Teams notifications
- ✅ Advanced analytics
- ✅ Custom dashboards
- ✅ Workflow automation
- ✅ Mobile-responsive UI

### Phase 4: Advanced Capabilities (Ongoing)
- Machine learning for anomaly detection
- Predictive maintenance
- Cost optimization recommendations
- Self-service portal
- API marketplace
- Multi-tenancy support
