namespace Api.DTOs;

public class RegisterRequest
{
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string LockboxCode { get; set; } = string.Empty;
    public List<EmergencyContactDto> EmergencyContacts { get; set; } = new();
    public List<string> MedicalConditions { get; set; } = new();
    public List<string> Medications { get; set; } = new();
    public string Notes { get; set; } = string.Empty;
}

public class RegisterAdminRequest
{
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string AdminSecret { get; set; } = string.Empty;
}

public class LoginRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

public class AuthResponse
{
    public string Token { get; set; } = string.Empty;
    public UserDto User { get; set; } = null!;
    public bool IsAdmin { get; set; } = false;
}

public class EmergencyContactDto
{
    public string Name { get; set; } = string.Empty;
    public string Relationship { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? Email { get; set; }
}

public class UserDto
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public string DateOfBirth { get; set; } = string.Empty;
    public string LockboxCode { get; set; } = string.Empty;
    public List<EmergencyContactDto> EmergencyContacts { get; set; } = new();
    public List<string> MedicalConditions { get; set; } = new();
    public List<string> Medications { get; set; } = new();
    public string Notes { get; set; } = string.Empty;
}

public class UpdateUserRequest
{
    public string Name { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string LockboxCode { get; set; } = string.Empty;
    public List<EmergencyContactDto> EmergencyContacts { get; set; } = new();
    public List<string> MedicalConditions { get; set; } = new();
    public List<string> Medications { get; set; } = new();
    public string Notes { get; set; } = string.Empty;
}
