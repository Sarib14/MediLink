using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Allergy
{
    public int AllergyID { get; set; }

    public int PatientID { get; set; }

    public string? Substance { get; set; }

    public string? Reaction { get; set; }

    public string? Severity { get; set; }

    public string? Status { get; set; }

    public DateOnly? RecordedDate { get; set; }

    public virtual Patient Patient { get; set; } = null!;
}
