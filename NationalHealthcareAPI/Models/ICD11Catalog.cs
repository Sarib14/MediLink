using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class ICD11Catalog
{
    public int ICD11CodeID { get; set; }

    public string ICD11Identifier { get; set; } = null!;

    public string ICD11Title { get; set; } = null!;

    public string ICD11Release { get; set; } = null!;

    public virtual ICollection<Diagnosis> Diagnoses { get; set; } = new List<Diagnosis>();
}
