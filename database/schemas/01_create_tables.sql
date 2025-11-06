-- =============================================
-- Server Inventory Management System
-- Database Schema - SQL Server
-- Version: 1.0
-- =============================================

USE master;
GO

-- Create Database
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'ServerInventoryDB')
BEGIN
    CREATE DATABASE ServerInventoryDB;
END
GO

USE ServerInventoryDB;
GO

-- =============================================
-- Core Tables
-- =============================================

-- Locations Table
CREATE TABLE Locations (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    Building NVARCHAR(50),
    Floor NVARCHAR(20),
    Room NVARCHAR(20),
    City NVARCHAR(100),
    Country NVARCHAR(100),
    DataCenter NVARCHAR(100),
    Coordinates NVARCHAR(50), -- Lat,Long
    Description NVARCHAR(500),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT UK_Locations_Name UNIQUE (Name)
);
GO

-- Owners Table
CREATE TABLE Owners (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    Department NVARCHAR(100),
    Phone NVARCHAR(50),
    ManagerId UNIQUEIDENTIFIER,
    ActiveDirectoryId NVARCHAR(255),
    EmployeeId NVARCHAR(50),
    Title NVARCHAR(100),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Owners_Manager FOREIGN KEY (ManagerId) REFERENCES Owners(Id),
    CONSTRAINT UK_Owners_Email UNIQUE (Email)
);
GO

-- Servers Table (Main Aggregate Root)
CREATE TABLE Servers (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Hostname NVARCHAR(255) NOT NULL,
    FQDN NVARCHAR(500),
    DomainName NVARCHAR(255),
    SerialNumber NVARCHAR(100),
    AssetTag NVARCHAR(100),
    Manufacturer NVARCHAR(100),
    Model NVARCHAR(100),
    ServerType NVARCHAR(20) NOT NULL CHECK (ServerType IN ('Physical', 'Virtual', 'Cloud')),
    Environment NVARCHAR(20) NOT NULL CHECK (Environment IN ('Production', 'Development', 'Testing', 'Staging', 'DR', 'QA')),
    LocationId UNIQUEIDENTIFIER,
    OwnerId UNIQUEIDENTIFIER,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Active', 'Inactive', 'Maintenance', 'Decommissioned', 'Planned')),
    PurchaseDate DATE,
    WarrantyExpiry DATE,
    IsDiscoverable BIT NOT NULL DEFAULT 1,
    LastDiscoveredAt DATETIME2,
    LastModifiedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    LastModifiedBy UNIQUEIDENTIFIER,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy UNIQUEIDENTIFIER,
    IsDeleted BIT NOT NULL DEFAULT 0,
    DeletedAt DATETIME2,
    DeletedBy UNIQUEIDENTIFIER,
    Notes NVARCHAR(MAX),
    CONSTRAINT FK_Servers_Location FOREIGN KEY (LocationId) REFERENCES Locations(Id),
    CONSTRAINT FK_Servers_Owner FOREIGN KEY (OwnerId) REFERENCES Owners(Id),
    CONSTRAINT UK_Servers_Hostname UNIQUE (Hostname)
);
GO

-- Operating Systems Table
CREATE TABLE OperatingSystems (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    Name NVARCHAR(255) NOT NULL, -- e.g., Windows Server 2022, RHEL 8.5
    Version NVARCHAR(100),
    Architecture NVARCHAR(20) CHECK (Architecture IN ('x64', 'x86', 'ARM64', 'ARM')),
    Edition NVARCHAR(100),
    BuildNumber NVARCHAR(50),
    InstallDate DATE,
    LastBootTime DATETIME2,
    Kernel NVARCHAR(100),
    ServicePack NVARCHAR(50),
    LicenseStatus NVARCHAR(50),
    LicenseKey NVARCHAR(100), -- Encrypted
    TimeZone NVARCHAR(100),
    Locale NVARCHAR(50),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_OperatingSystems_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT UK_OperatingSystems_Server UNIQUE (ServerId)
);
GO

