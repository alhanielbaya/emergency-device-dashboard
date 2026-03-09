using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Api.Models;

public enum AlertType
{
    Sos,
    Fall,
    LowBattery,
    Offline,
    HeartbeatTimeout
}

public enum AlertSeverity
{
    Critical,
    Warning,
    Info
}

public class Alert
{
    [Key]
    public string Id { get; set; } = Guid.NewGuid().ToString();
    public string DeviceId { get; set; } = string.Empty;
    public string UserId { get; set; } = string.Empty;
    
    [ForeignKey(nameof(DeviceId))]
    public Device Device { get; set; } = null!;
    
    [ForeignKey(nameof(UserId))]
    public User User { get; set; } = null!;

    public AlertType Type { get; set; }
    public AlertSeverity Severity { get; set; }
    public string Message { get; set; } = string.Empty;
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    public bool Acknowledged { get; set; }
    public string? AcknowledgedBy { get; set; }
    public DateTime? AcknowledgedAt { get; set; }
}
