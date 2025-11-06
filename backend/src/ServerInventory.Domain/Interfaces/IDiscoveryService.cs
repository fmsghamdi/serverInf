namespace ServerInventory.Domain.Interfaces;

public interface IDiscoveryService
{
    /// <summary>
    /// Discover all servers automatically from all configured sources
    /// </summary>
    Task<DiscoveryResult> DiscoverAllAsync();
    
    /// <summary>
    /// Discover from Active Directory
    /// </summary>
    Task<DiscoveryResult> DiscoverFromActiveDirectoryAsync();
    
    /// <summary>
    /// Discover from VMware vCenter/vSphere
    /// </summary>
    Task<DiscoveryResult> DiscoverFromVMwareAsync(string vcenterServer, string username, string password);
    
    /// <summary>
    /// Discover from Hyper-V
    /// </summary>
    Task<DiscoveryResult> DiscoverFromHyperVAsync(string hyperVHost, string username, string password);
    
    /// <summary>
    /// Discover from network range
    /// </summary>
    Task<DiscoveryResult> DiscoverFromNetworkAsync(string ipRange);
}

public class DiscoveryResult
{
    public int TotalDiscovered { get; set; }
    public int SuccessfullyAdded { get; set; }
    public int Failed { get; set; }
    public List<string> DiscoveredServers { get; set; } = new();
    public List<string> FailedServers { get; set; } = new();
    public List<string> Errors { get; set; } = new();
    public DateTime DiscoveryTime { get; set; } = DateTime.UtcNow;
    public string Source { get; set; } = string.Empty;
}
