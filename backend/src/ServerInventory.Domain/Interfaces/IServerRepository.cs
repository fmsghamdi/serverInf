using ServerInventory.Domain.Entities;
using ServerInventory.Domain.Enums;

namespace ServerInventory.Domain.Interfaces;

public interface IServerRepository : IRepository<Server>
{
    Task<Server?> GetByHostnameAsync(string hostname, CancellationToken cancellationToken = default);
    Task<Server?> GetByIdWithDetailsAsync(Guid id, CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetByOwnerIdAsync(Guid ownerId, CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetByLocationIdAsync(Guid locationId, CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetByStatusAsync(ServerStatus status, CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetByEnvironmentAsync(ServerEnvironment environment, CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetServersWithoutOwnerAsync(CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetServersWithoutEDRAsync(CancellationToken cancellationToken = default);
    Task<IEnumerable<Server>> GetStaleServersAsync(int daysStale, CancellationToken cancellationToken = default);
    Task<(IEnumerable<Server> Items, int TotalCount)> GetPagedAsync(
        int page,
        int pageSize,
        string? searchTerm = null,
        ServerStatus? status = null,
        ServerEnvironment? environment = null,
        Guid? ownerId = null,
        Guid? locationId = null,
        string? sortBy = null,
        bool sortDescending = false,
        CancellationToken cancellationToken = default);
}
