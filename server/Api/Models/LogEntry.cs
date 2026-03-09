using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Api.Models;

public enum LogLevel
{
    Info,
    Warning,
    Error,
    Critical
}

public enum LogCategory
{
    Alert,
    Device,
    User,
    System,
    Acknowledge
}

public class LogEntry
{
    [Key]
    public string Id { get; set; } = Guid.NewGuid().ToString();
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    public LogLevel Level { get; set; }
    public LogCategory Category { get; set; }
    public string Message { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? DeviceId { get; set; }
    public string? Details { get; set; }

    [ForeignKey(nameof(UserId))]
    public User? User { get; set; }

    [ForeignKey(nameof(DeviceId))]
    public Device? Device { get; set; }
}
