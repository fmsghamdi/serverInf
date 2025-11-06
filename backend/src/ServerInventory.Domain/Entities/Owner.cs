namespace ServerInventory.Domain.Entities;

public class Owner : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? Department { get; set; }
    public string? Phone { get; set; }
    public string? Title { get; set; }
    public string? EmployeeId { get; set; }
    public string? ActiveDirectoryId { get; set; }
    
    // Self-referencing relationship for Manager
    public Guid? ManagerId { get; set; }
    public Owner? Manager { get; set; }
    
    public bool IsActive { get; set; } = true;
    public DateTime? UpdatedAt { get; set; }
    
    // Navigation Properties
    public ICollection<Server> Servers { get; set; } = new List<Server>();
    public ICollection<Owner> DirectReports { get; set; } = new List<Owner>();
}
