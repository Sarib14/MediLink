
using System.Security.Claims;

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Doctor")]
public class DoctorAppointmentsController : ControllerBase
{
    private readonly NHCPKContext _context;

    public DoctorAppointmentsController(NHCPKContext context)
    {
        _context = context;
    }

    // GET APPOINTMENTS ASSIGNED TO LOGGED-IN DOCTOR
    [HttpGet("my-appointments")]
    public async Task<IActionResult> GetMyAppointments()
    {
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

        var appointments = await _context.Appointments
            .AsNoTracking()
            .Where(a => a.DoctorStaffID == staffId)
            .Include(a => a.Patient)
            .Include(a => a.Hospital)
            .OrderByDescending(a => a.AppointmentDateTime)
            .Select(a => new
            {
                appointmentID = a.AppointmentID,
                patientID = a.PatientID,
                patientName = a.Patient.FullName,
                hospitalID = a.HospitalID,
                hospitalName = a.Hospital.Name,
                hospitalDistrict = a.Hospital.District,
                hospitalProvince = a.Hospital.ProvinceRegion,
                appointmentDateTime = a.AppointmentDateTime,
                status = a.Status
            })
            .ToListAsync();

        return Ok(appointments);
    }

    [HttpPut("{appointmentId:int}/status")]
    public async Task<IActionResult> UpdateAppointmentStatus(
        int appointmentId,
        [FromBody] DoctorAppointmentStatusRequest request)
    {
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

        if (string.IsNullOrWhiteSpace(request.Status))
        {
            return BadRequest(new
            {
                message = "Appointment status is required."
            });
        }

        string status = request.Status.Trim();
        string[] allowedStatuses =
        {
            "Confirmed",
            "Completed",
            "Cancelled"
        };

        if (!allowedStatuses.Contains(
            status,
            StringComparer.OrdinalIgnoreCase))
        {
            return BadRequest(new
            {
                message = "Only Confirmed, Completed, or Cancelled is allowed."
            });
        }

        var appointment = await _context.Appointments
            .FirstOrDefaultAsync(a =>
                a.AppointmentID == appointmentId &&
                a.DoctorStaffID == staffId);

        if (appointment == null)
        {
            return NotFound(new
            {
                message = "Appointment not found or not assigned to you."
            });
        }

        string currentStatus =
            appointment.Status?.Trim() ?? string.Empty;

        if (currentStatus.Equals(
            "Cancelled",
            StringComparison.OrdinalIgnoreCase) ||
            currentStatus.Equals(
            "Completed",
            StringComparison.OrdinalIgnoreCase))
        {
            return BadRequest(new
            {
                message =
                    $"A {currentStatus} appointment cannot be changed."
            });
        }

        appointment.Status = allowedStatuses.First(
            value => value.Equals(status, StringComparison.OrdinalIgnoreCase));

        await _context.SaveChangesAsync();

        return Ok(new
        {
            appointment.AppointmentID,
            appointment.Status
        });
    }
}

public class DoctorAppointmentStatusRequest
{
    public string? Status { get; set; }
}
