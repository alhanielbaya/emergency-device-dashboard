using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Api.Data;
using Api.DTOs;
using Api.Models;
using Api.Services;

namespace Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DevicesController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public DevicesController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<DeviceDto>>> GetDevices()
    {
        var devices = await _context.Devices.Include(d => d.User).ToListAsync();
        return Ok(devices.Select(d => d.ToDto()));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<DeviceDto>> GetDevice(string id)
    {
        var device = await _context.Devices.Include(d => d.User).FirstOrDefaultAsync(d => d.Id == id);
        if (device == null)
        {
            return NotFound();
        }
        return Ok(device.ToDto());
    }

    [HttpPost]
    public async Task<ActionResult<DeviceDto>> CreateDevice([FromBody] CreateDeviceRequest request)
    {
        var user = await _context.Users.FindAsync(request.UserId);
        if (user == null)
        {
            return BadRequest("User not found");
        }

        var device = new Device
        {
            UserId = request.UserId,
            Type = MappingExtensions.ParseDeviceType(request.Type),
            Status = DeviceStatus.Online,
            BatteryLevel = 100,
            LastHeartbeat = DateTime.UtcNow,
            SignalStrength = SignalStrength.Strong
        };

        _context.Devices.Add(device);
        await _context.SaveChangesAsync();

        device.User = user;
        return CreatedAtAction(nameof(GetDevice), new { id = device.Id }, device.ToDto());
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<DeviceDto>> UpdateDevice(string id, [FromBody] UpdateDeviceRequest request)
    {
        var device = await _context.Devices.Include(d => d.User).FirstOrDefaultAsync(d => d.Id == id);
        if (device == null)
        {
            return NotFound();
        }

        if (!string.IsNullOrEmpty(request.Status))
        {
            device.Status = MappingExtensions.ParseDeviceStatus(request.Status);
        }

        if (request.BatteryLevel > 0)
        {
            device.BatteryLevel = request.BatteryLevel;
        }

        if (!string.IsNullOrEmpty(request.SignalStrength))
        {
            device.SignalStrength = MappingExtensions.ParseSignalStrength(request.SignalStrength);
        }

        device.LastHeartbeat = DateTime.UtcNow;
        device.UpdatedAt = DateTime.UtcNow;

        await _context.SaveChangesAsync();
        return Ok(device.ToDto());
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteDevice(string id)
    {
        var device = await _context.Devices.FindAsync(id);
        if (device == null)
        {
            return NotFound();
        }

        _context.Devices.Remove(device);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
