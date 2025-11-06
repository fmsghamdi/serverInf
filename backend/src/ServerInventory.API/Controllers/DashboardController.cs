using Microsoft.AspNetCore.Mvc;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
public class DashboardController : ControllerBase
{
    private readonly IServerRepository _serverRepository;

    public DashboardController(IServerRepository serverRepository)
    {
        _serverRepository = serverRepository;
    }

    /// <summary>
    /// Get dashboard statistics
    /// </summary>
    [HttpGet("stats")]
    public async Task<ActionResult> GetStats()
    {
        var allServers = await _serverRepository.GetAllAsync();
        var serversWithoutOwner = await _serverRepository.GetServersWithoutOwnerAsync();
        var serversWithoutEDR = await _serverRepository.GetServersWithoutEDRAsync();
        var staleServers = await _serverRepository.GetStaleServersAsync(30);

        var stats = new
        {
            totalServers = allServers.Count(),
            serversWithoutOwner = serversWithoutOwner.Count(),
            serversWithoutEDR = serversWithoutEDR.Count(),
            staleServers = staleServers.Count(),
            byStatus = allServers.GroupBy(s => s.Status).Select(g => new 
            { 
                status = g.Key.ToString(), 
                count = g.Count() 
            }),
            byEnvironment = allServers.GroupBy(s => s.Environment).Select(g => new 
            { 
                environment = g.Key.ToString(), 
                count = g.Count() 
            }),
            byType = allServers.GroupBy(s => s.ServerType).Select(g => new 
            { 
                type = g.Key.ToString(), 
                count = g.Count() 
            })
        };

        return Ok(stats);
    }

    /// <summary>
    /// Get servers without owner
    /// </summary>
    [HttpGet("no-owner")]
    public async Task<ActionResult> GetServersWithoutOwner()
    {
        var servers = await _serverRepository.GetServersWithoutOwnerAsync();
        return Ok(servers);
    }

    /// <summary>
    /// Get servers without EDR
    /// </summary>
    [HttpGet("no-edr")]
    public async Task<ActionResult> GetServersWithoutEDR()
    {
        var servers = await _serverRepository.GetServersWithoutEDRAsync();
        return Ok(servers);
    }

    /// <summary>
    /// Get stale servers (not updated in X days)
    /// </summary>
    [HttpGet("stale")]
    public async Task<ActionResult> GetStaleServers([FromQuery] int days = 30)
    {
        var servers = await _serverRepository.GetStaleServersAsync(days);
        return Ok(servers);
    }
}