-- Hardware Table
CREATE TABLE Hardware (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    CPUModel NVARCHAR(255),
    CPUCores INT,
    CPUThreads INT,
    CPUSpeed DECIMAL(10,2), -- GHz
    CPUUsagePercent DECIMAL(5,2),
    RAMTotalGB DECIMAL(10,2),
    RAMUsedGB DECIMAL(10,2),
    RAMSpeed INT, -- MHz
    RAMType NVARCHAR(50), -- DDR4, DDR5, etc.
    PowerStatus NVARCHAR(50),
    BIOSVersion NVARCHAR(100),
    BIOSManufacturer NVARCHAR(100),
    BIOSDate DATE,
    ChassisType NVARCHAR(50),
    FormFactor NVARCHAR(50),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_Hardware_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT UK_Hardware_Server UNIQUE (ServerId)
);
GO

-- Storage Devices Table
CREATE TABLE StorageDevices (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    DriveLetter NVARCHAR(10),
    DeviceName NVARCHAR(255),
    FileSystem NVARCHAR(50),
    TotalSizeGB DECIMAL(10,2),
    UsedSizeGB DECIMAL(10,2),
    FreeSpaceGB DECIMAL(10,2),
    UsagePercent DECIMAL(5,2),
    MountPoint NVARCHAR(500),
    VolumeLabel NVARCHAR(100),
    IsSystemDrive BIT NOT NULL DEFAULT 0,
    IsBootable BIT NOT NULL DEFAULT 0,
    DriveType NVARCHAR(50) CHECK (DriveType IN ('HDD', 'SSD', 'NVMe', 'Network', 'Virtual')),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_StorageDevices_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE
);
GO

-- Network Interfaces Table
CREATE TABLE NetworkInterfaces (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    InterfaceName NVARCHAR(255) NOT NULL,
    MACAddress NVARCHAR(17) NOT NULL,
    IPAddress NVARCHAR(45), -- IPv4 or IPv6
    SubnetMask NVARCHAR(45),
    Gateway NVARCHAR(45),
    DNSServers NVARCHAR(500), -- JSON array
    DHCPEnabled BIT NOT NULL DEFAULT 0,
    DHCPServer NVARCHAR(45),
    VLANId INT,
    Speed NVARCHAR(50), -- e.g., 1 Gbps, 10 Gbps
    Duplex NVARCHAR(20),
    InterfaceType NVARCHAR(50), -- Ethernet, WiFi, etc.
    Status NVARCHAR(20) CHECK (Status IN ('Up', 'Down', 'Testing', 'Unknown')),
    IsManagementInterface BIT NOT NULL DEFAULT 0,
    IsPrimary BIT NOT NULL DEFAULT 0,
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_NetworkInterfaces_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE
);
GO

-- EDR Status Table
CREATE TABLE EDRStatus (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    Vendor NVARCHAR(50) NOT NULL CHECK (Vendor IN ('CrowdStrike', 'Defender', 'SentinelOne', 'Carbon Black', 'Trend Micro', 'McAfee', 'Symantec', 'Other')),
    ProductName NVARCHAR(100),
    AgentVersion NVARCHAR(50),
    AgentId NVARCHAR(255),
    IsInstalled BIT NOT NULL DEFAULT 0,
    IsRunning BIT NOT NULL DEFAULT 0,
    LastSeenAt DATETIME2,
    LastPolicyUpdate DATETIME2,
    PolicyVersion NVARCHAR(50),
    ThreatCount INT DEFAULT 0,
    QuarantineCount INT DEFAULT 0,
    ComplianceStatus NVARCHAR(50) CHECK (ComplianceStatus IN ('Compliant', 'Non-Compliant', 'Partial', 'Unknown')),
    ComplianceDetails NVARCHAR(MAX), -- JSON
    LastScanDate DATETIME2,
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_EDRStatus_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT UK_EDRStatus_Server UNIQUE (ServerId)
);
GO

