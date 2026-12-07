using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Prescription
{
    public int PrescriptionID { get; set; }

    public int EncounterID { get; set; }

    public int? PrescriberStaffID { get; set; }

    public DateOnly? PrescribedDate { get; set; }

    public string? Status { get; set; }

    public virtual Encounter Encounter { get; set; } = null!;

    public virtual Staff? PrescriberStaff { get; set; }

    public virtual ICollection<PrescriptionItem> PrescriptionItems { get; set; } = new List<PrescriptionItem>();
}
