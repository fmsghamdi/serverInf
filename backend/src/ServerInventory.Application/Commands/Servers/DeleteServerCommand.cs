using MediatR;

namespace ServerInventory.Application.Commands.Servers;

public class DeleteServerCommand : IRequest<bool>
{
    public Guid Id { get; set; }
}
