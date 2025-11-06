using MediatR;
using Microsoft.AspNetCore.Mvc;
using ServerInventory.Application.Commands.Servers;
using ServerInventory.Application.DTOs;
using ServerInventory.Application.Queries.Servers;

namespace ServerInventory.API.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
public class ServersController : ControllerBase
{
    private readonly IMediator _mediator;

    public ServersController(IMediator mediator)
    {
        _mediator = mediator;
    }

    /// <summary>
    /// Get all servers with optional filtering and pagination
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<IEnumerable<ServerDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50,
        [FromQuery] string? searchTerm = null,
        [FromQuery] string? status = null,
        [FromQuery] string? environment = null)
    {
        var query = new GetAllServersQuery
        {
            Page = page,
            PageSize = pageSize,
            SearchTerm = searchTerm,
            Status = status,
            Environment = environment
        };

        var result = await _mediator.Send(query);
        return Ok(result);
    }

    /// <summary>
    /// Get server by ID
    /// </summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ServerDto>> GetById(Guid id)
    {
        var query = new GetServerByIdQuery { Id = id };
        var result = await _mediator.Send(query);
        
        if (result == null)
            return NotFound();
        
        return Ok(result);
    }

    /// <summary>
    /// Create a new server
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<ServerDto>> Create([FromBody] CreateServerCommand command)
    {
        var result = await _mediator.Send(command);
        return CreatedAtAction(nameof(GetById), new { id = result.Id }, result);
    }

    /// <summary>
    /// Update an existing server
    /// </summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ServerDto>> Update(Guid id, [FromBody] UpdateServerCommand command)
    {
        if (id != command.Id)
            return BadRequest("ID mismatch");

        var result = await _mediator.Send(command);
        return Ok(result);
    }

    /// <summary>
    /// Delete a server
    /// </summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult> Delete(Guid id)
    {
        var command = new DeleteServerCommand { Id = id };
        await _mediator.Send(command);
        return NoContent();
    }
}
