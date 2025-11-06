namespace ServerInventory.Domain.Entities;

public class Location : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? Building { get; set; }
    public string? Floor { get; set; }
    public string? Room { get; set; }
    public string? City { get; set; }
    public string? Country { get; set; }
    public string? DataCenter { get; set; }
    public string? Coordinates { get; set; } // Lat,Long
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime? UpdatedAt { get; set; }
    
    // Navigation Properties
    public ICollection<Server> Servers { get; set; } = new List<Server>();
}
