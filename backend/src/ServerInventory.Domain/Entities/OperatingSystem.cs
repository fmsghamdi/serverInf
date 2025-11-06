namespace ServerInventory.Domain.Entities;

public class OperatingSystem
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public string Name { get; set; } = string.Empty; // Windows Server 2022, RHEL 8
    public string? Version { get; set; }
    public string? Architecture { get; set; } // x64, x86, ARM64
    public string? Edition { get; set; }
    public string? BuildNumber { get; set; }
    public DateTime? InstallDate { get; set; }
    public DateTime? LastBootTime { get; set; }
    public string? Kernel { get; set; }
    public string? ServicePack { get; set; }
    public string? LicenseStatus { get; set; }
    public string? LicenseKey { get; set; } // Encrypted
    public string? TimeZone { get; set; }
    public string? Locale { get; set; }
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
