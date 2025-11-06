using MediatR;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.Application.Commands.Servers;

public class DeleteServerCommandHandler : IRequestHandler<DeleteServerCommand, bool>
{
    private readonly IServerRepository _serverRepository;

    public DeleteServerCommandHandler(IServerRepository serverRepository)
    {
        _serverRepository = serverRepository;
    }

    public async Task<bool> Handle(DeleteServerCommand request, CancellationToken cancellationToken)
    {
        var server = await _serverRepository.GetByIdAsync(request.Id, cancellationToken);
        
        if (server == null)
            throw new KeyNotFoundException($"Server with ID {request.Id} not found");

        await _serverRepository.DeleteAsync(server, cancellationToken);
        
        return true;
    }
}
