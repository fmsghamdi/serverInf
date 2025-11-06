using ServerInventory.Domain.Enums;

namespace ServerInventory.Application.DTOs;

public class ServerDto
{
    public Guid Id { get; set; }
    public string Hostname { get; set; } = string.Empty;
    public string? FQDN { get; set; }
    public string? SerialNumber { get; set; }
    public string? Manufacturer { get; set; }
    public string? Model { get; set; }
    public ServerType ServerType { get; set; }
    public ServerEnvironment Environment { get; set; }
    public ServerStatus Status { get; set; }
    
    public Guid? LocationId { get; set; }
    public string? LocationName { get; set; }
    
    public Guid? OwnerId { get; set; }
    public string? OwnerName { get; set; }
    public string? OwnerEmail { get; set; }
    
    public HardwareDto? Hardware { get; set; }
    public OperatingSystemDto? OperatingSystem { get; set; }
    public EDRStatusDto? EDRStatus { get; set; }
    
    public DateTime? LastDiscoveredAt { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? LastModifiedAt { get; set; }
}

public class HardwareDto
{
    public string? CPUModel { get; set; }
    public int? CPUCores { get; set; }
    public decimal? RAMTotalGB { get; set; }
    public string? BIOSVersion { get; set; }
}

public class OperatingSystemDto
{
    public string Name { get; set; } = string.Empty;
    public string? Version { get; set; }
    public string? Architecture { get; set; }
    public DateTime? InstallDate { get; set; }
    public DateTime? LastBootTime { get; set; }
}

public class EDRStatusDto
{
    public string Vendor { get; set; } = string.Empty;
    public string? AgentVersion { get; set; }
    public bool IsInstalled { get; set; }
    public bool IsRunning { get; set; }
    public DateTime? LastSeenAt { get; set; }
    public string? ComplianceStatus { get; set; }
}
