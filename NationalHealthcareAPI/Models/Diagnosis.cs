using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Diagnosis
{
    public int DiagnosisID { get; set; }

    public int EncounterID { get; set; }

    public string? PrimaryFlag { get; set; }

    public int? RecordedByStaffID { get; set; }

    public int ICD11CodeID { get; set; }

    public virtual Encounter Encounter { get; set; } = null!;

    public virtual ICD11Catalog ICD11Code { get; set; } = null!;

    public virtual Staff? RecordedByStaff { get; set; }
}
