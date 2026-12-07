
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
    public class PatientLabResultsController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public PatientLabResultsController(NHCPKContext context)
        {
            _context = context;
        }

        [HttpGet("me")]
        public async Task<IActionResult> GetMyLabResults()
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

            var labResults = await _context.LabResults
                .AsNoTracking()
                .Where(r => r.LabOrder.Encounter.PatientID == patientId)
                .Include(r => r.LabOrder)
                    .ThenInclude(o => o.Test)
                .Include(r => r.LabOrder)
                    .ThenInclude(o => o.Encounter)
                .OrderByDescending(r => r.ResultDateTime)
                .ToListAsync();

            var result = labResults.Select(r => new
            {
                r.ResultID,
                r.LabOrderID,

                r.LabOrder.EncounterID,
                EncounterType = r.LabOrder.Encounter.EncounterType,

                r.LabOrder.TestID,
                TestName = r.LabOrder.Test.TestName,
                SpecimenType = r.LabOrder.Test.SpecimenType,

                OrderDateTime = r.LabOrder.OrderDateTime,

                r.ResultValue,
                r.Units,
                r.ReferenceRange,
                r.ResultStatus,
                r.ResultDateTime
            }).ToList();

            return Ok(result);
        }
    }
}
