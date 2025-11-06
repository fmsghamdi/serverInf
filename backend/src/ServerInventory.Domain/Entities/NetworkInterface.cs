namespace ServerInventory.Domain.Entities;

public class NetworkInterface
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid ServerId { get; set; }
    public Server Server { get; set; } = null!;
    
    public string InterfaceName { get; set; } = string.Empty;
    public string MACAddress { get; set; } = string.Empty;
    public string? IPAddress { get; set; }
    public string? SubnetMask { get; set; }
    public string? Gateway { get; set; }
    public string? DNSServers { get; set; } // JSON array
    public bool DHCPEnabled { get; set; }
    public string? DHCPServer { get; set; }
    public int? VLANId { get; set; }
    public string? Speed { get; set; } // 1 Gbps, 10 Gbps
    public string? Duplex { get; set; }
    public string? InterfaceType { get; set; } // Ethernet, WiFi
    public string? Status { get; set; } // Up, Down
    public bool IsManagementInterface { get; set; }
    public bool IsPrimary { get; set; }
    
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
