-- =============================================
-- Server Inventory Management System
-- Performance Indexes & Optimizations
-- Version: 1.0
-- =============================================

USE ServerInventoryDB;
GO

-- =============================================
-- Servers Table Indexes
-- =============================================

-- Critical indexes for server queries
CREATE NONCLUSTERED INDEX IX_Servers_Hostname 
ON Servers(Hostname) 
INCLUDE (FQDN, ServerType, Environment, Status, OwnerId, LocationId)
WHERE IsDeleted = 0;
GO

CREATE NONCLUSTERED INDEX IX_Servers_FQDN 
ON Servers(FQDN)
WHERE IsDeleted = 0 AND FQDN IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Servers_Status 
ON Servers(Status, Environment)
INCLUDE (Hostname, ServerType, OwnerId)
WHERE IsDeleted = 0;
GO

CREATE NONCLUSTERED INDEX IX_Servers_OwnerId 
ON Servers(OwnerId, Status)
INCLUDE (Hostname, ServerType, Environment)
WHERE IsDeleted = 0;
GO

CREATE NONCLUSTERED INDEX IX_Servers_LocationId 
ON Servers(LocationId, Status)
WHERE IsDeleted = 0;
GO

CREATE NONCLUSTERED INDEX IX_Servers_LastDiscovered 
ON Servers(LastDiscoveredAt DESC)
INCLUDE (Hostname, Status, OwnerId)
WHERE IsDeleted = 0 AND LastDiscoveredAt IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Servers_Environment_Type 
ON Servers(Environment, ServerType, Status)
INCLUDE (Hostname, OwnerId)
WHERE IsDeleted = 0;
GO

CREATE NONCLUSTERED INDEX IX_Servers_SerialNumber 
ON Servers(SerialNumber)
WHERE SerialNumber IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Servers_Manufacturer_Model 
ON Servers(Manufacturer, Model)
INCLUDE (Hostname, ServerType)
WHERE IsDeleted = 0;
GO

-- Composite index for common dashboard queries
CREATE NONCLUSTERED INDEX IX_Servers_Dashboard 
ON Servers(Status, OwnerId, Environment)
INCLUDE (ServerType, LastDiscoveredAt)
WHERE IsDeleted = 0;
GO

-- =============================================
-- Network Interfaces Indexes
-- =============================================

CREATE UNIQUE NONCLUSTERED INDEX IX_NetworkInterfaces_MAC 
ON NetworkInterfaces(MACAddress)
INCLUDE (ServerId, IPAddress, InterfaceName)
WHERE MACAddress IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_NetworkInterfaces_IP 
ON NetworkInterfaces(IPAddress)
INCLUDE (ServerId, MACAddress, InterfaceName)
WHERE IPAddress IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_NetworkInterfaces_ServerId 
ON NetworkInterfaces(ServerId, IsPrimary DESC)
INCLUDE (InterfaceName, IPAddress, MACAddress, Status);
GO

CREATE NONCLUSTERED INDEX IX_NetworkInterfaces_Status 
ON NetworkInterfaces(Status, ServerId)
WHERE Status = 'Up';
GO

CREATE NONCLUSTERED INDEX IX_NetworkInterfaces_VLAN 
ON NetworkInterfaces(VLANId, ServerId)
WHERE VLANId IS NOT NULL;
GO

-- =============================================
-- EDR Status Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_EDRStatus_ServerId 
ON EDRStatus(ServerId, IsInstalled, ComplianceStatus)
INCLUDE (Vendor, AgentVersion, LastSeenAt);
GO

CREATE NONCLUSTERED INDEX IX_EDRStatus_Vendor 
ON EDRStatus(Vendor, ComplianceStatus)
INCLUDE (ServerId, IsInstalled, LastSeenAt);
GO

CREATE NONCLUSTERED INDEX IX_EDRStatus_Compliance 
ON EDRStatus(ComplianceStatus, IsInstalled)
INCLUDE (ServerId, Vendor, LastSeenAt)
WHERE ComplianceStatus IN ('Non-Compliant', 'Partial', 'Unknown');
GO