-- Active Directory Info Table
CREATE TABLE ActiveDirectoryInfo (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    IsDomainJoined BIT NOT NULL DEFAULT 0,
    DomainName NVARCHAR(255),
    OrganizationalUnit NVARCHAR(500),
    ComputerObjectDN NVARCHAR(1000),
    ADSiteName NVARCHAR(255),
    DomainController NVARCHAR(255),
    LastSyncAt DATETIME2,
    LastPasswordChange DATETIME2,
    AccountEnabled BIT,
    PasswordExpiry DATETIME2,
    GPOsApplied NVARCHAR(MAX), -- JSON array
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_ActiveDirectoryInfo_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT UK_ActiveDirectoryInfo_Server UNIQUE (ServerId)
);
GO

-- Applications Table
CREATE TABLE Applications (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(255) NOT NULL,
    Vendor NVARCHAR(255),
    Version NVARCHAR(100),
    Category NVARCHAR(100),
    Description NVARCHAR(1000),
    LicenseType NVARCHAR(100),
    SupportLevel NVARCHAR(50),
    EOLDate DATE,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT UK_Applications_Name_Version UNIQUE (Name, Version)
);
GO

-- Server Applications (Many-to-Many)
CREATE TABLE ServerApplications (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    ApplicationId UNIQUEIDENTIFIER NOT NULL,
    InstallDate DATE,
    InstallPath NVARCHAR(500),
    InstallSize DECIMAL(10,2), -- MB
    IsActive BIT NOT NULL DEFAULT 1,
    LicenseKey NVARCHAR(255), -- Encrypted
    InstalledBy NVARCHAR(255),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_ServerApplications_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT FK_ServerApplications_Application FOREIGN KEY (ApplicationId) REFERENCES Applications(Id),
    CONSTRAINT UK_ServerApplications_Unique UNIQUE (ServerId, ApplicationId)
);
GO

-- Tags Table
CREATE TABLE Tags (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    Color NVARCHAR(7), -- HEX color code
    Category NVARCHAR(100),
    Description NVARCHAR(500),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy UNIQUEIDENTIFIER,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT UK_Tags_Name UNIQUE (Name)
);
GO

-- Server Tags (Many-to-Many)
CREATE TABLE ServerTags (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    TagId UNIQUEIDENTIFIER NOT NULL,
    AssignedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    AssignedBy UNIQUEIDENTIFIER,
    CONSTRAINT FK_ServerTags_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT FK_ServerTags_Tag FOREIGN KEY (TagId) REFERENCES Tags(Id),
    CONSTRAINT UK_ServerTags_Unique UNIQUE (ServerId, TagId)
);
GO

-- =============================================
-- Audit & Compliance Tables
-- =============================================

-- Audit Logs Table
CREATE TABLE AuditLogs (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    EntityType NVARCHAR(100) NOT NULL, -- Server, Owner, EDRStatus, etc.
    EntityId UNIQUEIDENTIFIER NOT NULL,
    Action NVARCHAR(50) NOT NULL CHECK (Action IN ('Created', 'Updated', 'Deleted', 'Viewed', 'Exported')),
    Changes NVARCHAR(MAX), -- JSON: {"before": {}, "after": {}}
    ChangedBy UNIQUEIDENTIFIER,
    ChangedByName NVARCHAR(255),
    ChangedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    IPAddress NVARCHAR(45),
    UserAgent NVARCHAR(500),
    SessionId NVARCHAR(100)
);
GO

-- Compliance Checks Table
CREATE TABLE ComplianceChecks (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    CheckType NVARCHAR(50) NOT NULL CHECK (CheckType IN ('EDR', 'Patching', 'Backup', 'Configuration', 'Security', 'License')),
    CheckName NVARCHAR(255) NOT NULL,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Pass', 'Fail', 'Warning', 'NotApplicable')),
    Severity NVARCHAR(20) CHECK (Severity IN ('Critical', 'High', 'Medium', 'Low', 'Info')),
    LastCheckedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    NextCheckAt DATETIME2,
    Details NVARCHAR(MAX), -- JSON
    Remediation NVARCHAR(MAX),
    ResponsibleParty UNIQUEIDENTIFIER,
    CONSTRAINT FK_ComplianceChecks_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE
);
GO

-- =============================================
-- Discovery & Scanning Tables
-- =============================================

