using AutoMapper;
using MediatR;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Interfaces;

namespace ServerInventory.Application.Queries.Servers;

public class GetServerByIdQueryHandler : IRequestHandler<GetServerByIdQuery, ServerDto?>
{
    private readonly IServerRepository _serverRepository;
    private readonly IMapper _mapper;

    public GetServerByIdQueryHandler(IServerRepository serverRepository, IMapper mapper)
    {
        _serverRepository = serverRepository;
        _mapper = mapper;
    }

    public async Task<ServerDto?> Handle(GetServerByIdQuery request, CancellationToken cancellationToken)
    {
        var server = await _serverRepository.GetByIdWithDetailsAsync(request.Id, cancellationToken);
        
        if (server == null)
            return null;
        
        return _mapper.Map<ServerDto>(server);
    }
}
