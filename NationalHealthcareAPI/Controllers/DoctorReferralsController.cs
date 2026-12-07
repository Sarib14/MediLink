using System.Security.Claims;

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Doctor")]
public class DoctorReferralsController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorReferralsController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("hospitals")]
    public async Task<IActionResult> GetHospitals()
    {
        var hospitals = await _context.Hospitals
            .AsNoTracking()
            .OrderBy(h => h.Name)
            .Select(h => new
            {
                h.HospitalID,
                h.Name,
                h.District,
                h.ProvinceRegion
            })
            .ToListAsync();

        return Ok(hospitals);
    }

    [HttpGet("patient/{patientId:int}")]
    public async Task<IActionResult> GetPatientReferrals(int patientId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        if (!await HasAccessAsync(staffId.Value, patientId))
        {
            return Forbid();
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
                r.ToHospitalID,
                ReceivingHospital = r.ToHospital.Name,
                r.ReferralDate,
                r.Status
            })
            .ToListAsync();

        return Ok(referrals);
    }

    [HttpPost]
    public async Task<IActionResult> CreateReferral(
        [FromBody] CreateDoctorReferralRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var encounter = await _context.Encounters
            .AsNoTracking()
            .FirstOrDefaultAsync(e => e.EncounterID == request.EncounterId);

        if (encounter == null)
        {
            return NotFound(new
            {
                message = "Encounter not found."
            });
        }

        if (!await HasAccessAsync(staffId.Value, encounter.PatientID))
        {
            return Forbid();
        }

        bool hospitalExists = await _context.Hospitals
            .AsNoTracking()
            .AnyAsync(h => h.HospitalID == request.ToHospitalId);

        if (!hospitalExists)
        {
            return BadRequest(new
            {
                message = "Receiving hospital is invalid."
            });
        }

        var referral = new Models.Referral
        {
            EncounterID = encounter.EncounterID,
            ToHospitalID = request.ToHospitalId,
            ReferralDate = DateOnly.FromDateTime(DateTime.UtcNow),
            Status = "Pending"
        };

        _context.Referrals.Add(referral);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Referral created successfully.",
            referral.ReferralID,
            referral.Status
        });
    }

    [HttpPut("{referralId:int}/status")]
    public async Task<IActionResult> UpdateReferralStatus(
        int referralId,
        [FromBody] UpdateDoctorReferralStatusRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        if (string.IsNullOrWhiteSpace(request.Status))
        {
            return BadRequest(new { message = "Referral status is required." });
        }

        var referral = await _context.Referrals
            .Include(r => r.Encounter)
            .FirstOrDefaultAsync(r => r.ReferralID == referralId);

        if (referral == null)
        {
            return NotFound(new { message = "Referral not found." });
        }

        if (!await HasAccessAsync(staffId.Value, referral.Encounter.PatientID))
        {
            return Forbid();
        }

        string[] allowed = { "Pending", "Accepted", "Completed", "Cancelled" };
        var normalized = allowed.FirstOrDefault(v =>
            v.Equals(request.Status.Trim(), StringComparison.OrdinalIgnoreCase));

        if (normalized == null)
        {
            return BadRequest(new
            {
                message = "Status must be Pending, Accepted, Completed, or Cancelled."
            });
        }

        referral.Status = normalized;
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Referral status updated successfully.",
            referral.ReferralID,
            referral.Status
        });
    }

    [HttpPut("{referralId:int}")]
    public async Task<IActionResult> UpdateReferral(
        int referralId,
        [FromBody] UpdateDoctorReferralRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var referral = await _context.Referrals
            .Include(r => r.Encounter)
            .FirstOrDefaultAsync(r => r.ReferralID == referralId);

        if (referral == null)
        {
            return NotFound(new { message = "Referral not found." });
        }

        if (!await HasAccessAsync(staffId.Value, referral.Encounter.PatientID))
        {
            return Forbid();
        }

        if (request.ToHospitalId.HasValue)
        {
            bool hospitalExists = await _context.Hospitals
                .AsNoTracking()
                .AnyAsync(h => h.HospitalID == request.ToHospitalId.Value);

            if (!hospitalExists)
            {
                return BadRequest(new { message = "Receiving hospital is invalid." });
            }

            referral.ToHospitalID = request.ToHospitalId.Value;
        }

        if (request.ReferralDate.HasValue)
        {
            referral.ReferralDate = request.ReferralDate;
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Referral updated successfully.",
            referral.ReferralID
        });
    }

    [HttpDelete("{referralId:int}")]
    public async Task<IActionResult> CancelReferral(int referralId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var referral = await _context.Referrals
            .Include(r => r.Encounter)
            .FirstOrDefaultAsync(r => r.ReferralID == referralId);

        if (referral == null)
        {
            return NotFound(new { message = "Referral not found." });
        }

        if (!await HasAccessAsync(staffId.Value, referral.Encounter.PatientID))
        {
            return Forbid();
        }

        referral.Status = "Cancelled";
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Referral cancelled successfully.",
            referral.ReferralID
        });
    }

    private int? GetStaffId()
    {
        string? value = User.FindFirstValue(
            ClaimTypes.NameIdentifier
        );

        return int.TryParse(value, out int staffId)
            ? staffId
            : null;
    }

    private async Task<bool> HasAccessAsync(int staffId, int patientId)
    {
        bool active = await _context.Staff
            .AsNoTracking()
            .AnyAsync(s =>
                s.StaffID == staffId &&
                s.ActiveStatus != null &&
                s.ActiveStatus.ToLower() == "active");

        if (!active)
        {
            return false;
        }

        bool responsible = await _context.Encounters
            .AsNoTracking()
            .AnyAsync(e =>
                e.PatientID == patientId &&
                e.ResponsibleStaffID == staffId);

        if (responsible)
        {
            return true;
        }

        return await _context.Appointments
            .AsNoTracking()
            .AnyAsync(a =>
                a.PatientID == patientId &&
                a.DoctorStaffID == staffId);
    }
}

public class CreateDoctorReferralRequest
{
    public int EncounterId { get; set; }
    public int ToHospitalId { get; set; }
}

public class UpdateDoctorReferralStatusRequest
{
    public string? Status { get; set; }
}

public class UpdateDoctorReferralRequest
{
    public int? ToHospitalId { get; set; }
    public DateOnly? ReferralDate { get; set; }
}
