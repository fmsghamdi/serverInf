using MediatR;
using ServerInventory.Application.DTOs;
using ServerInventory.Domain.Enums;

namespace ServerInventory.Application.Commands.Servers;

public class UpdateServerCommand : IRequest<ServerDto>
{
    public Guid Id { get; set; }
    public string Hostname { get; set; } = string.Empty;
    public string? FQDN { get; set; }
    public string? SerialNumber { get; set; }
    public string? Manufacturer { get; set; }
    public string? Model { get; set; }
    public ServerType ServerType { get; set; }
    public ServerEnvironment Environment { get; set; }
    public ServerStatus Status { get; set; }
    public Guid? OwnerId { get; set; }
    public Guid? LocationId { get; set; }
    public string? Notes { get; set; }
}
