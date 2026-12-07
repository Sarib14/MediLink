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
public class DoctorEncountersController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorEncountersController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("patient/{patientId:int}")]
    public async Task<IActionResult> GetEncounters(int patientId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        if (!await HasPatientAccessAsync(staffId.Value, patientId))
        {
            return Forbid();
        }

        var encounters = await _context.Encounters
            .AsNoTracking()
            .Where(e => e.PatientID == patientId)
            .OrderByDescending(e => e.StartDateTime)
            .Select(e => new
            {
                e.EncounterID,
                e.PatientID,
                e.HospitalID,
                HospitalName = e.Hospital.Name,
                e.ResponsibleStaffID,
                ResponsibleStaffName = e.ResponsibleStaff.FullName,
                e.EncounterType,
                e.StartDateTime,
                e.EndDateTime,
                Diagnoses = e.Diagnoses.Select(d => new
                {
                    d.DiagnosisID,
                    d.PrimaryFlag,
                    d.RecordedByStaffID,
                    d.ICD11CodeID,
                    d.ICD11Code.ICD11Identifier,
                    d.ICD11Code.ICD11Title,
                    d.ICD11Code.ICD11Release
                }).ToList()
            })
            .ToListAsync();

        return Ok(encounters);
    }

    [HttpPost]
    public async Task<IActionResult> CreateEncounter(
        [FromBody] CreateEncounterRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        if (request.PatientId <= 0 ||
            request.HospitalId <= 0 ||
            string.IsNullOrWhiteSpace(request.EncounterType))
        {
            return BadRequest(new
            {
                message = "Patient, hospital, and encounter type are required."
            });
        }

        if (!await HasPatientAccessAsync(staffId.Value, request.PatientId))
        {
            return Forbid();
        }

        bool hospitalAssigned = await _context.StaffHospitalAssignments
            .AsNoTracking()
            .AnyAsync(a =>
                a.StaffID == staffId.Value &&
                a.HospitalID == request.HospitalId &&
                a.Role != null &&
                (a.Role.ToLower() == "physician" ||
                 a.Role.ToLower() == "doctor"));

        if (!hospitalAssigned)
        {
            return Forbid();
        }

        var encounter = new Encounter
        {
            PatientID = request.PatientId,
            HospitalID = request.HospitalId,
            ResponsibleStaffID = staffId.Value,
            EncounterType = request.EncounterType.Trim(),
            StartDateTime = request.StartDateTime ?? DateTime.UtcNow,
            EndDateTime = request.EndDateTime
        };

        _context.Encounters.Add(encounter);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Encounter created successfully.",
            encounter.EncounterID
        });
    }

    [HttpPut("{encounterId:int}")]
    public async Task<IActionResult> UpdateEncounter(
        int encounterId,
        [FromBody] UpdateEncounterRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var encounter = await _context.Encounters
            .FirstOrDefaultAsync(e => e.EncounterID == encounterId);

        if (encounter == null)
        {
            return NotFound(new { message = "Encounter not found." });
        }

        if (encounter.ResponsibleStaffID != staffId.Value &&
            !await HasPatientAccessAsync(staffId.Value, encounter.PatientID))
        {
            return Forbid();
        }

        if (request.EncounterType != null)
        {
            if (string.IsNullOrWhiteSpace(request.EncounterType))
            {
                return BadRequest(new { message = "Encounter type cannot be empty." });
            }

            encounter.EncounterType = request.EncounterType.Trim();
        }

        if (request.StartDateTime.HasValue)
        {
            encounter.StartDateTime = request.StartDateTime;
        }

        if (request.EndDateTime.HasValue)
        {
            encounter.EndDateTime = request.EndDateTime;
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Encounter updated successfully.",
            encounter.EncounterID
        });
    }

    [HttpGet("icd11")]
    public async Task<IActionResult> SearchIcd11(
        [FromQuery] string? query)
    {
        var search = await _context.ICD11Catalogs
            .AsNoTracking()
            .Where(c =>
                string.IsNullOrWhiteSpace(query) ||
                c.ICD11Identifier.Contains(query!) ||
                c.ICD11Title.Contains(query!))
            .OrderBy(c => c.ICD11Identifier)
            .Take(100)
            .Select(c => new
            {
                c.ICD11CodeID,
                c.ICD11Identifier,
                c.ICD11Title,
                c.ICD11Release
            })
            .ToListAsync();

        return Ok(search);
    }

    [HttpPost("{encounterId:int}/diagnoses")]
    public async Task<IActionResult> CreateDiagnosis(
        int encounterId,
        [FromBody] DiagnosisRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var encounter = await _context.Encounters
            .AsNoTracking()
            .FirstOrDefaultAsync(e => e.EncounterID == encounterId);

        if (encounter == null)
        {
            return NotFound(new { message = "Encounter not found." });
        }

        if (!await HasPatientAccessAsync(staffId.Value, encounter.PatientID))
        {
            return Forbid();
        }

        bool codeExists = await _context.ICD11Catalogs
            .AsNoTracking()
            .AnyAsync(c => c.ICD11CodeID == request.Icd11CodeId);

        if (!codeExists)
        {
            return BadRequest(new { message = "Invalid ICD-11 code." });
        }

        var diagnosis = new Diagnosis
        {
            EncounterID = encounterId,
            ICD11CodeID = request.Icd11CodeId,
            PrimaryFlag = request.PrimaryFlag,
            RecordedByStaffID = staffId.Value
        };

        _context.Diagnoses.Add(diagnosis);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Diagnosis added successfully.",
            diagnosis.DiagnosisID
        });
    }

    [HttpPut("diagnoses/{diagnosisId:int}")]
    public async Task<IActionResult> UpdateDiagnosis(
        int diagnosisId,
        [FromBody] DiagnosisRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var diagnosis = await _context.Diagnoses
            .Include(d => d.Encounter)
            .FirstOrDefaultAsync(d => d.DiagnosisID == diagnosisId);

        if (diagnosis == null)
        {
            return NotFound(new { message = "Diagnosis not found." });
        }

        if (!await HasPatientAccessAsync(staffId.Value, diagnosis.Encounter.PatientID))
        {
            return Forbid();
        }

        if (request.Icd11CodeId > 0)
        {
            bool codeExists = await _context.ICD11Catalogs
                .AsNoTracking()
                .AnyAsync(c => c.ICD11CodeID == request.Icd11CodeId);

            if (!codeExists)
            {
                return BadRequest(new { message = "Invalid ICD-11 code." });
            }

            diagnosis.ICD11CodeID = request.Icd11CodeId;
        }

        if (request.PrimaryFlag != null)
        {
            diagnosis.PrimaryFlag = request.PrimaryFlag.Trim();
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Diagnosis updated successfully.",
            diagnosis.DiagnosisID
        });
    }

    [HttpDelete("diagnoses/{diagnosisId:int}")]
    public async Task<IActionResult> DeleteDiagnosis(int diagnosisId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var diagnosis = await _context.Diagnoses
            .Include(d => d.Encounter)
            .FirstOrDefaultAsync(d => d.DiagnosisID == diagnosisId);

        if (diagnosis == null)
        {
            return NotFound(new { message = "Diagnosis not found." });
        }

        if (!await HasPatientAccessAsync(staffId.Value, diagnosis.Encounter.PatientID))
        {
            return Forbid();
        }

        _context.Diagnoses.Remove(diagnosis);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Diagnosis deleted successfully." });
    }

    private int? GetStaffId()
    {
        string? value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        return int.TryParse(value, out int staffId) ? staffId : null;
    }

    private async Task<bool> HasPatientAccessAsync(int staffId, int patientId)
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

        bool assigned = await _context.StaffHospitalAssignments
            .AsNoTracking()
            .AnyAsync(a =>
                a.StaffID == staffId &&
                a.Role != null &&
                (a.Role.ToLower() == "physician" ||
                 a.Role.ToLower() == "doctor"));

        if (!assigned)
        {
            return false;
        }

        bool responsibleOrAssigned =
            await _context.Encounters
                .AsNoTracking()
                .AnyAsync(e =>
                    e.PatientID == patientId &&
                    e.ResponsibleStaffID == staffId);

        if (!responsibleOrAssigned)
        {
            responsibleOrAssigned =
                await _context.Appointments
                    .AsNoTracking()
                    .AnyAsync(a =>
                        a.PatientID == patientId &&
                        a.DoctorStaffID == staffId);
        }

        if (responsibleOrAssigned)
        {
            return true;
        }

        DateOnly today = DateOnly.FromDateTime(DateTime.UtcNow);
        return await _context.AccessAuthorizations
            .AsNoTracking()
            .AnyAsync(a =>
                a.PatientID == patientId &&
                a.AuthorizedPartyRole != null &&
                a.AuthorizedPartyRole.ToLower() == "doctor" &&
                a.Status != null &&
                a.Status.ToLower() == "active" &&
                (!a.StartDate.HasValue || a.StartDate.Value <= today) &&
                (!a.EndDate.HasValue || a.EndDate.Value >= today));
    }
}

public class CreateEncounterRequest
{
    public int PatientId { get; set; }
    public int HospitalId { get; set; }
    public string? EncounterType { get; set; }
    public DateTime? StartDateTime { get; set; }
    public DateTime? EndDateTime { get; set; }
}

public class UpdateEncounterRequest
{
    public string? EncounterType { get; set; }
    public DateTime? StartDateTime { get; set; }
    public DateTime? EndDateTime { get; set; }
}

public class DiagnosisRequest
{
    public int Icd11CodeId { get; set; }
    public string? PrimaryFlag { get; set; }
}
