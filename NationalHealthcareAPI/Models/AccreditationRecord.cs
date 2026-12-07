using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class AccreditationRecord
{
    public int AccreditationID { get; set; }

    public int HospitalID { get; set; }

    public string? AccreditationBody { get; set; }

    public string? Standard { get; set; }

    public string? AccreditationLevel { get; set; }

    public string? AccreditationStatus { get; set; }

    public DateOnly? IssueDate { get; set; }

    public DateOnly? ExpiryDate { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;
}
