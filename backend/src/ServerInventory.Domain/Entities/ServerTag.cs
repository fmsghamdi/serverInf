namespace ServerInventory.Domain.Entities;

public class ServerTag
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Guid TagId { get; set; }
    public DateTime AssignedAt { get; set; } = DateTime.UtcNow;
    public Guid? AssignedBy { get; set; }
    
    // Navigation Properties
    public Server Server { get; set; } = null!;
    public Tag Tag { get; set; } = null!;
}
