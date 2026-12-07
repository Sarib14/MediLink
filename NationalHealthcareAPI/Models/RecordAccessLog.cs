using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class RecordAccessLog
{
    public int AccessLogID { get; set; }

    public int PatientID { get; set; }

    public int UserStaffID { get; set; }

    public int HospitalID { get; set; }

    public DateTime? AccessTime { get; set; }

    public string? Purpose { get; set; }

    public string? Action { get; set; }

    public string? Outcome { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual Patient Patient { get; set; } = null!;

    public virtual Staff UserStaff { get; set; } = null!;
}
