namespace ServerInventory.Domain.Entities;

public class EDRStatus
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public string Vendor { get; set; } = string.Empty; // CrowdStrike, Defender, etc.
    public string? ProductName { get; set; }
    public string? AgentVersion { get; set; }
    public string? AgentId { get; set; }
    public bool IsInstalled { get; set; }
    public bool IsRunning { get; set; }
    public DateTime? LastSeenAt { get; set; }
    public DateTime? LastPolicyUpdate { get; set; }
    public string? PolicyVersion { get; set; }
    public int ThreatCount { get; set; }
    public int QuarantineCount { get; set; }
    public string? ComplianceStatus { get; set; } // Compliant, Non-Compliant, Partial
    public string? ComplianceDetails { get; set; } // JSON
    public DateTime? LastScanDate { get; set; }
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
