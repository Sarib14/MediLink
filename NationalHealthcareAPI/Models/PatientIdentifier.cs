using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class PatientIdentifier
{
    public int IdentifierID { get; set; }

    public int PatientID { get; set; }

    public string? IdentifierType { get; set; }

    public string? ProtectedIdentifier { get; set; }

    public string? Issuer { get; set; }

    public string? VerificationStatus { get; set; }

    public virtual Patient Patient { get; set; } = null!;
}
