using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class DatabaseTestController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public DatabaseTestController(NHCPKContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> CheckDatabaseConnection()
        {
            bool isConnected =
                await _context.Database.CanConnectAsync();

            if (isConnected)
            {
                return Ok(new
                {
                    status = "Connected",
                    database = "NHCPK",
                    message = "Database connection successful!"
                });
            }

            return StatusCode(503, new
            {
                status = "Disconnected",
                message = "Unable to connect to the database."
            });
        }
    }
}