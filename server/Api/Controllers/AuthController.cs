using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Api.Data;
using Api.DTOs;
using Api.Models;
using Api.Services;

namespace Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly ApplicationDbContext _context;
    private readonly IConfiguration _configuration;

    public AuthController(ApplicationDbContext context, IConfiguration configuration)
    {
        _context = context;
        _configuration = configuration;
    }

    [HttpPost("register")]
    public async Task<ActionResult<AuthResponse>> Register([FromBody] RegisterRequest request)
    {
        if (await _context.Users.AnyAsync(u => u.Email == request.Email))
        {
            return BadRequest("Email already registered");
        }

        if (await _context.Admins.AnyAsync(a => a.Email == request.Email))
        {
            return BadRequest("Email already registered");
        }

        var user = new User
        {
            Name = request.Name,
            Email = request.Email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
            Phone = request.Phone,
            Address = request.Address,
            DateOfBirth = DateTime.SpecifyKind(request.DateOfBirth, DateTimeKind.Utc),
            LockboxCode = request.LockboxCode,
            EmergencyContacts = request.EmergencyContacts.Select(ec => new EmergencyContact
            {
                Name = ec.Name,
                Relationship = ec.Relationship,
                Phone = ec.Phone,
                Email = ec.Email
            }).ToList(),
            MedicalConditions = request.MedicalConditions,
            Medications = request.Medications,
            Notes = request.Notes
        };

        _context.Users.Add(user);
        await _context.SaveChangesAsync();

        var token = GenerateJwtToken(user.Id, user.Email, user.Name, false);
        return Ok(new AuthResponse { Token = token, User = user.ToDto(), IsAdmin = false });
    }

    [HttpPost("register-admin")]
    public async Task<ActionResult<AuthResponse>> RegisterAdmin([FromBody] RegisterAdminRequest request)
    {
        var adminSecret = _configuration["Admin:Secret"] ?? "EmergencyDashboardAdmin2024!";
        
        if (request.AdminSecret != adminSecret)
        {
            return Unauthorized("Invalid admin secret");
        }

        if (await _context.Admins.AnyAsync(a => a.Email == request.Email))
        {
            return BadRequest("Email already registered as admin");
        }

        if (await _context.Users.AnyAsync(u => u.Email == request.Email))
        {
            return BadRequest("Email already registered");
        }

        var admin = new Admin
        {
            Name = request.Name,
            Email = request.Email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password)
        };

        _context.Admins.Add(admin);
        await _context.SaveChangesAsync();

        var token = GenerateJwtToken(admin.Id, admin.Email, admin.Name, true);
        
        var userDto = new UserDto
        {
            Id = admin.Id,
            Name = admin.Name,
            Email = admin.Email
        };
        
        return Ok(new AuthResponse { Token = token, User = userDto, IsAdmin = true });
    }

    [HttpPost("login")]
    public async Task<ActionResult<AuthResponse>> Login([FromBody] LoginRequest request)
    {
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == request.Email);
        if (user != null && BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
        {
            var token = GenerateJwtToken(user.Id, user.Email, user.Name, false);
            return Ok(new AuthResponse { Token = token, User = user.ToDto(), IsAdmin = false });
        }

        var admin = await _context.Admins.FirstOrDefaultAsync(a => a.Email == request.Email);
        if (admin != null && BCrypt.Net.BCrypt.Verify(request.Password, admin.PasswordHash))
        {
            var token = GenerateJwtToken(admin.Id, admin.Email, admin.Name, true);
            var userDto = new UserDto
            {
                Id = admin.Id,
                Name = admin.Name,
                Email = admin.Email
            };
            return Ok(new AuthResponse { Token = token, User = userDto, IsAdmin = true });
        }

        return Unauthorized("Invalid credentials");
    }

    private string GenerateJwtToken(string userId, string email, string name, bool isAdmin)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_configuration["Jwt:Key"] ?? throw new InvalidOperationException("JWT Key not configured")));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, userId),
            new Claim(ClaimTypes.Email, email),
            new Claim(ClaimTypes.Name, name),
            new Claim(ClaimTypes.Role, isAdmin ? "Admin" : "User")
        };

        var token = new JwtSecurityToken(
            issuer: _configuration["Jwt:Issuer"] ?? "EmergencyDeviceDashboard",
            audience: _configuration["Jwt:Audience"] ?? "EmergencyDeviceDashboard",
            claims: claims,
            expires: DateTime.UtcNow.AddDays(7),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
