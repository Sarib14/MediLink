using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

using NationalHealthcareAPI.Data;
using NationalHealthcareAPI.Models;

namespace NationalHealthcareAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin")]
public class AdminManagementController : ControllerBase
{
    private readonly NHCPKContext _context;

    public AdminManagementController(NHCPKContext context)
    {
        _context = context;
    }

    [HttpGet("hospitals")]
    public async Task<IActionResult> GetHospitals()
    {
        var hospitals = await _context.Hospitals
            .AsNoTracking()
            .OrderBy(h => h.Name)
            .Select(h => new
            {
                h.HospitalID,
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

    [HttpGet("staff")]
    public async Task<IActionResult> GetStaff()
    {
        var staff = await _context.Staff
            .AsNoTracking()
            .OrderBy(s => s.FullName)
            .Select(s => new
            {
                s.StaffID,
                s.FullName,
                s.ProfessionalRegistrationNo,
                s.Contact,
                s.ActiveStatus,
                Assignments = s.StaffHospitalAssignments.Select(a => new
                {
                    a.AssignmentID,
                    a.HospitalID,
                    HospitalName = a.Hospital.Name,
                    a.Role,
                    a.StartDate,
                    a.EndDate
                }).ToList()
            })
            .ToListAsync();

        return Ok(staff);
    }

    [HttpGet("accreditation")]
    public async Task<IActionResult> GetAccreditation()
    {
        var records = await _context.AccreditationRecords
            .AsNoTracking()
            .Include(r => r.Hospital)
            .OrderBy(r => r.Hospital.Name)
            .Select(r => new
            {
                r.AccreditationID,
                r.HospitalID,
                HospitalName = r.Hospital.Name,
                r.AccreditationBody,
                r.Standard,
                r.AccreditationLevel,
                r.AccreditationStatus,
                r.IssueDate,
                r.ExpiryDate
            })
            .ToListAsync();

        return Ok(records);
    }

    [HttpGet("appointments")]
    public async Task<IActionResult> GetAppointments()
    {
        var appointments = await _context.Appointments
            .AsNoTracking()
            .Include(a => a.Patient)
            .Include(a => a.DoctorStaff)
            .Include(a => a.Hospital)
            .OrderByDescending(a => a.AppointmentDateTime)
            .Select(a => new
            {
                a.AppointmentID,
                a.PatientID,
                PatientName = a.Patient.FullName,
                DoctorName = a.DoctorStaff.FullName,
                a.HospitalID,
                HospitalName = a.Hospital.Name,
                a.AppointmentDateTime,
                a.Status
            })
            .ToListAsync();

        return Ok(appointments);
    }

    [HttpGet("reports/summary")]
    public async Task<IActionResult> GetReportSummary()
    {
        var summary = new
        {
            HospitalCount = await _context.Hospitals.CountAsync(),
            PatientCount = await _context.Patients.CountAsync(),
            StaffCount = await _context.Staff.CountAsync(),
            ActiveStaffCount = await _context.Staff.CountAsync(
                staff => staff.ActiveStatus != null &&
                    staff.ActiveStatus.ToLower() == "active"),
            AppointmentCount = await _context.Appointments.CountAsync(),
            CompletedAppointmentCount = await _context.Appointments.CountAsync(
                appointment => appointment.Status != null &&
                    appointment.Status.ToLower() == "completed")
        };

        return Ok(summary);
    }

    [HttpGet("patients")]
    public async Task<IActionResult> GetPatients(
        [FromQuery] string? search)
    {
        var query = _context.Patients.AsNoTracking();
        var patients = await query
            .Where(p =>
                string.IsNullOrWhiteSpace(search) ||
                p.FullName.Contains(search!) ||
                (p.NationalMRNumber != null && p.NationalMRNumber.Contains(search!)) ||
                (p.Contact != null && p.Contact.Contains(search!)))
            .OrderBy(p => p.FullName)
            .Select(p => new
            {
                p.PatientID,
                p.FullName,
                p.NationalMRNumber,
                p.DateOfBirth,
                p.Contact,
                p.IdentityVerificationStatus
            })
            .Take(500)
            .ToListAsync();

        return Ok(patients);
    }

    [HttpPost("patients")]
    public async Task<IActionResult> CreatePatient(
        [FromBody] AdminPatientRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.FullName))
        {
            return BadRequest(new
            {
                message = "Patient full name is required."
            });
        }

        if (!string.IsNullOrWhiteSpace(request.NationalMRNumber))
        {
            bool exists = await _context.Patients
                .AsNoTracking()
                .AnyAsync(p => p.NationalMRNumber == request.NationalMRNumber.Trim());

            if (exists)
            {
                return Conflict(new
                {
                    message = "A patient with this medical record number already exists."
                });
            }
        }

        var patient = new Models.Patient
        {
            FullName = request.FullName.Trim(),
            NationalMRNumber = string.IsNullOrWhiteSpace(request.NationalMRNumber)
                ? null
                : request.NationalMRNumber.Trim(),
            DateOfBirth = request.DateOfBirth,
            Contact = string.IsNullOrWhiteSpace(request.Contact)
                ? null
                : request.Contact.Trim(),
            IdentityVerificationStatus = string.IsNullOrWhiteSpace(
                    request.IdentityVerificationStatus)
                ? "Pending"
                : request.IdentityVerificationStatus.Trim()
        };

        _context.Patients.Add(patient);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Patient created successfully.",
            patient.PatientID
        });
    }

    [HttpPut("patients/{patientId:int}")]
    public async Task<IActionResult> UpdatePatient(
        int patientId,
        [FromBody] AdminPatientRequest request)
    {
        var patient = await _context.Patients
            .FirstOrDefaultAsync(p => p.PatientID == patientId);

        if (patient == null)
        {
            return NotFound(new
            {
                message = "Patient not found."
            });
        }

        if (request.FullName != null)
        {
            if (string.IsNullOrWhiteSpace(request.FullName))
            {
                return BadRequest(new
                {
                    message = "Patient full name cannot be empty."
                });
            }

            patient.FullName = request.FullName.Trim();
        }

        if (request.Contact != null)
        {
            patient.Contact = string.IsNullOrWhiteSpace(request.Contact)
                ? null
                : request.Contact.Trim();
        }

        if (request.IdentityVerificationStatus != null)
        {
            patient.IdentityVerificationStatus =
                string.IsNullOrWhiteSpace(request.IdentityVerificationStatus)
                    ? null
                    : request.IdentityVerificationStatus.Trim();
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Patient updated successfully.",
            patient.PatientID
        });
    }

    [HttpPost("hospitals")]
    public async Task<IActionResult> CreateHospital(
        [FromBody] AdminHospitalRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest(new
            {
                message = "Hospital name is required."
            });
        }

        var hospital = new Hospital
        {
            Name = request.Name.Trim(),
            FacilityType = request.FacilityType?.Trim(),
            CareLevel = request.CareLevel?.Trim(),
            Ownership = request.Ownership?.Trim(),
            Address = request.Address?.Trim(),
            District = request.District?.Trim(),
            ProvinceRegion = request.ProvinceRegion?.Trim()
        };

        _context.Hospitals.Add(hospital);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Hospital created successfully.",
            hospital.HospitalID
        });
    }

    [HttpPut("hospitals/{hospitalId:int}")]
    public async Task<IActionResult> UpdateHospital(
        int hospitalId,
        [FromBody] AdminHospitalRequest request)
    {
        var hospital = await _context.Hospitals
            .FirstOrDefaultAsync(h => h.HospitalID == hospitalId);

        if (hospital == null)
        {
            return NotFound(new
            {
                message = "Hospital not found."
            });
        }

        if (request.Name != null)
        {
            if (string.IsNullOrWhiteSpace(request.Name))
            {
                return BadRequest(new
                {
                    message = "Hospital name is required."
                });
            }

            hospital.Name = request.Name.Trim();
        }

        if (request.FacilityType != null)
        {
            hospital.FacilityType = string.IsNullOrWhiteSpace(request.FacilityType)
                ? null
                : request.FacilityType.Trim();
        }

        if (request.CareLevel != null)
        {
            hospital.CareLevel = string.IsNullOrWhiteSpace(request.CareLevel)
                ? null
                : request.CareLevel.Trim();
        }

        if (request.Ownership != null)
        {
            hospital.Ownership = string.IsNullOrWhiteSpace(request.Ownership)
                ? null
                : request.Ownership.Trim();
        }

        if (request.Address != null)
        {
            hospital.Address = string.IsNullOrWhiteSpace(request.Address)
                ? null
                : request.Address.Trim();
        }

        if (request.District != null)
        {
            hospital.District = string.IsNullOrWhiteSpace(request.District)
                ? null
                : request.District.Trim();
        }

        if (request.ProvinceRegion != null)
        {
            hospital.ProvinceRegion = string.IsNullOrWhiteSpace(request.ProvinceRegion)
                ? null
                : request.ProvinceRegion.Trim();
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Hospital updated successfully.",
            hospital.HospitalID
        });
    }

    [HttpDelete("hospitals/{hospitalId:int}")]
    public async Task<IActionResult> DeleteHospital(int hospitalId)
    {
        var hospital = await _context.Hospitals
            .Include(h => h.Appointments)
            .Include(h => h.Encounters)
            .Include(h => h.Admissions)
            .Include(h => h.StaffHospitalAssignments)
            .Include(h => h.AccreditationRecords)
            .Include(h => h.HospitalCredentials)
            .Include(h => h.Referrals)
            .FirstOrDefaultAsync(h => h.HospitalID == hospitalId);

        if (hospital == null)
        {
            return NotFound(new
            {
                message = "Hospital not found."
            });
        }

        bool hasDependentRecords =
            hospital.Appointments.Any() ||
            hospital.Encounters.Any() ||
            hospital.Admissions.Any() ||
            hospital.StaffHospitalAssignments.Any() ||
            hospital.AccreditationRecords.Any() ||
            hospital.HospitalCredentials.Any() ||
            hospital.Referrals.Any();

        if (hasDependentRecords)
        {
            return Conflict(new
            {
                message = "Hospital cannot be deleted because dependent records exist."
            });
        }

        _context.Hospitals.Remove(hospital);
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Hospital deleted successfully."
        });
    }

    [HttpPost("staff")]
    public async Task<IActionResult> CreateStaff(
        [FromBody] AdminStaffRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.FullName))
        {
            return BadRequest(new
            {
                message = "Staff full name is required."
            });
        }

        bool hasRole = !string.IsNullOrWhiteSpace(request.Role);
        if (request.HospitalId.HasValue != hasRole)
        {
            return BadRequest(new
            {
                message = "Hospital and role must be provided together."
            });
        }

        if ((request.Role?.Equals(
                "Physician",
                StringComparison.OrdinalIgnoreCase) == true ||
             request.Role?.Equals(
                "Admin",
                StringComparison.OrdinalIgnoreCase) == true ||
             request.Role?.Equals(
                "Administrator",
                StringComparison.OrdinalIgnoreCase) == true) &&
            string.IsNullOrWhiteSpace(request.ProfessionalRegistrationNo))
        {
            return BadRequest(new
            {
                message =
                    "Professional registration number is required for this role."
            });
        }

        if (request.HospitalId.HasValue)
        {
            bool hospitalExists = await _context.Hospitals
                .AsNoTracking()
                .AnyAsync(h => h.HospitalID == request.HospitalId.Value);

            if (!hospitalExists)
            {
                return BadRequest(new
                {
                    message = "Selected hospital is invalid."
                });
            }
        }

        var staff = new Staff
        {
            FullName = request.FullName.Trim(),
            ProfessionalRegistrationNo =
                request.ProfessionalRegistrationNo?.Trim(),
            Contact = request.Contact?.Trim(),
            ActiveStatus = "Active"
        };

        _context.Staff.Add(staff);
        await _context.SaveChangesAsync();

        if (request.HospitalId is int hospitalId &&
            request.Role is { } role)
        {
            _context.StaffHospitalAssignments.Add(
                new StaffHospitalAssignment
                {
                    StaffID = staff.StaffID,
                    HospitalID = hospitalId,
                    Role = role.Trim(),
                    StartDate = DateOnly.FromDateTime(
                        DateTime.UtcNow)
                });

            await _context.SaveChangesAsync();
        }

        return Ok(new
        {
            message = "Staff created successfully.",
            staff.StaffID
        });
    }

    [HttpPut("staff/{staffId:int}")]
    public async Task<IActionResult> UpdateStaff(
        int staffId,
        [FromBody] AdminStaffUpdateRequest request)
    {
        var staff = await _context.Staff
            .FirstOrDefaultAsync(s => s.StaffID == staffId);

        if (staff == null)
        {
            return NotFound(new
            {
                message = "Staff member not found."
            });
        }

        if (request.FullName != null)
        {
            if (string.IsNullOrWhiteSpace(request.FullName))
            {
                return BadRequest(new
                {
                    message = "Staff full name is required."
                });
            }

            staff.FullName = request.FullName.Trim();
        }

        if (request.ProfessionalRegistrationNo != null)
        {
            staff.ProfessionalRegistrationNo =
                string.IsNullOrWhiteSpace(request.ProfessionalRegistrationNo)
                    ? null
                    : request.ProfessionalRegistrationNo.Trim();
        }

        if (request.Contact != null)
        {
            staff.Contact = string.IsNullOrWhiteSpace(request.Contact)
                ? null
                : request.Contact.Trim();
        }

        if (request.ActiveStatus != null)
        {
            staff.ActiveStatus = request.ActiveStatus.Trim();
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Staff updated successfully.",
            staff.StaffID
        });
    }

    [HttpDelete("staff/{staffId:int}")]
    public async Task<IActionResult> DeactivateStaff(int staffId)
    {
        var staff = await _context.Staff
            .FirstOrDefaultAsync(s => s.StaffID == staffId);

        if (staff == null)
        {
            return NotFound(new
            {
                message = "Staff member not found."
            });
        }

        staff.ActiveStatus = "Inactive";
        await _context.SaveChangesAsync();

        return Ok(new
        {
            message = "Staff member deactivated successfully.",
            staff.StaffID
        });
    }
}

public class AdminHospitalRequest
{
    public string? Name { get; set; }
    public string? FacilityType { get; set; }
    public string? CareLevel { get; set; }
    public string? Ownership { get; set; }
    public string? Address { get; set; }
    public string? District { get; set; }
    public string? ProvinceRegion { get; set; }
}

public class AdminStaffRequest
{
    public string? FullName { get; set; }
    public string? ProfessionalRegistrationNo { get; set; }
    public string? Contact { get; set; }
    public int? HospitalId { get; set; }
    public string? Role { get; set; }
}

public class AdminStaffUpdateRequest
{
    public string? FullName { get; set; }
    public string? ProfessionalRegistrationNo { get; set; }
    public string? Contact { get; set; }
    public string? ActiveStatus { get; set; }
}

public class AdminPatientRequest
{
    public string? FullName { get; set; }
    public string? NationalMRNumber { get; set; }
    public DateOnly? DateOfBirth { get; set; }
    public string? Contact { get; set; }
    public string? IdentityVerificationStatus { get; set; }
}
