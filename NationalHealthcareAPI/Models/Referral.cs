using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Referral
{
    public int ReferralID { get; set; }

    public int EncounterID { get; set; }

    public int ToHospitalID { get; set; }

    public DateOnly? ReferralDate { get; set; }

    public string? Status { get; set; }

    public virtual Encounter Encounter { get; set; } = null!;

    public virtual Hospital ToHospital { get; set; } = null!;
}
