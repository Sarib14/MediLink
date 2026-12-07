
using System.Security.Claims;

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize(Roles = "Patient")]

    public class PatientProfileController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public PatientProfileController(NHCPKContext context)
        {
            _context = context;
        }

        // GET: api/PatientProfile/me
        [HttpGet("me")]
        public async Task<IActionResult> GetMyProfile()
        {
            // GET PATIENT ID FROM JWT TOKEN
            string? patientIdValue =
                User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (!int.TryParse(patientIdValue, out int patientId))
            {
                return Unauthorized(new
                {
                    message = "Invalid patient authentication."
                });
            }

            // RETRIEVE PATIENT FROM DATABASE
            var patient = await _context.Patients
                .AsNoTracking()
                .Where(p => p.PatientID == patientId)
                .Select(p => new
                {
                    p.PatientID,
                    p.FullName,
                    p.NationalMRNumber,
                    p.DateOfBirth,
                    p.Contact,
                    p.IdentityVerificationStatus
                })
                .FirstOrDefaultAsync();

            if (patient == null)
            {
                return NotFound(new
                {
                    message = "Patient record not found."
                });
            }

            return Ok(patient);
        }

        [HttpPut("me")]
        public async Task<IActionResult> UpdateMyProfile(
            [FromBody] PatientProfileUpdateRequest request)
        {
            string? patientIdValue =
                User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (!int.TryParse(patientIdValue, out int patientId))
            {
                return Unauthorized(new
                {
                    message = "Invalid patient authentication."
                });
            }

            var patient = await _context.Patients
                .FirstOrDefaultAsync(p => p.PatientID == patientId);

            if (patient == null)
            {
                return NotFound(new
                {
                    message = "Patient record not found."
                });
            }

            if (request.FullName != null)
            {
                if (string.IsNullOrWhiteSpace(request.FullName))
                {
                    return BadRequest(new
                    {
                        message = "Full name cannot be empty."
                    });
                }

                patient.FullName = request.FullName.Trim();
            }

            if (request.Contact != null)
            {
                patient.Contact = string.IsNullOrWhiteSpace(request.Contact)
                    ? null
                    : request.Contact.Trim();
            }

            await _context.SaveChangesAsync();

            return Ok(new
            {
                message = "Profile updated successfully.",
                patient.PatientID,
                patient.FullName,
                patient.NationalMRNumber,
                patient.DateOfBirth,
                patient.Contact,
                patient.IdentityVerificationStatus
            });
        }
    }

    public class PatientProfileUpdateRequest
    {
        public string? FullName { get; set; }
        public string? Contact { get; set; }
    }
}
