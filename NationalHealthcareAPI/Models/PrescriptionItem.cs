using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class PrescriptionItem
{
    public int PrescriptionItemID { get; set; }

    public int PrescriptionID { get; set; }

    public string? MedicineID { get; set; }

    public string? Dose { get; set; }

    public string? Route { get; set; }

    public string? Frequency { get; set; }

    public string? Duration { get; set; }

    public virtual MedicineCatalog? Medicine { get; set; }

    public virtual Prescription Prescription { get; set; } = null!;
}