-- Discovery Jobs Table
CREATE TABLE DiscoveryJobs (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    JobType NVARCHAR(50) NOT NULL CHECK (JobType IN ('Full', 'Incremental', 'Targeted', 'OnDemand')),
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Pending', 'Running', 'Completed', 'Failed', 'Cancelled')),
    StartedAt DATETIME2,
    CompletedAt DATETIME2,
    Duration INT, -- Seconds
    ServersTargeted INT DEFAULT 0,
    ServersDiscovered INT DEFAULT 0,
    ServersUpdated INT DEFAULT 0,
    ErrorCount INT DEFAULT 0,
    Configuration NVARCHAR(MAX), -- JSON: IP ranges, credentials, options
    TriggeredBy UNIQUEIDENTIFIER,
    TriggeredByName NVARCHAR(255),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);
GO

-- Discovery Results Table
CREATE TABLE DiscoveryResults (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    JobId UNIQUEIDENTIFIER NOT NULL,
    TargetHost NVARCHAR(255) NOT NULL,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Success', 'Failed', 'Skipped', 'Timeout')),
    DiscoveryMethod NVARCHAR(20) CHECK (DiscoveryMethod IN ('WMI', 'WinRM', 'SSH', 'SNMP', 'Agent', 'Manual')),
    Data NVARCHAR(MAX), -- JSON: Raw discovery data
    ErrorMessage NVARCHAR(MAX),
    ErrorCode NVARCHAR(50),
    DiscoveredAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    ProcessingTime INT, -- Milliseconds
    CONSTRAINT FK_DiscoveryResults_Job FOREIGN KEY (JobId) REFERENCES DiscoveryJobs(Id) ON DELETE CASCADE
);
GO

-- Discovery Credentials Table (Encrypted)
CREATE TABLE DiscoveryCredentials (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    CredentialType NVARCHAR(20) NOT NULL CHECK (CredentialType IN ('Windows', 'Linux', 'SNMP', 'API')),
    Username NVARCHAR(255),
    Password NVARCHAR(MAX), -- Encrypted
    Domain NVARCHAR(255),
    PrivateKey NVARCHAR(MAX), -- Encrypted SSH Key
    SNMPCommunity NVARCHAR(255), -- Encrypted
    APIKey NVARCHAR(MAX), -- Encrypted
    Description NVARCHAR(500),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy UNIQUEIDENTIFIER,
    LastUsed DATETIME2,
    CONSTRAINT UK_DiscoveryCredentials_Name UNIQUE (Name)
);
GO

-- =============================================
-- Reporting Tables
-- =============================================

-- Reports Table
CREATE TABLE Reports (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(1000),
    Type NVARCHAR(50) NOT NULL CHECK (Type IN ('Inventory', 'Security', 'Compliance', 'Executive', 'Custom')),
    Category NVARCHAR(100),
    Query NVARCHAR(MAX), -- SQL Query or filter JSON
    Format NVARCHAR(20) CHECK (Format IN ('PDF', 'Excel', 'CSV', 'JSON')),
    IsScheduled BIT NOT NULL DEFAULT 0,
    Schedule NVARCHAR(100), -- Cron expression
    Recipients NVARCHAR(MAX), -- JSON array of emails
    Parameters NVARCHAR(MAX), -- JSON: Report parameters
    Template NVARCHAR(MAX), -- Report template
    CreatedBy UNIQUEIDENTIFIER,
    CreatedByName NVARCHAR(255),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    IsActive BIT NOT NULL DEFAULT 1
);
GO

-- Report Executions Table
CREATE TABLE ReportExecutions (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ReportId UNIQUEIDENTIFIER NOT NULL,
    ExecutedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    ExecutedBy UNIQUEIDENTIFIER,
    ExecutedByName NVARCHAR(255),
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Success', 'Failed', 'Processing')),
    FilePath NVARCHAR(1000),
    FileSize BIGINT, -- Bytes
    RecordCount INT,
    Duration INT, -- Seconds
    ErrorMessage NVARCHAR(MAX),
    Parameters NVARCHAR(MAX), -- JSON: Actual parameters used
    CONSTRAINT FK_ReportExecutions_Report FOREIGN KEY (ReportId) REFERENCES Reports(Id) ON DELETE CASCADE
);
GO

-- =============================================
-- Users & Permissions Tables
-- =============================================

