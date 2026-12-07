using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class LabOrder
{
    public int LabOrderID { get; set; }

    public int EncounterID { get; set; }

    public int TestID { get; set; }

    public int? OrderedByStaffID { get; set; }

    public DateTime? OrderDateTime { get; set; }

    public string? Status { get; set; }

    public virtual Encounter Encounter { get; set; } = null!;

    public virtual ICollection<LabResult> LabResults { get; set; } = new List<LabResult>();

    public virtual Staff? OrderedByStaff { get; set; }

    public virtual LabTestCatalog Test { get; set; } = null!;
}