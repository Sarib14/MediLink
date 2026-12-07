using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class AccessAuthorization
{
    public int AuthorizationID { get; set; }

    public int PatientID { get; set; }

    public string? AuthorizedPartyRole { get; set; }

    public string? Scope { get; set; }

    public DateOnly? StartDate { get; set; }

    public DateOnly? EndDate { get; set; }

    public string? Status { get; set; }

    public virtual Patient Patient { get; set; } = null!;
}
