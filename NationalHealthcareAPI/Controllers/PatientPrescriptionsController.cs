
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
    public class PatientPrescriptionsController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public PatientPrescriptionsController(NHCPKContext context)
        {
            _context = context;
        }

        // GET: api/PatientPrescriptions/me
        [HttpGet("me")]
        public async Task<IActionResult> GetMyPrescriptions()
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

            var prescriptions = await _context.Prescriptions
                .AsNoTracking()
                .Where(p => p.Encounter.PatientID == patientId)
                .Include(p => p.Encounter)
                .Include(p => p.PrescriptionItems)
                    .ThenInclude(item => item.Medicine)
                .OrderByDescending(p => p.PrescribedDate)
                .ToListAsync();

            var result = prescriptions.Select(p => new
            {
                p.PrescriptionID,
                p.EncounterID,
                p.PrescribedDate,
                p.Status,

                EncounterType = p.Encounter.EncounterType,

                Medicines = p.PrescriptionItems.Select(item => new
                {
                    item.PrescriptionItemID,
                    item.MedicineID,

                    MedicineName = item.Medicine != null
                        ? item.Medicine.MedicineName
                        : "Medicine information unavailable",

                    item.Dose,
                    item.Route,
                    item.Frequency,
                    item.Duration
                }).ToList()
            }).ToList();

            return Ok(result);
        }
    }
}