CREATE NONCLUSTERED INDEX IX_EDRStatus_LastSeen 
ON EDRStatus(LastSeenAt DESC)
INCLUDE (ServerId, Vendor, IsInstalled)
WHERE IsInstalled = 1;
GO

CREATE NONCLUSTERED INDEX IX_EDRStatus_NotInstalled 
ON EDRStatus(ServerId)
WHERE IsInstalled = 0;
GO

-- =============================================
-- Owners Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Owners_Email 
ON Owners(Email)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Owners_Department 
ON Owners(Department, IsActive)
INCLUDE (Name, Email);
GO

CREATE NONCLUSTERED INDEX IX_Owners_Manager 
ON Owners(ManagerId)
WHERE ManagerId IS NOT NULL AND IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Owners_ADId 
ON Owners(ActiveDirectoryId)
WHERE ActiveDirectoryId IS NOT NULL;
GO

-- =============================================
-- Operating Systems Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_OperatingSystems_ServerId 
ON OperatingSystems(ServerId)
INCLUDE (Name, Version, Architecture);
GO

CREATE NONCLUSTERED INDEX IX_OperatingSystems_Name 
ON OperatingSystems(Name, Version)
INCLUDE (ServerId, Architecture);
GO

CREATE NONCLUSTERED INDEX IX_OperatingSystems_Architecture 
ON OperatingSystems(Architecture)
INCLUDE (ServerId, Name);
GO

-- =============================================
-- Hardware Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Hardware_ServerId 
ON Hardware(ServerId)
INCLUDE (CPUCores, RAMTotalGB, CPUModel);
GO

CREATE NONCLUSTERED INDEX IX_Hardware_CPU 
ON Hardware(CPUCores, RAMTotalGB)
INCLUDE (ServerId);
GO

-- =============================================
-- Storage Devices Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_StorageDevices_ServerId 
ON StorageDevices(ServerId, IsSystemDrive DESC)
INCLUDE (DriveLetter, TotalSizeGB, UsagePercent);
GO

CREATE NONCLUSTERED INDEX IX_StorageDevices_Usage 
ON StorageDevices(UsagePercent DESC)
INCLUDE (ServerId, DriveLetter, TotalSizeGB)
WHERE UsagePercent > 80;
GO

CREATE NONCLUSTERED INDEX IX_StorageDevices_Type 
ON StorageDevices(DriveType, ServerId);
GO

-- =============================================
-- Active Directory Info Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ActiveDirectoryInfo_ServerId 
ON ActiveDirectoryInfo(ServerId)
INCLUDE (IsDomainJoined, DomainName, OrganizationalUnit);
GO

CREATE NONCLUSTERED INDEX IX_ActiveDirectoryInfo_Domain 
ON ActiveDirectoryInfo(DomainName, IsDomainJoined)
INCLUDE (ServerId, OrganizationalUnit)
WHERE IsDomainJoined = 1;
GO

CREATE NONCLUSTERED INDEX IX_ActiveDirectoryInfo_OU 
ON ActiveDirectoryInfo(OrganizationalUnit)
INCLUDE (ServerId, DomainName)
WHERE IsDomainJoined = 1;
GO

CREATE NONCLUSTERED INDEX IX_ActiveDirectoryInfo_LastSync 
ON ActiveDirectoryInfo(LastSyncAt DESC)
INCLUDE (ServerId, DomainName)
WHERE IsDomainJoined = 1;
GO

-- =============================================
-- Audit Logs Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_AuditLogs_EntityType_EntityId 
ON AuditLogs(EntityType, EntityId, ChangedAt DESC)
INCLUDE (Action, ChangedBy, ChangedByName);
GO

CREATE NONCLUSTERED INDEX IX_AuditLogs_ChangedBy 
ON AuditLogs(ChangedBy, ChangedAt DESC)
INCLUDE (EntityType, EntityId, Action);
GO

