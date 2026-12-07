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
public class DoctorLabOrdersController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorLabOrdersController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("tests")]
    public async Task<IActionResult> GetTests()
    {
        var tests = await _context.LabTestCatalogs
            .AsNoTracking()
            .OrderBy(t => t.TestName)
            .Select(t => new
            {
                t.TestID,
                t.TestName,
                t.SpecimenType,
                t.Description
            })
            .ToListAsync();

        return Ok(tests);
    }

    [HttpGet("patient/{patientId:int}")]
    public async Task<IActionResult> GetPatientLabOrders(int patientId)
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

        var orders = await _context.LabOrders
            .AsNoTracking()
            .Where(o => o.Encounter.PatientID == patientId)
            .Include(o => o.Test)
            .Include(o => o.LabResults)
            .Include(o => o.OrderedByStaff)
            .OrderByDescending(o => o.OrderDateTime)
            .Select(o => new
            {
                o.LabOrderID,
                o.EncounterID,
                o.TestID,
                TestName = o.Test.TestName,
                SpecimenType = o.Test.SpecimenType,
                o.OrderDateTime,
                o.Status,
                OrderedBy = o.OrderedByStaff != null
                    ? o.OrderedByStaff.FullName
                    : null,
                Results = o.LabResults.Select(r => new
                {
                    r.ResultID,
                    r.ResultValue,
                    r.Units,
                    r.ReferenceRange,
                    r.ResultStatus,
                    r.ResultDateTime
                }).ToList()
            })
            .ToListAsync();

        return Ok(orders);
    }

    [HttpPost]
    public async Task<IActionResult> CreateLabOrder(
        [FromBody] CreateDoctorLabOrderRequest request)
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

        bool testExists = await _context.LabTestCatalogs
            .AsNoTracking()
            .AnyAsync(t => t.TestID == request.TestId);

        if (!testExists)
        {
            return BadRequest(new
            {
                message = "Selected laboratory test is invalid."
            });
        }

        var order = new LabOrder
        {
            EncounterID = encounter.EncounterID,
            TestID = request.TestId,
            OrderedByStaffID = staffId.Value,
            OrderDateTime = DateTime.UtcNow,
            Status = "Ordered"
        };

        _context.LabOrders.Add(order);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Lab order created successfully.",
            order.LabOrderID,
            order.Status
        });
    }

    [HttpPut("{labOrderId:int}/status")]
    public async Task<IActionResult> UpdateLabOrderStatus(
        int labOrderId,
        [FromBody] UpdateLabOrderStatusRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        if (string.IsNullOrWhiteSpace(request.Status))
        {
            return BadRequest(new { message = "Lab order status is required." });
        }

        var order = await _context.LabOrders
            .Include(o => o.Encounter)
            .FirstOrDefaultAsync(o => o.LabOrderID == labOrderId);

        if (order == null)
        {
            return NotFound(new { message = "Lab order not found." });
        }

        if (!await HasAccessAsync(staffId.Value, order.Encounter.PatientID))
        {
            return Forbid();
        }

        string[] allowed = { "Ordered", "Collected", "In Progress", "Completed", "Cancelled" };
        var normalized = allowed.FirstOrDefault(v =>
            v.Equals(request.Status.Trim(), StringComparison.OrdinalIgnoreCase));

        if (normalized == null)
        {
            return BadRequest(new
            {
                message = "Status must be Ordered, Collected, In Progress, Completed, or Cancelled."
            });
        }

        order.Status = normalized;
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Lab order status updated successfully.",
            order.LabOrderID,
            order.Status
        });
    }

    [HttpPost("{labOrderId:int}/results")]
    public async Task<IActionResult> CreateLabResult(
        int labOrderId,
        [FromBody] CreateLabResultRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var order = await _context.LabOrders
            .Include(o => o.Encounter)
            .FirstOrDefaultAsync(o => o.LabOrderID == labOrderId);

        if (order == null)
        {
            return NotFound(new { message = "Lab order not found." });
        }

        if (!await HasAccessAsync(staffId.Value, order.Encounter.PatientID))
        {
            return Forbid();
        }

        if (string.IsNullOrWhiteSpace(request.ResultValue))
        {
            return BadRequest(new { message = "Result value is required." });
        }

        var result = new LabResult
        {
            LabOrderID = labOrderId,
            ResultValue = request.ResultValue.Trim(),
            Units = string.IsNullOrWhiteSpace(request.Units) ? null : request.Units.Trim(),
            ReferenceRange = string.IsNullOrWhiteSpace(request.ReferenceRange)
                ? null
                : request.ReferenceRange.Trim(),
            ResultStatus = string.IsNullOrWhiteSpace(request.ResultStatus)
                ? "Final"
                : request.ResultStatus.Trim(),
            ResultDateTime = DateTime.UtcNow
        };

        _context.LabResults.Add(result);
        order.Status = "Completed";
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Lab result entered successfully.",
            result.ResultID
        });
    }

    [HttpPut("results/{resultId:int}")]
    public async Task<IActionResult> UpdateLabResult(
        int resultId,
        [FromBody] CreateLabResultRequest request)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var result = await _context.LabResults
            .Include(r => r.LabOrder)
                .ThenInclude(o => o.Encounter)
            .FirstOrDefaultAsync(r => r.ResultID == resultId);

        if (result == null)
        {
            return NotFound(new { message = "Lab result not found." });
        }

        if (!await HasAccessAsync(
                staffId.Value,
                result.LabOrder.Encounter.PatientID))
        {
            return Forbid();
        }

        if (request.ResultValue != null)
        {
            if (string.IsNullOrWhiteSpace(request.ResultValue))
            {
                return BadRequest(new { message = "Result value cannot be empty." });
            }

            result.ResultValue = request.ResultValue.Trim();
        }

        if (request.Units != null)
        {
            result.Units = string.IsNullOrWhiteSpace(request.Units)
                ? null
                : request.Units.Trim();
        }

        if (request.ReferenceRange != null)
        {
            result.ReferenceRange = string.IsNullOrWhiteSpace(request.ReferenceRange)
                ? null
                : request.ReferenceRange.Trim();
        }

        if (request.ResultStatus != null)
        {
            result.ResultStatus = request.ResultStatus.Trim();
        }

        result.ResultDateTime = DateTime.UtcNow;
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Lab result updated successfully.",
            result.ResultID
        });
    }

    [HttpDelete("results/{resultId:int}")]
    public async Task<IActionResult> DeleteLabResult(int resultId)
    {
        int? staffId = GetStaffId();
        if (staffId == null)
        {
            return Unauthorized();
        }

        var result = await _context.LabResults
            .Include(r => r.LabOrder)
                .ThenInclude(o => o.Encounter)
            .FirstOrDefaultAsync(r => r.ResultID == resultId);

        if (result == null)
        {
            return NotFound(new { message = "Lab result not found." });
        }

        if (!await HasAccessAsync(
                staffId.Value,
                result.LabOrder.Encounter.PatientID))
        {
            return Forbid();
        }

        _context.LabResults.Remove(result);
        result.LabOrder.Status = "In Progress";
        await _context.SaveChangesAsync();

        return Ok(new { message = "Lab result deleted successfully." });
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

public class CreateDoctorLabOrderRequest
{
    public int EncounterId { get; set; }
    public int TestId { get; set; }
}

public class UpdateLabOrderStatusRequest
{
    public string? Status { get; set; }
}

public class CreateLabResultRequest
{
    public string? ResultValue { get; set; }
    public string? Units { get; set; }
    public string? ReferenceRange { get; set; }
    public string? ResultStatus { get; set; }
}
