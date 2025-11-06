using ServerInventory.Domain.Enums;

namespace ServerInventory.Domain.Entities;

public class Server : BaseEntity
{
    public string Hostname { get; set; } = string.Empty;
    public string? FQDN { get; set; }
    public string? DomainName { get; set; }
    public string? SerialNumber { get; set; }
    public string? AssetTag { get; set; }
    public string? Manufacturer { get; set; }
    public string? Model { get; set; }
    public ServerType ServerType { get; set; }
    public ServerEnvironment Environment { get; set; }
    public ServerStatus Status { get; set; }
    
    // Foreign Keys
    public Guid? LocationId { get; set; }
    public Guid? OwnerId { get; set; }
    
    // Navigation Properties
    public Location? Location { get; set; }
    public Owner? Owner { get; set; }
    public OperatingSystem? OperatingSystem { get; set; }
    // public Hardware? Hardware { get; set; } // Removed to fix EF configuration conflict
    public ICollection<NetworkInterface> NetworkInterfaces { get; set; } = new List<NetworkInterface>();
    public ICollection<StorageDevice> StorageDevices { get; set; } = new List<StorageDevice>();
    public EDRStatus? EDRStatus { get; set; }
    public ActiveDirectoryInfo? ActiveDirectoryInfo { get; set; }
    public ICollection<ServerTag> ServerTags { get; set; } = new List<ServerTag>();
    
    // Additional Properties
    public DateTime? PurchaseDate { get; set; }
    public DateTime? WarrantyExpiry { get; set; }
    public bool IsDiscoverable { get; set; } = true;
    public DateTime? LastDiscoveredAt { get; set; }
    public string? Notes { get; set; }
}
