
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class HospitalsController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public HospitalsController(NHCPKContext context)
        {
            _context = context;
        }

        // GET: api/Hospitals
        [HttpGet]
        public async Task<IActionResult> GetHospitals()
        {
            var hospitals = await _context.Hospitals
                .AsNoTracking()
                .Select(h => new
                {
                    h.HospitalID,
                    h.RegulatorID,
                    h.Name,
                    h.FacilityType,
                    h.CareLevel,
                    h.Ownership,
                    h.Address,
                    h.District,
                    h.ProvinceRegion
                })
                .ToListAsync();

            return Ok(hospitals);
        }
    }
}
