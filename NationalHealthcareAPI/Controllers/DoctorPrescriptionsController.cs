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
public class DoctorPrescriptionsController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorPrescriptionsController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("medicines")]
    public async Task<IActionResult> GetMedicines()
    {
        var medicines = await _context.MedicineCatalogs
            .AsNoTracking()
            .OrderBy(m => m.MedicineName)
            .Select(m => new
            {
                m.MedicineID,
                m.MedicineName
            })
            .ToListAsync();

        return Ok(medicines);
    }

    [HttpGet("patient/{patientId:int}")]
    public async Task<IActionResult> GetPatientPrescriptions(int patientId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new
            {
                message = "Invalid doctor authentication."
            });
        }

        bool authorized = await HasPatientPrescriptionAccessAsync(
            staffId.Value,
            patientId
        );

        if (!authorized)
        {
            return Forbid();
        }

        var prescriptions = await _context.Prescriptions
            .AsNoTracking()
            .Where(p =>
                p.Encounter.PatientID == patientId)
            .Include(p => p.PrescriberStaff)
            .Include(p => p.PrescriptionItems)
                .ThenInclude(i => i.Medicine)
            .Include(p => p.Encounter)
            .OrderByDescending(p => p.PrescribedDate)
            .Select(p => new
            {
                p.PrescriptionID,
                p.EncounterID,
                p.PrescribedDate,
                p.Status,
                PrescriberName = p.PrescriberStaff != null
                    ? p.PrescriberStaff.FullName
                    : null,
                Items = p.PrescriptionItems.Select(i => new
                {
                    i.PrescriptionItemID,
                    i.MedicineID,
                    MedicineName = i.Medicine != null
                        ? i.Medicine.MedicineName
                        : null,
                    i.Dose,
                    i.Route,
                    i.Frequency,
                    i.Duration
                }).ToList()
            })
            .ToListAsync();

        return Ok(prescriptions);
    }

    [HttpPost]
    public async Task<IActionResult> CreatePrescription(
        [FromBody] CreateDoctorPrescriptionRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new
            {
                message = "Invalid doctor authentication."
            });
        }

        if (request.EncounterId <= 0)
        {
            return BadRequest(new
            {
                message = "Encounter ID is required."
            });
        }

        if (request.Items == null || request.Items.Count == 0)
        {
            return BadRequest(new
            {
                message = "Add at least one prescription item."
            });
        }

        var encounter = await _context.Encounters
            .AsNoTracking()
            .FirstOrDefaultAsync(e =>
                e.EncounterID == request.EncounterId);

        if (encounter == null)
        {
            return NotFound(new
            {
                message = "Encounter not found."
            });
        }

        bool authorized = await HasPatientPrescriptionAccessAsync(
            staffId.Value,
            encounter.PatientID
        );

        if (!authorized)
        {
            return Forbid();
        }

        var medicineIds = request.Items
            .Where(i => !string.IsNullOrWhiteSpace(i.MedicineId))
            .Select(i => i.MedicineId!.Trim())
            .Distinct()
            .ToList();

        var validMedicineIds = await _context.MedicineCatalogs
            .AsNoTracking()
            .Where(m => medicineIds.Contains(m.MedicineID))
            .Select(m => m.MedicineID)
            .ToListAsync();

        if (validMedicineIds.Count != medicineIds.Count)
        {
            return BadRequest(new
            {
                message = "One or more selected medicines are invalid."
            });
        }

        await using var transaction =
            await _context.Database.BeginTransactionAsync();

        try
        {
            var prescription = new Prescription
            {
                EncounterID = encounter.EncounterID,
                PrescriberStaffID = staffId.Value,
                PrescribedDate = DateOnly.FromDateTime(DateTime.UtcNow),
                Status = "Active"
            };

            _context.Prescriptions.Add(prescription);
            await _context.SaveChangesAsync();

            foreach (var item in request.Items)
            {
                _context.PrescriptionItems.Add(new PrescriptionItem
                {
                    PrescriptionID = prescription.PrescriptionID,
                    MedicineID = item.MedicineId?.Trim(),
                    Dose = item.Dose?.Trim(),
                    Route = item.Route?.Trim(),
                    Frequency = item.Frequency?.Trim(),
                    Duration = item.Duration?.Trim()
                });
            }

            await _context.SaveChangesAsync();
            await transaction.CommitAsync();

            return Ok(new
            {
                message = "Prescription created successfully.",
                prescription.PrescriptionID,
                status = prescription.Status
            });
        }
        catch
        {
            await transaction.RollbackAsync();
            throw;
        }
    }

    [HttpPut("{prescriptionId:int}/status")]
    public async Task<IActionResult> UpdatePrescriptionStatus(
        int prescriptionId,
        [FromBody] UpdatePrescriptionStatusRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        if (string.IsNullOrWhiteSpace(request.Status))
        {
            return BadRequest(new { message = "Prescription status is required." });
        }

        var prescription = await _context.Prescriptions
            .Include(p => p.Encounter)
            .FirstOrDefaultAsync(p => p.PrescriptionID == prescriptionId);

        if (prescription == null)
        {
            return NotFound(new { message = "Prescription not found." });
        }

        if (!await HasPatientPrescriptionAccessAsync(
                staffId.Value,
                prescription.Encounter.PatientID))
        {
            return Forbid();
        }

        string[] allowed = { "Active", "Completed", "Cancelled" };
        var normalized = allowed.FirstOrDefault(v =>
            v.Equals(request.Status.Trim(), StringComparison.OrdinalIgnoreCase));

        if (normalized == null)
        {
            return BadRequest(new
            {
                message = "Status must be Active, Completed, or Cancelled."
            });
        }

        prescription.Status = normalized;
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Prescription status updated successfully.",
            prescription.PrescriptionID,
            prescription.Status
        });
    }

    [HttpPut("items/{prescriptionItemId:int}")]
    public async Task<IActionResult> UpdatePrescriptionItem(
        int prescriptionItemId,
        [FromBody] DoctorPrescriptionItemRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var item = await _context.PrescriptionItems
            .Include(i => i.Prescription)
                .ThenInclude(p => p.Encounter)
            .FirstOrDefaultAsync(i => i.PrescriptionItemID == prescriptionItemId);

        if (item == null)
        {
            return NotFound(new { message = "Prescription item not found." });
        }

        if (!await HasPatientPrescriptionAccessAsync(
                staffId.Value,
                item.Prescription.Encounter.PatientID))
        {
            return Forbid();
        }

        if (item.Prescription.Status != null &&
            item.Prescription.Status.Equals("Cancelled", StringComparison.OrdinalIgnoreCase))
        {
            return BadRequest(new { message = "Cancelled prescriptions cannot be modified." });
        }

        if (!string.IsNullOrWhiteSpace(request.MedicineId))
        {
            bool medicineExists = await _context.MedicineCatalogs
                .AsNoTracking()
                .AnyAsync(m => m.MedicineID == request.MedicineId.Trim());

            if (!medicineExists)
            {
                return BadRequest(new { message = "Selected medicine is invalid." });
            }

            item.MedicineID = request.MedicineId.Trim();
        }

        if (request.Dose != null) item.Dose = request.Dose.Trim();
        if (request.Route != null) item.Route = request.Route.Trim();
        if (request.Frequency != null) item.Frequency = request.Frequency.Trim();
        if (request.Duration != null) item.Duration = request.Duration.Trim();

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Prescription item updated successfully.",
            item.PrescriptionItemID
        });
    }

    [HttpDelete("items/{prescriptionItemId:int}")]
    public async Task<IActionResult> DeletePrescriptionItem(int prescriptionItemId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized(new { message = "Invalid doctor authentication." });
        }

        var item = await _context.PrescriptionItems
            .Include(i => i.Prescription)
                .ThenInclude(p => p.Encounter)
            .FirstOrDefaultAsync(i => i.PrescriptionItemID == prescriptionItemId);

        if (item == null)
        {
            return NotFound(new { message = "Prescription item not found." });
        }

        if (!await HasPatientPrescriptionAccessAsync(
                staffId.Value,
                item.Prescription.Encounter.PatientID))
        {
            return Forbid();
        }

        bool isLastItem = await _context.PrescriptionItems
            .CountAsync(i => i.PrescriptionID == item.PrescriptionID) == 1;

        if (isLastItem)
        {
            return Conflict(new
            {
                message = "The last prescription item cannot be deleted. Cancel the prescription instead."
            });
        }

        _context.PrescriptionItems.Remove(item);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Prescription item deleted successfully." });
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

    private async Task<bool> HasPatientPrescriptionAccessAsync(
        int staffId,
        int patientId)
    {
        bool doctorIsActive = await _context.Staff
            .AsNoTracking()
            .AnyAsync(s =>
                s.StaffID == staffId &&
                s.ActiveStatus != null &&
                s.ActiveStatus.ToLower() == "active");

        if (!doctorIsActive)
        {
            return false;
        }

        bool responsibleOrAssigned = await _context.Encounters
            .AsNoTracking()
            .AnyAsync(e =>
                e.PatientID == patientId &&
                e.ResponsibleStaffID == staffId);

        if (!responsibleOrAssigned)
        {
            responsibleOrAssigned = await _context.Appointments
                .AsNoTracking()
                .AnyAsync(a =>
                    a.PatientID == patientId &&
                    a.DoctorStaffID == staffId);
        }

        return responsibleOrAssigned;
    }
}

public class CreateDoctorPrescriptionRequest
{
    public int EncounterId { get; set; }
    public List<DoctorPrescriptionItemRequest> Items { get; set; } =
        new();
}

public class DoctorPrescriptionItemRequest
{
    public string? MedicineId { get; set; }
    public string? Dose { get; set; }
    public string? Route { get; set; }
    public string? Frequency { get; set; }
    public string? Duration { get; set; }
}

public class UpdatePrescriptionStatusRequest
{
    public string? Status { get; set; }
}
