using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class HospitalCredential
{
    public int CredentialID { get; set; }

    public int HospitalID { get; set; }

    public int RegulatorID { get; set; }

    public string? CredentialType { get; set; }

    public string? CredentialNumber { get; set; }

    public string? CredentialStatus { get; set; }

    public DateOnly? IssueDate { get; set; }

    public DateOnly? ExpiryDate { get; set; }

    public string? Scope { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual RegulatoryAuthority Regulator { get; set; } = null!;
}
