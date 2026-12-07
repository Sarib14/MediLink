using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class LabResult
{
    public int ResultID { get; set; }

    public int LabOrderID { get; set; }

    public string? ResultValue { get; set; }

    public string? Units { get; set; }

    public string? ReferenceRange { get; set; }

    public string? ResultStatus { get; set; }

    public DateTime? ResultDateTime { get; set; }

    public virtual LabOrder LabOrder { get; set; } = null!;
}