CREATE NONCLUSTERED INDEX IX_AuditLogs_ChangedAt 
ON AuditLogs(ChangedAt DESC)
INCLUDE (EntityType, EntityId, Action, ChangedBy);
GO

CREATE NONCLUSTERED INDEX IX_AuditLogs_Action 
ON AuditLogs(Action, ChangedAt DESC)
INCLUDE (EntityType, EntityId, ChangedBy);
GO

-- =============================================
-- Compliance Checks Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ComplianceChecks_ServerId 
ON ComplianceChecks(ServerId, CheckType, Status)
INCLUDE (CheckName, Severity, LastCheckedAt);
GO

CREATE NONCLUSTERED INDEX IX_ComplianceChecks_Status 
ON ComplianceChecks(Status, Severity DESC, CheckType)
INCLUDE (ServerId, CheckName, LastCheckedAt)
WHERE Status IN ('Fail', 'Warning');
GO

CREATE NONCLUSTERED INDEX IX_ComplianceChecks_Type 
ON ComplianceChecks(CheckType, Status)
INCLUDE (ServerId, CheckName, Severity);
GO

CREATE NONCLUSTERED INDEX IX_ComplianceChecks_NextCheck 
ON ComplianceChecks(NextCheckAt)
INCLUDE (ServerId, CheckType, CheckName)
WHERE NextCheckAt IS NOT NULL;
GO

-- =============================================
-- Discovery Jobs Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_DiscoveryJobs_Status 
ON DiscoveryJobs(Status, CreatedAt DESC)
INCLUDE (JobType, StartedAt, ServersDiscovered);
GO

CREATE NONCLUSTERED INDEX IX_DiscoveryJobs_CreatedAt 
ON DiscoveryJobs(CreatedAt DESC)
INCLUDE (JobType, Status, ServersDiscovered);
GO

CREATE NONCLUSTERED INDEX IX_DiscoveryJobs_TriggeredBy 
ON DiscoveryJobs(TriggeredBy, CreatedAt DESC)
INCLUDE (JobType, Status);
GO

-- =============================================
-- Discovery Results Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_DiscoveryResults_JobId 
ON DiscoveryResults(JobId, Status)
INCLUDE (TargetHost, DiscoveryMethod, DiscoveredAt);
GO

CREATE NONCLUSTERED INDEX IX_DiscoveryResults_Status 
ON DiscoveryResults(Status, DiscoveredAt DESC)
INCLUDE (JobId, TargetHost)
WHERE Status = 'Failed';
GO

CREATE NONCLUSTERED INDEX IX_DiscoveryResults_Target 
ON DiscoveryResults(TargetHost, DiscoveredAt DESC)
INCLUDE (JobId, Status, DiscoveryMethod);
GO

-- =============================================
-- Applications Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Applications_Name 
ON Applications(Name, Version)
INCLUDE (Vendor, Category);
GO

CREATE NONCLUSTERED INDEX IX_Applications_Vendor 
ON Applications(Vendor, Name)
INCLUDE (Version, Category);
GO

CREATE NONCLUSTERED INDEX IX_Applications_Category 
ON Applications(Category, Name);
GO

-- =============================================
-- Server Applications Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ServerApplications_ServerId 
ON ServerApplications(ServerId, IsActive)
INCLUDE (ApplicationId, InstallDate);
GO

CREATE NONCLUSTERED INDEX IX_ServerApplications_ApplicationId 
ON ServerApplications(ApplicationId, IsActive)
INCLUDE (ServerId, InstallDate);
GO

-- =============================================
-- Tags Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Tags_Category 
ON Tags(Category, IsActive)
INCLUDE (Name, Color)
WHERE IsActive = 1;
GO

-- =============================================
-- Server Tags Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ServerTags_ServerId 
ON ServerTags(ServerId, AssignedAt DESC)
INCLUDE (TagId);
GO

