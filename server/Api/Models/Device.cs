using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Api.Models;

public enum DeviceType
{
    Pendant,
    Wristband,
    Mobile
}

public enum DeviceStatus
{
    Online,
    Offline
}

public enum SignalStrength
{
    Strong,
    Medium,
    Weak
}

public class Device
{
    [Key]
    public string Id { get; set; } = Guid.NewGuid().ToString();
    public string UserId { get; set; } = string.Empty;
    
    [ForeignKey(nameof(UserId))]
    public User User { get; set; } = null!;

    public DeviceType Type { get; set; }
    public DeviceStatus Status { get; set; }
    public int BatteryLevel { get; set; }
    public DateTime LastHeartbeat { get; set; }
    public SignalStrength SignalStrength { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public ICollection<Alert> Alerts { get; set; } = new List<Alert>();
    public ICollection<LogEntry> LogEntries { get; set; } = new List<LogEntry>();
}
