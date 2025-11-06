using AutoMapper;
using ServerInventory.Application.Commands.Servers;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Entities;

namespace ServerInventory.Application.Mappings;

public class MappingProfile : Profile
{
    public MappingProfile()
    {
        // Server mappings
        CreateMap<Server, ServerDto>()
            .ForMember(dest => dest.LocationName, opt => opt.MapFrom(src => src.Location != null ? src.Location.Name : null))
            .ForMember(dest => dest.OwnerName, opt => opt.MapFrom(src => src.Owner != null ? src.Owner.Name : null))
            .ForMember(dest => dest.OwnerEmail, opt => opt.MapFrom(src => src.Owner != null ? src.Owner.Email : null));
        
        CreateMap<CreateServerCommand, Server>();
        
        // Hardware mappings
        CreateMap<Hardware, HardwareDto>();
        
        // OperatingSystem mappings
        CreateMap<Domain.Entities.OperatingSystem, OperatingSystemDto>();
        
        // EDRStatus mappings
        CreateMap<EDRStatus, EDRStatusDto>();
    }
}