CREATE NONCLUSTERED INDEX IX_ServerTags_TagId 
ON ServerTags(TagId, AssignedAt DESC)
INCLUDE (ServerId);
GO

-- =============================================
-- Reports Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Reports_Type 
ON Reports(Type, IsActive)
INCLUDE (Name, CreatedBy, CreatedAt)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Reports_CreatedBy 
ON Reports(CreatedBy, CreatedAt DESC)
INCLUDE (Name, Type)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Reports_Scheduled 
ON Reports(IsScheduled, IsActive)
INCLUDE (Name, Schedule)
WHERE IsScheduled = 1 AND IsActive = 1;
GO

-- =============================================
-- Report Executions Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ReportExecutions_ReportId 
ON ReportExecutions(ReportId, ExecutedAt DESC)
INCLUDE (Status, ExecutedBy, RecordCount);
GO

CREATE NONCLUSTERED INDEX IX_ReportExecutions_ExecutedBy 
ON ReportExecutions(ExecutedBy, ExecutedAt DESC)
INCLUDE (ReportId, Status);
GO

CREATE NONCLUSTERED INDEX IX_ReportExecutions_ExecutedAt 
ON ReportExecutions(ExecutedAt DESC)
INCLUDE (ReportId, Status, ExecutedBy);
GO

-- =============================================
-- Users Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Users_RoleId 
ON Users(RoleId, IsActive)
INCLUDE (Username, Email, DisplayName)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Users_AzureADObjectId 
ON Users(AzureADObjectId)
WHERE AzureADObjectId IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Users_Department 
ON Users(Department, IsActive)
INCLUDE (Username, Email)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_Users_LastLogin 
ON Users(LastLoginAt DESC)
INCLUDE (Username, Email, IsActive)
WHERE IsActive = 1;
GO

-- =============================================
-- Notifications Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_Notifications_UserId 
ON Notifications(UserId, IsRead, CreatedAt DESC)
INCLUDE (Type, Severity, Title);
GO

CREATE NONCLUSTERED INDEX IX_Notifications_Type 
ON Notifications(Type, Severity, CreatedAt DESC)
INCLUDE (UserId, Title)
WHERE IsRead = 0;
GO

CREATE NONCLUSTERED INDEX IX_Notifications_IsRead 
ON Notifications(IsRead, UserId, CreatedAt DESC)
INCLUDE (Type, Severity);
GO

CREATE NONCLUSTERED INDEX IX_Notifications_RelatedEntity 
ON Notifications(RelatedEntityType, RelatedEntityId, CreatedAt DESC)
INCLUDE (UserId, Type);
GO

-- =============================================
-- Alert Rules Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_AlertRules_IsActive 
ON AlertRules(IsActive, RuleType)
INCLUDE (Name, Severity)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_AlertRules_LastTriggered 
ON AlertRules(LastTriggered DESC)
INCLUDE (Name, TriggerCount)
WHERE IsActive = 1;
GO

-- =============================================
-- Alert History Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_AlertHistory_RuleId 
ON AlertHistory(AlertRuleId, TriggeredAt DESC)
INCLUDE (Severity, Status);
GO

CREATE NONCLUSTERED INDEX IX_AlertHistory_Status 
ON AlertHistory(Status, TriggeredAt DESC)
INCLUDE (AlertRuleId, Severity)
WHERE Status IN ('New', 'Acknowledged');
GO

CREATE NONCLUSTERED INDEX IX_AlertHistory_Severity 
ON AlertHistory(Severity, TriggeredAt DESC)
INCLUDE (AlertRuleId, Status)
WHERE Severity IN ('Critical', 'High');
GO

-- =============================================
-- External Systems Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ExternalSystems_Type 
ON ExternalSystems(SystemType, IsActive)
INCLUDE (Name, LastSyncAt)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_ExternalSystems_LastSync 
ON ExternalSystems(LastSyncAt DESC)
INCLUDE (Name, SystemType, LastSyncStatus)
WHERE IsActive = 1;
GO

