using System.Security.Claims;

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;
using NationalHealthcareAPI.Models;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Doctor")]
public class DoctorPatientRecordsController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorPatientRecordsController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("{patientId:int}")]
    public async Task<IActionResult> GetPatientRecords(int patientId)
    {
        if (patientId <= 0)
        {
            return BadRequest(new
            {
                message = "A valid patient ID is required."
            });
        }

        string? staffIdClaim = User.FindFirstValue(
            ClaimTypes.NameIdentifier
        );

        if (!int.TryParse(staffIdClaim, out int staffId))
        {
            return Unauthorized(new
            {
                message = "Invalid doctor authentication."
            });
        }

        DateOnly today = DateOnly.FromDateTime(DateTime.UtcNow);

        int? hospitalId = await _context.StaffHospitalAssignments
            .AsNoTracking()
            .Where(a =>
                a.StaffID == staffId &&
                a.Role != null &&
                a.Role.ToLower() == "doctor" &&
                (!a.StartDate.HasValue || a.StartDate.Value <= today) &&
                (!a.EndDate.HasValue || a.EndDate.Value >= today))
            .OrderBy(a => a.HospitalID)
            .Select(a => (int?)a.HospitalID)
            .FirstOrDefaultAsync();

        bool doctorIsActive = await _context.Staff
            .AsNoTracking()
            .AnyAsync(s =>
                s.StaffID == staffId &&
                s.ActiveStatus != null &&
                s.ActiveStatus.ToLower() == "active");

        if (!doctorIsActive || hospitalId == null)
        {
            int? auditHospitalId = hospitalId ??
                await _context.StaffHospitalAssignments
                    .AsNoTracking()
                    .Where(a =>
                        a.StaffID == staffId &&
                        a.Role != null &&
                        a.Role.ToLower() == "doctor")
                    .OrderBy(a => a.HospitalID)
                    .Select(a => (int?)a.HospitalID)
                    .FirstOrDefaultAsync();

            if (auditHospitalId.HasValue &&
                await _context.Patients
                    .AsNoTracking()
                    .AnyAsync(p => p.PatientID == patientId))
            {
                await LogAccessAsync(
                    patientId,
                    staffId,
                    auditHospitalId.Value,
                    "Denied"
                );
            }

            return Forbid();
        }

        bool hasAuthorization = await _context.AccessAuthorizations
            .AsNoTracking()
            .Where(a =>
                a.PatientID == patientId &&
                a.AuthorizedPartyRole != null &&
                a.AuthorizedPartyRole.ToLower() == "doctor" &&
                a.Status != null &&
                a.Status.ToLower() == "active" &&
                (!a.StartDate.HasValue || a.StartDate.Value <= today) &&
                (!a.EndDate.HasValue || a.EndDate.Value >= today))
            .Select(a => a.Scope)
            .AnyAsync(scope =>
                scope != null &&
                (scope.ToLower().Contains("medical") ||
                 scope.ToLower().Contains("record") ||
                 scope.Trim().ToLower() == "all"));

        bool patientExists = await _context.Patients
            .AsNoTracking()
            .AnyAsync(p => p.PatientID == patientId);

        if (!hasAuthorization)
        {
            if (patientExists)
            {
                await LogAccessAsync(
                    patientId,
                    staffId,
                    hospitalId.Value,
                    "Denied"
                );
            }

            return Forbid();
        }

        if (!patientExists)
        {
            return NotFound(new
            {
                message = "Patient not found."
            });
        }

        var patient = await _context.Patients
            .AsNoTracking()
            .Where(p => p.PatientID == patientId)
            .Select(p => new
            {
                p.PatientID,
                p.FullName,
                p.NationalMRNumber,
                p.DateOfBirth
            })
            .FirstAsync();

        var encounters = await _context.Encounters
            .AsNoTracking()
            .Where(e => e.PatientID == patientId)
            .OrderByDescending(e => e.StartDateTime)
            .Select(e => new
            {
                e.EncounterID,
                e.EncounterType,
                e.StartDateTime,
                e.EndDateTime,
                HospitalName = e.Hospital.Name,
                HospitalDistrict = e.Hospital.District,
                HospitalProvince = e.Hospital.ProvinceRegion,
                Diagnoses = e.Diagnoses.Select(d => new
                {
                    d.DiagnosisID,
                    d.PrimaryFlag,
                    d.ICD11Code.ICD11Identifier,
                    d.ICD11Code.ICD11Title,
                    d.ICD11Code.ICD11Release
                }).ToList()
            })
            .ToListAsync();

        await LogAccessAsync(
            patientId,
            staffId,
            hospitalId.Value,
            "Granted"
        );

        return Ok(new
        {
            patient.PatientID,
            patient.FullName,
            patient.NationalMRNumber,
            patient.DateOfBirth,
            Encounters = encounters
        });
    }

    private async Task LogAccessAsync(
        int patientId,
        int staffId,
        int hospitalId,
        string outcome)
    {
        _context.RecordAccessLogs.Add(new RecordAccessLog
        {
            PatientID = patientId,
            UserStaffID = staffId,
            HospitalID = hospitalId,
            AccessTime = DateTime.UtcNow,
            Purpose = "Patient medical record review",
            Action = "View patient records",
            Outcome = outcome
        });

        await _context.SaveChangesAsync();
    }
}
