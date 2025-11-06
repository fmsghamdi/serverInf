namespace ServerInventory.Domain.Entities;

public class Hardware
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public string? CPUModel { get; set; }
    public int? CPUCores { get; set; }
    public int? CPUThreads { get; set; }
    public decimal? CPUSpeed { get; set; } // GHz
    public decimal? CPUUsagePercent { get; set; }
    
    public decimal? RAMTotalGB { get; set; }
    public decimal? RAMUsedGB { get; set; }
    public int? RAMSpeed { get; set; } // MHz
    public string? RAMType { get; set; } // DDR4, DDR5
    
    public string? PowerStatus { get; set; }
    public string? BIOSVersion { get; set; }
    public string? BIOSManufacturer { get; set; }
    public DateTime? BIOSDate { get; set; }
    public string? ChassisType { get; set; }
    public string? FormFactor { get; set; }
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
