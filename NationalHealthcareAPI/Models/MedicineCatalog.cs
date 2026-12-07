using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class MedicineCatalog
{
    public string MedicineID { get; set; } = null!;

    public string MedicineName { get; set; } = null!;

    public virtual ICollection<PrescriptionItem> PrescriptionItems { get; set; } = new List<PrescriptionItem>();
}
