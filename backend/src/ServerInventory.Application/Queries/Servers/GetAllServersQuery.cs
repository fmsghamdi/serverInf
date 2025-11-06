using MediatR;
using ServerInventory.Application.DTOs;

namespace ServerInventory.Application.Queries.Servers;

public class GetAllServersQuery : IRequest<IEnumerable<ServerDto>>
{
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 50;
    public string? SearchTerm { get; set; }
    public string? Status { get; set; }
    public string? Environment { get; set; }
}
