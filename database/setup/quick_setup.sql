-- =============================================
-- Quick Database Setup Script
-- Server Inventory Management System
-- =============================================

USE master;
GO

-- Drop database if exists (للتطوير فقط)
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'ServerInventoryDB')
BEGIN
    ALTER DATABASE ServerInventoryDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ServerInventoryDB;
END
GO

-- Create Database
CREATE DATABASE ServerInventoryDB;
GO

USE ServerInventoryDB;
GO

-- =============================================
-- Core Tables (Simplified for Quick Start)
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
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt DATETIME2,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT UK_Owners_Email UNIQUE (Email)
);
GO

-- Servers Table (Main Table)
CREATE TABLE Servers (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Hostname NVARCHAR(255) NOT NULL,
    FQDN NVARCHAR(500),
    SerialNumber NVARCHAR(100),
    Manufacturer NVARCHAR(100),
    Model NVARCHAR(100),
    ServerType NVARCHAR(20) NOT NULL CHECK (ServerType IN ('Physical', 'Virtual', 'Cloud')),
    Environment NVARCHAR(20) NOT NULL CHECK (Environment IN ('Production', 'Development', 'Testing', 'Staging', 'DR', 'QA')),
    LocationId UNIQUEIDENTIFIER,
    OwnerId UNIQUEIDENTIFIER,
    Status NVARCHAR(20) NOT NULL CHECK (Status IN ('Active', 'Inactive', 'Maintenance', 'Decommissioned', 'Planned')),
    PurchaseDate DATE,
    WarrantyExpiry DATE,
    LastDiscoveredAt DATETIME2,
    LastModifiedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    IsDeleted BIT NOT NULL DEFAULT 0,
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
    Name NVARCHAR(255) NOT NULL,
    Version NVARCHAR(100),
    Architecture NVARCHAR(20),
    BuildNumber NVARCHAR(50),
    InstallDate DATE,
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
    CPUSpeed DECIMAL(10,2),
    RAMTotalGB DECIMAL(10,2),
    RAMUsedGB DECIMAL(10,2),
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
    TotalSizeGB DECIMAL(10,2),
    UsedSizeGB DECIMAL(10,2),
    FreeSpaceGB DECIMAL(10,2),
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
    IPAddress NVARCHAR(45),
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_NetworkInterfaces_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE
);
GO

-- EDR Status Table
CREATE TABLE EDRStatus (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    ServerId UNIQUEIDENTIFIER NOT NULL,
    Vendor NVARCHAR(50) NOT NULL,
    IsInstalled BIT NOT NULL DEFAULT 0,
    IsRunning BIT NOT NULL DEFAULT 0,
    LastSeenAt DATETIME2,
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
    UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_ActiveDirectoryInfo_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT UK_ActiveDirectoryInfo_Server UNIQUE (ServerId)
);
GO

-- Tags Table
CREATE TABLE Tags (
    Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    Name NVARCHAR(100) NOT NULL,
    Color NVARCHAR(7),
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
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
    CONSTRAINT FK_ServerTags_Server FOREIGN KEY (ServerId) REFERENCES Servers(Id) ON DELETE CASCADE,
    CONSTRAINT FK_ServerTags_Tag FOREIGN KEY (TagId) REFERENCES Tags(Id),
    CONSTRAINT UK_ServerTags_Unique UNIQUE (ServerId, TagId)
);
GO

-- =============================================
-- Insert Sample Data
-- =============================================

-- Sample Locations
INSERT INTO Locations (Name, Building, City, Country) VALUES
('Data Center A', 'Building 1', 'Makkah', 'Saudi Arabia'),
('Data Center B', 'Building 2', 'Riyadh', 'Saudi Arabia'),
('Office HQ', 'Main Building', 'Jeddah', 'Saudi Arabia');
GO

-- Sample Owners
INSERT INTO Owners (Name, Email, Department, Phone) VALUES
('Ahmed AlSalem', 'ahmed.alsalem@company.sa', 'IT Infrastructure', '+966501234567'),
('Fatima AlQahtani', 'fatima.alqahtani@company.sa', 'Development', '+966502345678'),
('Mohammed AlHarbi', 'mohammed.alharbi@company.sa', 'Security', '+966503456789');
GO

-- Sample Tags
INSERT INTO Tags (Name, Color) VALUES
('Production', '#FF0000'),
('Critical', '#FFA500'),
('Web Server', '#0000FF'),
('Database', '#008000'),
('Application', '#800080');
GO

-- Sample Servers
DECLARE @Location1 UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM Locations WHERE Name = 'Data Center A');
DECLARE @Location2 UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM Locations WHERE Name = 'Data Center B');
DECLARE @Owner1 UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM Owners WHERE Name = 'Ahmed AlSalem');
DECLARE @Owner2 UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM Owners WHERE Name = 'Fatima AlQahtani');

DECLARE @Server1 UNIQUEIDENTIFIER = NEWID();
DECLARE @Server2 UNIQUEIDENTIFIER = NEWID();
DECLARE @Server3 UNIQUEIDENTIFIER = NEWID();
DECLARE @Server4 UNIQUEIDENTIFIER = NEWID();
DECLARE @Server5 UNIQUEIDENTIFIER = NEWID();

