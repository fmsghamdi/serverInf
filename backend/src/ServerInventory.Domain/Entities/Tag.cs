namespace ServerInventory.Domain.Entities;

public class Tag : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? Color { get; set; } // HEX color code
    public string? Category { get; set; }
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    
    // Navigation Properties
    public ICollection<ServerTag> ServerTags { get; set; } = new List<ServerTag>();
}
