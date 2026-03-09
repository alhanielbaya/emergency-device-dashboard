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
public class AlertsController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public AlertsController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<AlertDto>>> GetAlerts()
    {
        var alerts = await _context.Alerts.Include(a => a.User).ToListAsync();
        return Ok(alerts.Select(a => a.ToDto()));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<AlertDto>> GetAlert(string id)
    {
        var alert = await _context.Alerts.Include(a => a.User).FirstOrDefaultAsync(a => a.Id == id);
        if (alert == null)
        {
            return NotFound();
        }
        return Ok(alert.ToDto());
    }

    [HttpPost]
    public async Task<ActionResult<AlertDto>> CreateAlert([FromBody] CreateAlertRequest request)
    {
        var device = await _context.Devices.FindAsync(request.DeviceId);
        if (device == null)
        {
            return BadRequest("Device not found");
        }

        var alert = new Alert
        {
            DeviceId = request.DeviceId,
            UserId = device.UserId,
            Type = MappingExtensions.ParseAlertType(request.Type),
            Severity = MappingExtensions.ParseAlertSeverity(request.Severity),
            Message = request.Message,
            Timestamp = DateTime.UtcNow,
            Acknowledged = false
        };

        _context.Alerts.Add(alert);
        await _context.SaveChangesAsync();

        var log = new LogEntry
        {
            Level = alert.Severity == AlertSeverity.Critical ? Models.LogLevel.Critical : Models.LogLevel.Warning,
            Category = LogCategory.Alert,
            Message = $"Alert created: {alert.Type} - {alert.Message}",
            DeviceId = alert.DeviceId,
            UserId = alert.UserId
        };
        _context.LogEntries.Add(log);
        await _context.SaveChangesAsync();

        alert.User = await _context.Users.FindAsync(alert.UserId);
        return CreatedAtAction(nameof(GetAlert), new { id = alert.Id }, alert.ToDto());
    }

    [HttpPut("{id}/acknowledge")]
    public async Task<ActionResult<AlertDto>> AcknowledgeAlert(string id, [FromBody] AcknowledgeAlertRequest request)
    {
        var alert = await _context.Alerts.Include(a => a.User).FirstOrDefaultAsync(a => a.Id == id);
        if (alert == null)
        {
            return NotFound();
        }

        alert.Acknowledged = true;
        alert.AcknowledgedBy = request.AcknowledgedBy;
        alert.AcknowledgedAt = DateTime.UtcNow;

        var log = new LogEntry
        {
            Level = Models.LogLevel.Info,
            Category = LogCategory.Acknowledge,
            Message = $"Alert acknowledged by {request.AcknowledgedBy}",
            DeviceId = alert.DeviceId,
            UserId = alert.UserId
        };
        _context.LogEntries.Add(log);

        await _context.SaveChangesAsync();
        return Ok(alert.ToDto());
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteAlert(string id)
    {
        var alert = await _context.Alerts.FindAsync(id);
        if (alert == null)
        {
            return NotFound();
        }

        _context.Alerts.Remove(alert);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
