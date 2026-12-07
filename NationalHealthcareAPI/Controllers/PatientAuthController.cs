
using System.ComponentModel.DataAnnotations;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;

using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.IdentityModel.Tokens;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PatientAuthController : ControllerBase
{
    private readonly NHCPKContext _context;
    private readonly IMemoryCache _cache;
    private readonly IWebHostEnvironment _environment;
    private readonly IConfiguration _configuration;

    public PatientAuthController(
        NHCPKContext context,
        IMemoryCache cache,
        IWebHostEnvironment environment,
        IConfiguration configuration)
    {
        _context = context;
        _cache = cache;
        _environment = environment;
        _configuration = configuration;
    }

    // REQUEST PATIENT OTP
    [HttpPost("request-otp")]
    public async Task<IActionResult> RequestOtp(
        [FromBody] PatientOtpRequest request)
    {
        string mrn = request.MRN.Trim();
        string contact = request.Contact.Trim();

        var patient = await _context.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p =>
                p.NationalMRNumber == mrn &&
                p.Contact == contact);

        if (patient == null)
        {
            return Ok(new
            {
                message = "If the supplied details match a patient record, a verification code will be sent."
            });
        }

        // GENERATE SIX-DIGIT OTP
        string otp = RandomNumberGenerator
            .GetInt32(100000, 1000000)
            .ToString();

        string cacheKey = $"patient-otp:{patient.PatientID}";

        // STORE OTP FOR FIVE MINUTES
        _cache.Set(
            cacheKey,
            otp,
            TimeSpan.FromMinutes(5)
        );

        return Ok(new
        {
            message = "Verification code generated successfully.",

            developmentOtp = _environment.IsDevelopment()
                ? otp
                : null
        });
    }

    // VERIFY OTP AND GENERATE JWT
    [HttpPost("verify-otp")]
    public async Task<IActionResult> VerifyOtp(
        [FromBody] PatientVerifyOtpRequest request)
    {
        string mrn = request.MRN.Trim();
        string contact = request.Contact.Trim();

        var patient = await _context.Patients
            .AsNoTracking()
            .FirstOrDefaultAsync(p =>
                p.NationalMRNumber == mrn &&
                p.Contact == contact);

        if (patient == null)
        {
            return Unauthorized(new
            {
                message = "Invalid verification details."
            });
        }

        string cacheKey = $"patient-otp:{patient.PatientID}";

        if (!_cache.TryGetValue(
                cacheKey,
                out string? storedOtp) ||
            storedOtp != request.OTP.Trim())
        {
            return Unauthorized(new
            {
                message = "Invalid or expired verification code."
            });
        }

        // REMOVE OTP AFTER SUCCESSFUL VERIFICATION
        _cache.Remove(cacheKey);

        // READ JWT CONFIGURATION
        string? jwtKey = _configuration["Jwt:Key"];

        if (string.IsNullOrWhiteSpace(jwtKey))
        {
            return StatusCode(500, new
            {
                message = "Authentication configuration is unavailable."
            });
        }

        string issuer =
            _configuration["Jwt:Issuer"]!;

        string audience =
            _configuration["Jwt:Audience"]!;

        int expiryMinutes =
            _configuration.GetValue<int>("Jwt:ExpiresMinutes");

        // CREATE JWT SIGNING KEY
        var signingKey = new SymmetricSecurityKey(
            Convert.FromBase64String(jwtKey)
        );

        var credentials = new SigningCredentials(
            signingKey,
            SecurityAlgorithms.HmacSha256
        );

        // PATIENT CLAIMS
        var claims = new[]
        {
            new Claim(
                ClaimTypes.NameIdentifier,
                patient.PatientID.ToString()
            ),

            new Claim(
                ClaimTypes.Name,
                patient.FullName
            ),

            new Claim(
                ClaimTypes.Role,
                "Patient"
            )
        };

        // GENERATE TOKEN
        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expiryMinutes),
            signingCredentials: credentials
        );

        string accessToken =
            new JwtSecurityTokenHandler().WriteToken(token);

        // RETURN AUTHENTICATED PATIENT INFORMATION
        return Ok(new
        {
            status = "Verified",
            message = "Patient verification successful.",

            patientID = patient.PatientID,
            fullName = patient.FullName,

            accessToken = accessToken,
            tokenType = "Bearer",

            expiresAtUtc = token.ValidTo
        });
    }
}

// OTP REQUEST MODEL
public class PatientOtpRequest
{
    [Required]
    public string MRN { get; set; } = string.Empty;

    [Required]
    public string Contact { get; set; } = string.Empty;
}

// OTP VERIFICATION MODEL
public class PatientVerifyOtpRequest
{
    [Required]
    public string MRN { get; set; } = string.Empty;

    [Required]
    public string Contact { get; set; } = string.Empty;

    [Required]
    public string OTP { get; set; } = string.Empty;
}
