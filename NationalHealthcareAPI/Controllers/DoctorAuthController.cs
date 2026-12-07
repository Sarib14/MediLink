
using System.ComponentModel.DataAnnotations;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;

using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class DoctorAuthController : ControllerBase
{
    private readonly NHCPKContext _context;
    private readonly IConfiguration _configuration;

    public DoctorAuthController(
        NHCPKContext context,
        IConfiguration configuration)
    {
        _context = context;
        _configuration = configuration;
    }

    // DOCTOR LOGIN
    [HttpPost("login")]
    public async Task<IActionResult> Login(
        [FromBody] DoctorLoginRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.ProfessionalRegistrationNo))
        {
            return BadRequest(new
            {
                message = "Professional registration number is required."
            });
        }

        string registrationNo =
            request.ProfessionalRegistrationNo.Trim();

        // FIND STAFF MEMBER WITH A DOCTOR ASSIGNMENT
        var doctor = await _context.StaffHospitalAssignments
            .AsNoTracking()
            .Where(a =>
                a.StaffID == request.StaffID &&
                a.Role != null &&
                a.Role.ToLower() == "physician" &&
                a.Staff.ProfessionalRegistrationNo == registrationNo)
            .Select(a => a.Staff)
            .FirstOrDefaultAsync();

        if (doctor == null)
        {
            return Unauthorized(new
            {
                message = "Invalid doctor login details."
            });
        }

        // CHECK STAFF STATUS
        if (!string.Equals(
            doctor.ActiveStatus?.Trim(),
            "Active",
            StringComparison.OrdinalIgnoreCase))
        {
            return Unauthorized(new
            {
                message = "This staff account is not active."
            });
        }

        // READ JWT CONFIGURATION
        string? jwtKey = _configuration["Jwt:Key"];

        if (string.IsNullOrWhiteSpace(jwtKey))
        {
            return StatusCode(500, new
            {
                message = "Authentication configuration is unavailable."
            });
        }

        string issuer = _configuration["Jwt:Issuer"]!;
        string audience = _configuration["Jwt:Audience"]!;

        int expiryMinutes =
            _configuration.GetValue<int>("Jwt:ExpiresMinutes");

        var signingKey = new SymmetricSecurityKey(
            Convert.FromBase64String(jwtKey)
        );

        var credentials = new SigningCredentials(
            signingKey,
            SecurityAlgorithms.HmacSha256
        );

        // DOCTOR CLAIMS
        var claims = new[]
        {
            new Claim(
                ClaimTypes.NameIdentifier,
                doctor.StaffID.ToString()
            ),

            new Claim(
                ClaimTypes.Name,
                doctor.FullName
            ),

            new Claim(
                ClaimTypes.Role,
                "Doctor"
            )
        };

        // GENERATE JWT
        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expiryMinutes),
            signingCredentials: credentials
        );

        string accessToken =
            new JwtSecurityTokenHandler().WriteToken(token);

        return Ok(new
        {
            status = "Success",
            message = "Doctor login successful.",

            staffID = doctor.StaffID,
            fullName = doctor.FullName,

            accessToken = accessToken,
            tokenType = "Bearer",
            expiresAtUtc = token.ValidTo
        });
    }
}

// DOCTOR LOGIN REQUEST
public class DoctorLoginRequest
{
    [Required]
    public int StaffID { get; set; }

    [Required]
    public string ProfessionalRegistrationNo { get; set; }
        = string.Empty;
}
