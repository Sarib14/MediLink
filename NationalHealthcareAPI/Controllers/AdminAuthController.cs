using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.ComponentModel.DataAnnotations;

using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AdminAuthController : ControllerBase
{
    private readonly NHCPKContext _context;
    private readonly IConfiguration _configuration;

    public AdminAuthController(
        NHCPKContext context,
        IConfiguration configuration)
    {
        _context = context;
        _configuration = configuration;
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login(
        [FromBody] AdminLoginRequest request)
    {
        if (request.StaffID <= 0 ||
            string.IsNullOrWhiteSpace(
                request.ProfessionalRegistrationNo))
        {
            return BadRequest(new
            {
                message =
                    "Staff ID and professional registration number are required."
            });
        }

        string registrationNo =
            request.ProfessionalRegistrationNo.Trim();

        var admin = await _context.StaffHospitalAssignments
            .AsNoTracking()
            .Where(a =>
                a.StaffID == request.StaffID &&
                a.Role != null &&
                (a.Role.ToLower() == "admin" ||
                 a.Role.ToLower() == "administrator") &&
                a.Staff.ActiveStatus != null &&
                a.Staff.ActiveStatus.ToLower() == "active" &&
                a.Staff.ProfessionalRegistrationNo == registrationNo)
            .Select(a => a.Staff)
            .FirstOrDefaultAsync();

        if (admin == null)
        {
            return Unauthorized(new
            {
                message = "Invalid administrator login details."
            });
        }

        string? jwtKey = _configuration["Jwt:Key"];
        if (string.IsNullOrWhiteSpace(jwtKey))
        {
            return StatusCode(500, new
            {
                message = "Authentication configuration is unavailable."
            });
        }

        var signingKey =
            new SymmetricSecurityKey(
                Convert.FromBase64String(jwtKey));

        var credentials = new SigningCredentials(
            signingKey,
            SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(
                ClaimTypes.NameIdentifier,
                admin.StaffID.ToString()),
            new Claim(
                ClaimTypes.Name,
                admin.FullName),
            new Claim(
                ClaimTypes.Role,
                "Admin")
        };

        var token = new JwtSecurityToken(
            issuer: _configuration["Jwt:Issuer"],
            audience: _configuration["Jwt:Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(
                _configuration.GetValue<int>("Jwt:ExpiresMinutes")),
            signingCredentials: credentials);

        return Ok(new
        {
            status = "Success",
            message = "Administrator login successful.",
            staffID = admin.StaffID,
            fullName = admin.FullName,
            accessToken =
                new JwtSecurityTokenHandler().WriteToken(token),
            tokenType = "Bearer",
            expiresAtUtc = token.ValidTo
        });
    }
}

public class AdminLoginRequest
{
    [Required]
    public int StaffID { get; set; }

    [Required]
    public string ProfessionalRegistrationNo { get; set; }
        = string.Empty;
}