-- Roles Table
CREATE TABLE Roles (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(50) NOT NULL,
    DisplayName NVARCHAR(100),
    Description NVARCHAR(500),
    Permissions NVARCHAR(MAX), -- JSON array of permissions
    IsSystemRole BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT UK_Roles_Name UNIQUE (Name)
);
GO

-- Users Table
CREATE TABLE Users (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Username NVARCHAR(255) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    DisplayName NVARCHAR(255),
    RoleId UNIQUEIDENTIFIER NOT NULL,
    AzureADObjectId NVARCHAR(255),
    Department NVARCHAR(100),
    Title NVARCHAR(100),
    PhoneNumber NVARCHAR(50),
    LastLoginAt DATETIME2,
    LastActivityAt DATETIME2,
    LoginCount INT DEFAULT 0,
    FailedLoginCount INT DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,
    IsLocked BIT NOT NULL DEFAULT 0,
    LockedUntil DATETIME2,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy UNIQUEIDENTIFIER,
    UpdatedAt DATETIME2,
    CONSTRAINT FK_Users_Role FOREIGN KEY (RoleId) REFERENCES Roles(Id),
    CONSTRAINT UK_Users_Username UNIQUE (Username),
    CONSTRAINT UK_Users_Email UNIQUE (Email)
);
GO

-- User Preferences Table
CREATE TABLE UserPreferences (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    UserId UNIQUEIDENTIFIER NOT NULL,
    Theme NVARCHAR(20) DEFAULT 'Light',
    Language NVARCHAR(10) DEFAULT 'en',
    TimeZone NVARCHAR(100),
    DateFormat NVARCHAR(50),
    DashboardLayout NVARCHAR(MAX), -- JSON
    Notifications NVARCHAR(MAX), -- JSON: Notification settings
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_UserPreferences_User FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE CASCADE,
    CONSTRAINT UK_UserPreferences_User UNIQUE (UserId)
);
GO

-- =============================================
-- Notifications & Alerts Tables
-- =============================================

-- Notifications Table
CREATE TABLE Notifications (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    UserId UNIQUEIDENTIFIER,
    Type NVARCHAR(50) NOT NULL CHECK (Type IN ('ServerDown', 'NoEDR', 'NoOwner', 'NewServer', 'DiscoveryFailed', 'ComplianceIssue', 'SystemAlert')),
    Severity NVARCHAR(20) NOT NULL CHECK (Severity IN ('Info', 'Warning', 'Error', 'Critical')),
    Title NVARCHAR(255) NOT NULL,
    Message NVARCHAR(MAX) NOT NULL,
    RelatedEntityType NVARCHAR(100),
    RelatedEntityId UNIQUEIDENTIFIER,
    ActionUrl NVARCHAR(1000),
    IsRead BIT NOT NULL DEFAULT 0,
    ReadAt DATETIME2,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    ExpiresAt DATETIME2,
    CONSTRAINT FK_Notifications_User FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE CASCADE
);
GO

-- Alert Rules Table
CREATE TABLE AlertRules (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(1000),
    RuleType NVARCHAR(50) NOT NULL,
    Condition NVARCHAR(MAX), -- JSON: Rule conditions
    Severity NVARCHAR(20) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    NotificationChannels NVARCHAR(MAX), -- JSON: Email, Teams, etc.
    Recipients NVARCHAR(MAX), -- JSON array
    CooldownMinutes INT DEFAULT 60,
    LastTriggered DATETIME2,
    TriggerCount INT DEFAULT 0,
    CreatedBy UNIQUEIDENTIFIER,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2
);
GO

-- Alert History Table
CREATE TABLE AlertHistory (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    AlertRuleId UNIQUEIDENTIFIER NOT NULL,
    TriggeredAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    Severity NVARCHAR(20) NOT NULL,
    Message NVARCHAR(MAX),
    Details NVARCHAR(MAX), -- JSON
    AffectedEntities NVARCHAR(MAX), -- JSON array
    Status NVARCHAR(20) CHECK (Status IN ('New', 'Acknowledged', 'Resolved', 'Ignored')),
    AcknowledgedBy UNIQUEIDENTIFIER,
    AcknowledgedAt DATETIME2,
    ResolvedBy UNIQUEIDENTIFIER,
    ResolvedAt DATETIME2,
    Resolution NVARCHAR(MAX),
    CONSTRAINT FK_AlertHistory_Rule FOREIGN KEY (AlertRuleId) REFERENCES AlertRules(Id) ON DELETE CASCADE
);
GO

