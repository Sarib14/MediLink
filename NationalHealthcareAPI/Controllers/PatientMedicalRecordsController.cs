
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
    public class PatientMedicalRecordsController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public PatientMedicalRecordsController(NHCPKContext context)
        {
            _context = context;
        }

        // GET: api/PatientMedicalRecords/me
        [HttpGet("me")]
        public async Task<IActionResult> GetMyMedicalRecords()
        {
            // GET AUTHENTICATED PATIENT ID
            string? patientIdValue =
                User.FindFirstValue(ClaimTypes.NameIdentifier);

            if (!int.TryParse(patientIdValue, out int patientId))
            {
                return Unauthorized(new
                {
                    message = "Invalid patient authentication."
                });
            }

            // RETRIEVE PATIENT ENCOUNTERS AND DIAGNOSES
            var encounters = await _context.Encounters
                .AsNoTracking()
                .Where(e => e.PatientID == patientId)
                .Include(e => e.Hospital)
                .Include(e => e.Diagnoses)
                    .ThenInclude(d => d.ICD11Code)
                .OrderByDescending(e => e.StartDateTime)
                .ToListAsync();

            // PREPARE MEDICAL RECORD RESPONSE
            var medicalRecords = encounters.Select(e => new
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

            }).ToList();

            return Ok(medicalRecords);
        }
    }
}
