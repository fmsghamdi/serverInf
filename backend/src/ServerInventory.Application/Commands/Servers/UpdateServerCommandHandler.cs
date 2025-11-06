using AutoMapper;
using MediatR;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.Application.Commands.Servers;

public class UpdateServerCommandHandler : IRequestHandler<UpdateServerCommand, ServerDto>
{
    private readonly IServerRepository _serverRepository;
    private readonly IMapper _mapper;

    public UpdateServerCommandHandler(IServerRepository serverRepository, IMapper mapper)
    {
        _serverRepository = serverRepository;
        _mapper = mapper;
    }

    public async Task<ServerDto> Handle(UpdateServerCommand request, CancellationToken cancellationToken)
    {
        var server = await _serverRepository.GetByIdAsync(request.Id, cancellationToken);
        
        if (server == null)
            throw new KeyNotFoundException($"Server with ID {request.Id} not found");

        // Update properties
        server.Hostname = request.Hostname;
        server.FQDN = request.FQDN;
        server.SerialNumber = request.SerialNumber;
        server.Manufacturer = request.Manufacturer;
        server.Model = request.Model;
        server.ServerType = request.ServerType;
        server.Environment = request.Environment;
        server.Status = request.Status;
        server.OwnerId = request.OwnerId;
        server.LocationId = request.LocationId;
        server.Notes = request.Notes;
        server.LastModifiedAt = DateTime.UtcNow;

        await _serverRepository.UpdateAsync(server, cancellationToken);
        
        return _mapper.Map<ServerDto>(server);
    }
}
