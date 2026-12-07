using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Admission
{
    public int AdmissionID { get; set; }

    public int PatientID { get; set; }

    public int HospitalID { get; set; }

    public DateTime? AdmissionDateTime { get; set; }

    public DateTime? DischargeDateTime { get; set; }

    public string? Status { get; set; }

    public virtual ICollection<BedAssignment> BedAssignments { get; set; } = new List<BedAssignment>();

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual Patient Patient { get; set; } = null!;
}
