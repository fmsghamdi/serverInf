using Microsoft.EntityFrameworkCore;
using ServerInventory.Domain.Entities;
using ServerInventory.Domain.Enums;
using ServerInventory.Domain.Interfaces;
using ServerInventory.Infrastructure.Data;
using System.Linq.Expressions;

namespace ServerInventory.Infrastructure.Repositories;

public class ServerRepository : IServerRepository
{
    private readonly ApplicationDbContext _context;

    public ServerRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<Server?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await _context.Servers.FindAsync(new object[] { id }, cancellationToken);
    }

    public async Task<Server?> GetByIdWithDetailsAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Include(s => s.Owner)
            .Include(s => s.Location)
            .Include(s => s.OperatingSystem)
            .Include(s => s.NetworkInterfaces)
            .FirstOrDefaultAsync(s => s.Id == id, cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Include(s => s.Owner)
            .Include(s => s.Location)
            .Include(s => s.OperatingSystem)
            .ToListAsync(cancellationToken);
    }

    public async Task<Server?> GetByHostnameAsync(string hostname, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .FirstOrDefaultAsync(s => s.Hostname == hostname, cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetByOwnerIdAsync(Guid ownerId, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Where(s => s.OwnerId == ownerId)
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetByLocationIdAsync(Guid locationId, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Where(s => s.LocationId == locationId)
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetByStatusAsync(ServerStatus status, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Where(s => s.Status == status)
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetByEnvironmentAsync(ServerEnvironment environment, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Where(s => s.Environment == environment)
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetServersWithoutOwnerAsync(CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Where(s => s.OwnerId == null)
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetServersWithoutEDRAsync(CancellationToken cancellationToken = default)
    {
        // Return empty list since EDRStatus table doesn't exist yet
        return await _context.Servers
            .Where(s => false) // Returns empty
            .ToListAsync(cancellationToken);
    }

    public async Task<IEnumerable<Server>> GetStaleServersAsync(int daysStale, CancellationToken cancellationToken = default)
    {
        var cutoffDate = DateTime.UtcNow.AddDays(-daysStale);
        return await _context.Servers
            .Where(s => s.LastDiscoveredAt < cutoffDate)
            .ToListAsync(cancellationToken);
    }

    public async Task<(IEnumerable<Server> Items, int TotalCount)> GetPagedAsync(
        int page, int pageSize, string? searchTerm = null, ServerStatus? status = null,
        ServerEnvironment? environment = null, Guid? ownerId = null, Guid? locationId = null,
        string? sortBy = null, bool sortDescending = false, CancellationToken cancellationToken = default)
    {
        var query = _context.Servers.AsQueryable();

        if (!string.IsNullOrEmpty(searchTerm))
        {
            query = query.Where(s => s.Hostname.Contains(searchTerm) || 
                                   (s.FQDN != null && s.FQDN.Contains(searchTerm)));
        }

        if (status.HasValue)
            query = query.Where(s => s.Status == status.Value);

        if (environment.HasValue)
            query = query.Where(s => s.Environment == environment.Value);

        if (ownerId.HasValue)
            query = query.Where(s => s.OwnerId == ownerId.Value);

        if (locationId.HasValue)
            query = query.Where(s => s.LocationId == locationId.Value);

        var totalCount = await query.CountAsync(cancellationToken);

        query = query.Include(s => s.Owner)
                    .Include(s => s.Location)
                    .Include(s => s.OperatingSystem);

        query = query.Skip((page - 1) * pageSize).Take(pageSize);

        var items = await query.ToListAsync(cancellationToken);

        return (items, totalCount);
    }

    public async Task<IEnumerable<Server>> FindAsync(Expression<Func<Server, bool>> predicate, CancellationToken cancellationToken = default)
    {
        return await _context.Servers.Where(predicate).ToListAsync(cancellationToken);
    }

    public async Task<Server> AddAsync(Server entity, CancellationToken cancellationToken = default)
    {
        await _context.Servers.AddAsync(entity, cancellationToken);
        await _context.SaveChangesAsync(cancellationToken);
        return entity;
    }

    public async Task UpdateAsync(Server entity, CancellationToken cancellationToken = default)
    {
        _context.Servers.Update(entity);
        await _context.SaveChangesAsync(cancellationToken);
    }

    public async Task DeleteAsync(Server entity, CancellationToken cancellationToken = default)
    {
        _context.Servers.Remove(entity);
        await _context.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> ExistsAsync(Expression<Func<Server, bool>> predicate, CancellationToken cancellationToken = default)
    {
        return await _context.Servers.AnyAsync(predicate, cancellationToken);
    }

    public async Task<int> CountAsync(Expression<Func<Server, bool>>? predicate = null, CancellationToken cancellationToken = default)
    {
        if (predicate == null)
            return await _context.Servers.CountAsync(cancellationToken);
        
        return await _context.Servers.CountAsync(predicate, cancellationToken);
    }
}
