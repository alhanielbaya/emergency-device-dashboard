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
public class LogsController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public LogsController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<LogEntryDto>>> GetLogs([FromQuery] int limit = 100)
    {
        var logs = await _context.LogEntries
            .OrderByDescending(l => l.Timestamp)
            .Take(limit)
            .ToListAsync();
        return Ok(logs.Select(l => l.ToDto()));
    }

    [HttpGet("stats")]
    public async Task<ActionResult<DashboardStatsDto>> GetDashboardStats()
    {
        var stats = new DashboardStatsDto
        {
            TotalDevices = await _context.Devices.CountAsync(),
            OnlineDevices = await _context.Devices.CountAsync(d => d.Status == DeviceStatus.Online),
            OfflineDevices = await _context.Devices.CountAsync(d => d.Status == DeviceStatus.Offline),
            LowBatteryDevices = await _context.Devices.CountAsync(d => d.BatteryLevel < 20),
            ActiveAlerts = await _context.Alerts.CountAsync(a => !a.Acknowledged),
            CriticalAlerts = await _context.Alerts.CountAsync(a => !a.Acknowledged && a.Severity == AlertSeverity.Critical)
        };
        return Ok(stats);
    }
}