-- =============================================
-- Integration & Sync Tables
-- =============================================

-- External Systems Table
CREATE TABLE ExternalSystems (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    SystemType NVARCHAR(50) NOT NULL CHECK (SystemType IN ('ActiveDirectory', 'EDR', 'CMDB', 'Monitoring', 'Ticketing', 'Other')),
    BaseUrl NVARCHAR(500),
    ApiKey NVARCHAR(MAX), -- Encrypted
    Username NVARCHAR(255),
    Password NVARCHAR(MAX), -- Encrypted
    Configuration NVARCHAR(MAX), -- JSON
    IsActive BIT NOT NULL DEFAULT 1,
    LastSyncAt DATETIME2,
    LastSyncStatus NVARCHAR(20),
    SyncFrequencyMinutes INT DEFAULT 360,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    CONSTRAINT UK_ExternalSystems_Name UNIQUE (Name)
);
GO

-- Sync History Table
CREATE TABLE SyncHistory (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ExternalSystemId UNIQUEIDENTIFIER NOT NULL,
    SyncType NVARCHAR(50) NOT NULL CHECK (SyncType IN ('Full', 'Incremental', 'Manual')),
    StartedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CompletedAt DATETIME2,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Running', 'Success', 'Failed', 'PartialSuccess')),
    RecordsProcessed INT DEFAULT 0,
    RecordsCreated INT DEFAULT 0,
    RecordsUpdated INT DEFAULT 0,
    RecordsDeleted INT DEFAULT 0,
    ErrorCount INT DEFAULT 0,
    ErrorMessage NVARCHAR(MAX),
    Details NVARCHAR(MAX), -- JSON
    TriggeredBy UNIQUEIDENTIFIER,
    CONSTRAINT FK_SyncHistory_ExternalSystem FOREIGN KEY (ExternalSystemId) REFERENCES ExternalSystems(Id) ON DELETE CASCADE
);
GO

-- =============================================
-- System Configuration Tables
-- =============================================

-- System Settings Table
CREATE TABLE SystemSettings (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    SettingKey NVARCHAR(100) NOT NULL,
    SettingValue NVARCHAR(MAX),
    DataType NVARCHAR(20) NOT NULL CHECK (DataType IN ('String', 'Integer', 'Boolean', 'JSON', 'Encrypted')),
    Category NVARCHAR(100),
    Description NVARCHAR(500),
    IsReadOnly BIT NOT NULL DEFAULT 0,
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedBy UNIQUEIDENTIFIER,
    CONSTRAINT UK_SystemSettings_Key UNIQUE (SettingKey)
);
GO

-- Scheduled Tasks Table
CREATE TABLE ScheduledTasks (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    TaskName NVARCHAR(255) NOT NULL,
    TaskType NVARCHAR(50) NOT NULL CHECK (TaskType IN ('Discovery', 'Report', 'Sync', 'Cleanup', 'Notification', 'Backup')),
    Schedule NVARCHAR(100) NOT NULL, -- Cron expression
    IsActive BIT NOT NULL DEFAULT 1,
    Configuration NVARCHAR(MAX), -- JSON
    LastRunAt DATETIME2,
    LastRunStatus NVARCHAR(20),
    LastRunDuration INT,
    NextRunAt DATETIME2,
    RunCount INT DEFAULT 0,
    FailureCount INT DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy UNIQUEIDENTIFIER,
    UpdatedAt DATETIME2,
    CONSTRAINT UK_ScheduledTasks_Name UNIQUE (TaskName)
);
GO

-- =============================================
-- Views for Common Queries
-- =============================================

