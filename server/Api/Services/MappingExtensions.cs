using Api.Models;
using Api.DTOs;

namespace Api.Services;

public static class MappingExtensions
{
    public static UserDto ToDto(this User user)
    {
        return new UserDto
        {
            Id = user.Id,
            Name = user.Name,
            Email = user.Email,
            Phone = user.Phone,
            Address = user.Address,
            DateOfBirth = user.DateOfBirth.ToString("yyyy-MM-dd"),
            LockboxCode = user.LockboxCode,
            EmergencyContacts = user.EmergencyContacts.Select(ec => new EmergencyContactDto
            {
                Name = ec.Name,
                Relationship = ec.Relationship,
                Phone = ec.Phone,
                Email = ec.Email
            }).ToList(),
            MedicalConditions = user.MedicalConditions,
            Medications = user.Medications,
            Notes = user.Notes
        };
    }

    public static DeviceDto ToDto(this Device device)
    {
        return new DeviceDto
        {
            Id = device.Id,
            UserId = device.UserId,
            UserName = device.User?.Name ?? string.Empty,
            Type = device.Type.ToString().ToLower(),
            Status = device.Status.ToString().ToLower(),
            BatteryLevel = device.BatteryLevel,
            LastHeartbeat = device.LastHeartbeat.ToString("o"),
            SignalStrength = device.SignalStrength.ToString().ToLower()
        };
    }

    public static AlertDto ToDto(this Alert alert)
    {
        return new AlertDto
        {
            Id = alert.Id,
            DeviceId = alert.DeviceId,
            UserId = alert.UserId,
            UserName = alert.User?.Name ?? string.Empty,
            Type = alert.Type.ToString().ToLower(),
            Severity = alert.Severity.ToString().ToLower(),
            Message = alert.Message,
            Timestamp = alert.Timestamp.ToString("o"),
            Acknowledged = alert.Acknowledged,
            AcknowledgedBy = alert.AcknowledgedBy,
            AcknowledgedAt = alert.AcknowledgedAt?.ToString("o")
        };
    }

    public static LogEntryDto ToDto(this LogEntry log)
    {
        return new LogEntryDto
        {
            Id = log.Id,
            Timestamp = log.Timestamp.ToString("o"),
            Level = log.Level.ToString().ToLower(),
            Category = log.Category.ToString().ToLower(),
            Message = log.Message,
            UserId = log.UserId,
            DeviceId = log.DeviceId,
            Details = log.Details
        };
    }

    public static DeviceType ParseDeviceType(string type)
    {
        return type.ToLower() switch
        {
            "pendant" => DeviceType.Pendant,
            "wristband" => DeviceType.Wristband,
            "mobile" => DeviceType.Mobile,
            _ => DeviceType.Pendant
        };
    }

    public static DeviceStatus ParseDeviceStatus(string status)
    {
        return status.ToLower() switch
        {
            "online" => DeviceStatus.Online,
            "offline" => DeviceStatus.Offline,
            _ => DeviceStatus.Offline
        };
    }

    public static SignalStrength ParseSignalStrength(string strength)
    {
        return strength.ToLower() switch
        {
            "strong" => SignalStrength.Strong,
            "medium" => SignalStrength.Medium,
            "weak" => SignalStrength.Weak,
            _ => SignalStrength.Medium
        };
    }

    public static AlertType ParseAlertType(string type)
    {
        return type.ToLower() switch
        {
            "sos" => AlertType.Sos,
            "fall" => AlertType.Fall,
            "low_battery" => AlertType.LowBattery,
            "offline" => AlertType.Offline,
            "heartbeat_timeout" => AlertType.HeartbeatTimeout,
            _ => AlertType.Sos
        };
    }

    public static AlertSeverity ParseAlertSeverity(string severity)
    {
        return severity.ToLower() switch
        {
            "critical" => AlertSeverity.Critical,
            "warning" => AlertSeverity.Warning,
            "info" => AlertSeverity.Info,
            _ => AlertSeverity.Info
        };
    }
}