INSERT INTO Servers (Id, Hostname, FQDN, SerialNumber, Manufacturer, Model, ServerType, Environment, LocationId, OwnerId, Status, LastDiscoveredAt) VALUES
(@Server1, 'WEB-PROD-01', 'web-prod-01.company.local', 'SN123456', 'Dell', 'PowerEdge R740', 'Physical', 'Production', @Location1, @Owner1, 'Active', GETUTCDATE()),
(@Server2, 'DB-PROD-01', 'db-prod-01.company.local', 'SN123457', 'HP', 'ProLiant DL380', 'Physical', 'Production', @Location1, @Owner1, 'Active', GETUTCDATE()),
(@Server3, 'APP-DEV-01', 'app-dev-01.company.local', 'VM001', 'VMware', 'Virtual Machine', 'Virtual', 'Development', @Location2, @Owner2, 'Active', GETUTCDATE()),
(@Server4, 'TEST-SERVER-01', 'test-01.company.local', 'VM002', 'VMware', 'Virtual Machine', 'Virtual', 'Testing', @Location2, NULL, 'Active', DATEADD(DAY, -45, GETUTCDATE())),
(@Server5, 'WEB-PROD-02', 'web-prod-02.company.local', 'SN123458', 'Dell', 'PowerEdge R740', 'Physical', 'Production', @Location1, @Owner1, 'Active', GETUTCDATE());
GO

-- Sample Hardware
INSERT INTO Hardware (ServerId, CPUModel, CPUCores, CPUSpeed, RAMTotalGB) VALUES
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-01'), 'Intel Xeon Gold 6248', 40, 2.50, 256.00),
((SELECT Id FROM Servers WHERE Hostname = 'DB-PROD-01'), 'Intel Xeon Gold 6248', 40, 2.50, 512.00),
((SELECT Id FROM Servers WHERE Hostname = 'APP-DEV-01'), 'Virtual CPU', 8, 2.40, 32.00),
((SELECT Id FROM Servers WHERE Hostname = 'TEST-SERVER-01'), 'Virtual CPU', 4, 2.40, 16.00),
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-02'), 'Intel Xeon Gold 6248', 40, 2.50, 256.00);
GO

-- Sample Operating Systems
INSERT INTO OperatingSystems (ServerId, Name, Version, Architecture, BuildNumber) VALUES
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-01'), 'Windows Server 2022', 'Standard', 'x64', '20348'),
((SELECT Id FROM Servers WHERE Hostname = 'DB-PROD-01'), 'Red Hat Enterprise Linux', '8.5', 'x64', NULL),
((SELECT Id FROM Servers WHERE Hostname = 'APP-DEV-01'), 'Ubuntu Server', '22.04 LTS', 'x64', NULL),
((SELECT Id FROM Servers WHERE Hostname = 'TEST-SERVER-01'), 'Windows Server 2019', 'Standard', 'x64', '17763'),
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-02'), 'Windows Server 2022', 'Standard', 'x64', '20348');
GO

-- Sample EDR Status
INSERT INTO EDRStatus (ServerId, Vendor, IsInstalled, IsRunning, LastSeenAt) VALUES
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-01'), 'CrowdStrike', 1, 1, GETUTCDATE()),
((SELECT Id FROM Servers WHERE Hostname = 'DB-PROD-01'), 'CrowdStrike', 1, 1, GETUTCDATE()),
((SELECT Id FROM Servers WHERE Hostname = 'APP-DEV-01'), 'Defender', 1, 1, GETUTCDATE()),
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-02'), 'CrowdStrike', 1, 1, GETUTCDATE());
-- TEST-SERVER-01 has no EDR (intentionally)
GO

-- Sample Active Directory Info
INSERT INTO ActiveDirectoryInfo (ServerId, IsDomainJoined, DomainName) VALUES
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-01'), 1, 'company.local'),
((SELECT Id FROM Servers WHERE Hostname = 'DB-PROD-01'), 1, 'company.local'),
((SELECT Id FROM Servers WHERE Hostname = 'APP-DEV-01'), 0, NULL),
((SELECT Id FROM Servers WHERE Hostname = 'TEST-SERVER-01'), 1, 'company.local'),
((SELECT Id FROM Servers WHERE Hostname = 'WEB-PROD-02'), 1, 'company.local');
GO

-- =============================================
-- Create Indexes for Performance
-- =============================================

CREATE INDEX IX_Servers_Status ON Servers(Status) WHERE IsDeleted = 0;
CREATE INDEX IX_Servers_Environment ON Servers(Environment) WHERE IsDeleted = 0;
CREATE INDEX IX_Servers_ServerType ON Servers(ServerType) WHERE IsDeleted = 0;
CREATE INDEX IX_Servers_OwnerId ON Servers(OwnerId) WHERE IsDeleted = 0;
CREATE INDEX IX_Servers_LocationId ON Servers(LocationId) WHERE IsDeleted = 0;
CREATE INDEX IX_Servers_LastDiscoveredAt ON Servers(LastDiscoveredAt) WHERE IsDeleted = 0;
GO

-- =============================================
-- Create Views
-- =============================================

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

-- View: Stale Servers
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

PRINT 'Database setup completed successfully!';
PRINT 'Sample data inserted: 5 Servers, 3 Locations, 3 Owners';
GO
