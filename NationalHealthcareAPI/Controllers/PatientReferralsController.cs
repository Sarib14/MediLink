using System.Security.Claims;

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Patient")]
public class PatientReferralsController : ControllerBase
{
    private readonly NHCPKContext _context;

    public PatientReferralsController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("me")]
    public async Task<IActionResult> GetMyReferrals()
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

        var referrals = await _context.Referrals
            .AsNoTracking()
            .Where(r => r.Encounter.PatientID == patientId)
            .Include(r => r.ToHospital)
            .Include(r => r.Encounter)
            .OrderByDescending(r => r.ReferralDate)
            .Select(r => new
            {
                r.ReferralID,
                r.EncounterID,
                r.ReferralDate,
                r.Status,
                ReceivingHospital = r.ToHospital.Name,
                r.ToHospital.District,
                r.ToHospital.ProvinceRegion
            })
            .ToListAsync();

        return Ok(referrals);
    }
}
