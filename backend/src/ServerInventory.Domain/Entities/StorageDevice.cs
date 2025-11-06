namespace ServerInventory.Domain.Entities;

public class StorageDevice
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public string? DriveLetter { get; set; }
    public string? DeviceName { get; set; }
    public string? FileSystem { get; set; }
    public decimal? TotalSizeGB { get; set; }
    public decimal? UsedSizeGB { get; set; }
    public decimal? FreeSpaceGB { get; set; }
    public decimal? UsagePercent { get; set; }
    public string? MountPoint { get; set; }
    public string? VolumeLabel { get; set; }
    public bool IsSystemDrive { get; set; }
    public bool IsBootable { get; set; }
    public string? DriveType { get; set; } // HDD, SSD, NVMe
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
