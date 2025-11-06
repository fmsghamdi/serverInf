using AutoMapper;
using MediatR;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.Application.Queries.Servers;

public class GetAllServersQueryHandler : IRequestHandler<GetAllServersQuery, IEnumerable<ServerDto>>
{
    private readonly IServerRepository _serverRepository;
    private readonly IMapper _mapper;

    public GetAllServersQueryHandler(IServerRepository serverRepository, IMapper mapper)
    {
        _serverRepository = serverRepository;
        _mapper = mapper;
    }

    public async Task<IEnumerable<ServerDto>> Handle(GetAllServersQuery request, CancellationToken cancellationToken)
    {
        var servers = await _serverRepository.GetAllAsync(cancellationToken);
        
        return _mapper.Map<IEnumerable<ServerDto>>(servers);
    }
}
