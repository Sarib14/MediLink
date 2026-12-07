using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class RegulatoryAuthority
{
    public int RegulatorID { get; set; }

    public string Name { get; set; } = null!;

    public string Jurisdiction { get; set; } = null!;

    public string? AuthorityType { get; set; }

    public virtual ICollection<HospitalCredential> HospitalCredentials { get; set; } = new List<HospitalCredential>();

    public virtual ICollection<Hospital> Hospitals { get; set; } = new List<Hospital>();
}