-- View: Server Summary
CREATE VIEW vw_ServerSummary AS
SELECT 
    s.Id,
    s.Hostname,
    s.FQDN,
    s.ServerType,
    s.Environment,
    s.Status,
    o.Name AS OwnerName,
    o.Email AS OwnerEmail,
    o.Department AS OwnerDepartment,
    l.Name AS LocationName,
    os.Name AS OSName,
    os.Version AS OSVersion,
    h.CPUCores,
    h.RAMTotalGB,
    edr.Vendor AS EDRVendor,
    edr.IsInstalled AS EDRInstalled,
    edr.ComplianceStatus AS EDRCompliance,
    ad.IsDomainJoined,
    ad.DomainName,
    s.LastDiscoveredAt,
    s.CreatedAt
FROM Servers s
LEFT JOIN Owners o ON s.OwnerId = o.Id
LEFT JOIN Locations l ON s.LocationId = l.Id
LEFT JOIN OperatingSystems os ON s.Id = os.ServerId
LEFT JOIN Hardware h ON s.Id = h.ServerId
LEFT JOIN EDRStatus edr ON s.Id = edr.ServerId
LEFT JOIN ActiveDirectoryInfo ad ON s.Id = ad.ServerId
WHERE s.IsDeleted = 0;
GO

-- View: Servers Without Owner
CREATE VIEW vw_ServersWithoutOwner AS
SELECT 
    s.Id,
    s.Hostname,
    s.FQDN,
    s.ServerType,
    s.Environment,
    s.Status,
    s.CreatedAt,
    DATEDIFF(DAY, s.CreatedAt, GETUTCDATE()) AS DaysWithoutOwner
FROM Servers s
WHERE s.OwnerId IS NULL 
  AND s.IsDeleted = 0
  AND s.Status = 'Active';
GO

-- View: Servers Without EDR
CREATE VIEW vw_ServersWithoutEDR AS
SELECT 
    s.Id,
    s.Hostname,
    s.FQDN,
    s.ServerType,
    s.Environment,
    o.Name AS OwnerName,
    o.Email AS OwnerEmail,
    l.Name AS LocationName,
    s.LastDiscoveredAt
FROM Servers s
LEFT JOIN Owners o ON s.OwnerId = o.Id
LEFT JOIN Locations l ON s.LocationId = l.Id
LEFT JOIN EDRStatus edr ON s.Id = edr.ServerId
WHERE (edr.Id IS NULL OR edr.IsInstalled = 0)
  AND s.IsDeleted = 0
  AND s.Status = 'Active';
GO

-- View: Stale Servers (Not updated in 30+ days)
CREATE VIEW vw_StaleServers AS
SELECT 
    s.Id,
    s.Hostname,
    s.FQDN,
    s.ServerType,
    s.Environment,
    o.Name AS OwnerName,
    s.LastDiscoveredAt,
    DATEDIFF(DAY, s.LastDiscoveredAt, GETUTCDATE()) AS DaysSinceLastDiscovery
FROM Servers s
LEFT JOIN Owners o ON s.OwnerId = o.Id
WHERE s.LastDiscoveredAt < DATEADD(DAY, -30, GETUTCDATE())
  AND s.IsDeleted = 0
  AND s.Status = 'Active';
GO

-- View: Dashboard KPIs
CREATE VIEW vw_DashboardKPIs AS
SELECT
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND Status = 'Active') AS TotalActiveServers,
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND Status = 'Active' AND OwnerId IS NULL) AS ServersWithoutOwner,
    (SELECT COUNT(*) FROM Servers s LEFT JOIN EDRStatus edr ON s.Id = edr.ServerId 
     WHERE s.IsDeleted = 0 AND s.Status = 'Active' AND (edr.Id IS NULL OR edr.IsInstalled = 0)) AS ServersWithoutEDR,
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND Status = 'Active' 
     AND LastDiscoveredAt < DATEADD(DAY, -30, GETUTCDATE())) AS StaleServers,
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND ServerType = 'Physical') AS PhysicalServers,
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND ServerType = 'Virtual') AS VirtualServers,
    (SELECT COUNT(*) FROM Servers WHERE IsDeleted = 0 AND Environment = 'Production') AS ProductionServers;
GO

-- =============================================
-- END OF SCHEMA
-- =============================================
