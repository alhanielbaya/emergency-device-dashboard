namespace Api.DTOs;

public class LogEntryDto
{
    public string Id { get; set; } = string.Empty;
    public string Timestamp { get; set; } = string.Empty;
    public string Level { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? DeviceId { get; set; }
    public string? Details { get; set; }
}

public class DashboardStatsDto
{
    public int TotalDevices { get; set; }
    public int OnlineDevices { get; set; }
    public int OfflineDevices { get; set; }
    public int LowBatteryDevices { get; set; }
    public int ActiveAlerts { get; set; }
    public int CriticalAlerts { get; set; }
}