-- =============================================
-- Sync History Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_SyncHistory_ExternalSystemId 
ON SyncHistory(ExternalSystemId, StartedAt DESC)
INCLUDE (SyncType, Status, RecordsProcessed);
GO

CREATE NONCLUSTERED INDEX IX_SyncHistory_Status 
ON SyncHistory(Status, StartedAt DESC)
INCLUDE (ExternalSystemId, SyncType)
WHERE Status IN ('Failed', 'PartialSuccess');
GO

-- =============================================
-- System Settings Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_SystemSettings_Category 
ON SystemSettings(Category, SettingKey)
INCLUDE (SettingValue, DataType);
GO

-- =============================================
-- Scheduled Tasks Indexes
-- =============================================

CREATE NONCLUSTERED INDEX IX_ScheduledTasks_IsActive 
ON ScheduledTasks(IsActive, TaskType)
INCLUDE (TaskName, Schedule, NextRunAt)
WHERE IsActive = 1;
GO

CREATE NONCLUSTERED INDEX IX_ScheduledTasks_NextRun 
ON ScheduledTasks(NextRunAt)
INCLUDE (TaskName, TaskType)
WHERE IsActive = 1 AND NextRunAt IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_ScheduledTasks_LastRun 
ON ScheduledTasks(LastRunAt DESC, LastRunStatus)
INCLUDE (TaskName, TaskType);
GO

-- =============================================
-- Full-Text Indexes (Optional - for advanced search)
-- =============================================

-- Enable Full-Text Search on database if needed
IF NOT EXISTS (SELECT * FROM sys.fulltext_catalogs WHERE name = 'ServerInventoryCatalog')
BEGIN
    CREATE FULLTEXT CATALOG ServerInventoryCatalog AS DEFAULT;
END
GO

-- Full-text index on Servers table for text search
IF NOT EXISTS (SELECT * FROM sys.fulltext_indexes WHERE object_id = OBJECT_ID('Servers'))
BEGIN
    CREATE FULLTEXT INDEX ON Servers(
        Hostname, 
        FQDN, 
        Notes
    )
    KEY INDEX PK__Servers ON ServerInventoryCatalog
    WITH CHANGE_TRACKING AUTO;
END
GO

-- =============================================
-- Statistics Updates
-- =============================================

-- Update statistics for better query optimization
UPDATE STATISTICS Servers WITH FULLSCAN;
GO
UPDATE STATISTICS NetworkInterfaces WITH FULLSCAN;
GO
UPDATE STATISTICS EDRStatus WITH FULLSCAN;
GO
UPDATE STATISTICS Owners WITH FULLSCAN;
GO
UPDATE STATISTICS AuditLogs WITH FULLSCAN;
GO

-- =============================================
-- Maintenance: Index Fragmentation Check Query
-- =============================================

-- Use this query to monitor index fragmentation
-- Run periodically and rebuild/reorganize as needed
/*
SELECT 
    OBJECT_NAME(ips.object_id) AS TableName,
    i.name AS IndexName,
    ips.index_type_desc,
    ips.avg_fragmentation_in_percent,
    ips.page_count,
    CASE 
        WHEN ips.avg_fragmentation_in_percent > 30 THEN 'REBUILD'
        WHEN ips.avg_fragmentation_in_percent > 10 THEN 'REORGANIZE'
        ELSE 'OK'
    END AS RecommendedAction
FROM sys.dm_db_index_physical_stats(
    DB_ID(), 
    NULL, 
    NULL, 
    NULL, 
    'LIMITED'
) ips
INNER JOIN sys.indexes i 
    ON ips.object_id = i.object_id 
    AND ips.index_id = i.index_id
WHERE ips.avg_fragmentation_in_percent > 5
    AND ips.page_count > 100
ORDER BY ips.avg_fragmentation_in_percent DESC;
*/

-- =============================================
-- END OF INDEXES
-- =============================================
