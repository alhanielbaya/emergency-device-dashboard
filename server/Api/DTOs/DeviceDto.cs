namespace Api.DTOs;

public class DeviceDto
{
    public string Id { get; set; } = string.Empty;
    public string UserId { get; set; } = string.Empty;
    public string UserName { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public int BatteryLevel { get; set; }
    public string LastHeartbeat { get; set; } = string.Empty;
    public string SignalStrength { get; set; } = string.Empty;
}

public class CreateDeviceRequest
{
    public string UserId { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
}

public class UpdateDeviceRequest
{
    public string Status { get; set; } = string.Empty;
    public int BatteryLevel { get; set; }
    public string SignalStrength { get; set; } = string.Empty;
}
