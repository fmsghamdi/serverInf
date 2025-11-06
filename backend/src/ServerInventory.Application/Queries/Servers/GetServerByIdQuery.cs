using MediatR;
using ServerInventory.Application.DTOs;

namespace ServerInventory.Application.Queries.Servers;

public class GetServerByIdQuery : IRequest<ServerDto?>
{
    public Guid Id { get; set; }
}
