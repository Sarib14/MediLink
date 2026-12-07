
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
    public class PatientAppointmentsController : ControllerBase
    {
        private readonly NHCPKContext _context;

        public PatientAppointmentsController(NHCPKContext context)
        {
            _context = context;
        }

        [HttpGet("me")]
        public async Task<IActionResult> GetMyAppointments()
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

            var appointments = await _context.Appointments
                .AsNoTracking()
                .Where(a => a.PatientID == patientId)
                .Include(a => a.Hospital)
                .Include(a => a.DoctorStaff)
                .Include(a => a.EncounterAppointment)
                    .ThenInclude(ea => ea!.Encounter)
                .OrderByDescending(a => a.AppointmentDateTime)
                .ToListAsync();

            var result = appointments.Select(a => new
            {
                a.AppointmentID,
                a.PatientID,
                a.HospitalID,
                HospitalName = a.Hospital.Name,
                HospitalDistrict = a.Hospital.District,
                HospitalProvince = a.Hospital.ProvinceRegion,

                a.DoctorStaffID,
                DoctorName = a.DoctorStaff.FullName,
                DoctorContact = a.DoctorStaff.Contact,

                a.AppointmentDateTime,
                a.Status,

                EncounterID = a.EncounterAppointment != null
                    ? (int?)a.EncounterAppointment.EncounterID
                    : null,

                EncounterType = a.EncounterAppointment != null
                    ? a.EncounterAppointment.Encounter.EncounterType
                    : null
            }).ToList();

            return Ok(result);
        }

        [HttpGet("doctors/{hospitalId:int}")]
        [AllowAnonymous]
        public async Task<IActionResult> GetDoctorsByHospital(int hospitalId)
        {
            DateOnly today = DateOnly.FromDateTime(DateTime.UtcNow);

            var doctors = await _context.StaffHospitalAssignments
                .AsNoTracking()
                .Where(a =>
                    a.HospitalID == hospitalId &&
                    a.Role != null &&
                    a.Role.ToLower() == "doctor" &&
                    (!a.StartDate.HasValue ||
                     a.StartDate.Value <= today) &&
                    (!a.EndDate.HasValue ||
                     a.EndDate.Value >= today) &&
                    a.Staff.ActiveStatus != null &&
                    a.Staff.ActiveStatus.ToLower() == "active")
                .Select(a => new
                {
                    staffId = a.StaffID,
                    fullName = a.Staff.FullName,
                    professionalRegistrationNo =
                        a.Staff.ProfessionalRegistrationNo,
                    contact = a.Staff.Contact
                })
                .Distinct()
                .ToListAsync();

            return Ok(doctors);
        }

        [HttpPost("book")]
        public async Task<IActionResult> BookAppointment(
            [FromBody] PatientAppointmentBookingRequest request)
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

            if (request.HospitalId <= 0 ||
                request.DoctorStaffId <= 0 ||
                !request.AppointmentDateTime.HasValue)
            {
                return BadRequest(new
                {
                    message =
                        "Hospital, doctor, and appointment date/time are required."
                });
            }

            DateTime appointmentTime =
                request.AppointmentDateTime.Value;

            if (appointmentTime <= DateTime.UtcNow)
            {
                return BadRequest(new
                {
                    message = "Appointment date/time must be in the future."
                });
            }

            bool validAssignment = await _context.StaffHospitalAssignments
                .AsNoTracking()
                .Where(a =>
                    a.HospitalID == request.HospitalId &&
                    a.StaffID == request.DoctorStaffId &&
                    a.Role != null &&
                    a.Role.ToLower() == "doctor")
                .AnyAsync(a =>
                    a.Staff.ActiveStatus != null &&
                    a.Staff.ActiveStatus.ToLower() == "active");

            if (!validAssignment)
            {
                return BadRequest(new
                {
                    message =
                        "The selected doctor is not active at this hospital."
                });
            }

            var appointment = new Models.Appointment
            {
                PatientID = patientId,
                HospitalID = request.HospitalId,
                DoctorStaffID = request.DoctorStaffId,
                AppointmentDateTime = appointmentTime,
                Status = "Pending"
            };

            _context.Appointments.Add(appointment);
            await _context.SaveChangesAsync();

            return Ok(new
            {
                message = "Appointment booked successfully.",
                appointment.AppointmentID,
                appointment.Status
            });
        }

        [HttpPut("{appointmentId:int}/cancel")]
        public async Task<IActionResult> CancelAppointment(int appointmentId)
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

            var appointment = await _context.Appointments
                .FirstOrDefaultAsync(a =>
                    a.AppointmentID == appointmentId &&
                    a.PatientID == patientId);

            if (appointment == null)
            {
                return NotFound(new
                {
                    message = "Appointment not found."
                });
            }

            if (appointment.Status != null &&
                (appointment.Status.Equals(
                    "Completed",
                    StringComparison.OrdinalIgnoreCase) ||
                 appointment.Status.Equals(
                    "Cancelled",
                    StringComparison.OrdinalIgnoreCase)))
            {
                return BadRequest(new
                {
                    message =
                        $"A {appointment.Status} appointment cannot be cancelled."
                });
            }

            appointment.Status = "Cancelled";
            await _context.SaveChangesAsync();

            return Ok(new
            {
                appointment.AppointmentID,
                appointment.Status
            });
        }
    }
}

public class PatientAppointmentBookingRequest
{
    public int HospitalId { get; set; }
    public int DoctorStaffId { get; set; }
    public DateTime? AppointmentDateTime { get; set; }
}
