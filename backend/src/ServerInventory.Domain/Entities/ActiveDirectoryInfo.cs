namespace ServerInventory.Domain.Entities;

public class ActiveDirectoryInfo
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public bool IsDomainJoined { get; set; }
    public string? DomainName { get; set; }
    public string? OrganizationalUnit { get; set; }
    public string? ComputerObjectDN { get; set; }
    public string? ADSiteName { get; set; }
    public string? DomainController { get; set; }
    public DateTime? LastSyncAt { get; set; }
    public DateTime? LastPasswordChange { get; set; }
    public bool? AccountEnabled { get; set; }
    public DateTime? PasswordExpiry { get; set; }
    public string? GPOsApplied { get; set; } // JSON array
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
