using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class StaffHospitalAssignment
{
    public int AssignmentID { get; set; }

    public int StaffID { get; set; }

    public int HospitalID { get; set; }

    public string? Role { get; set; }

    public DateOnly? StartDate { get; set; }

    public DateOnly? EndDate { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual Staff Staff { get; set; } = null!;
}
