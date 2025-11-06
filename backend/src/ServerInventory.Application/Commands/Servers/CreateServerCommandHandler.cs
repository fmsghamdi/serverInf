using AutoMapper;
using MediatR;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Entities;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.Application.Commands.Servers;

public class CreateServerCommandHandler : IRequestHandler<CreateServerCommand, ServerDto>
{
    private readonly IServerRepository _serverRepository;
    private readonly IMapper _mapper;

    public CreateServerCommandHandler(IServerRepository serverRepository, IMapper mapper)
    {
        _serverRepository = serverRepository;
        _mapper = mapper;
    }

    public async Task<ServerDto> Handle(CreateServerCommand request, CancellationToken cancellationToken)
    {
        var server = _mapper.Map<Server>(request);
        
        var createdServer = await _serverRepository.AddAsync(server, cancellationToken);
        
        return _mapper.Map<ServerDto>(createdServer);
    }
}
