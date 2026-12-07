using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Patient
{
    public int PatientID { get; set; }

    public string? NationalMRNumber { get; set; }

    public string FullName { get; set; } = null!;

    public DateOnly? DateOfBirth { get; set; }

    public string? Contact { get; set; }

    public string? IdentityVerificationStatus { get; set; }

    public virtual ICollection<AccessAuthorization> AccessAuthorizations { get; set; } = new List<AccessAuthorization>();

    public virtual ICollection<Admission> Admissions { get; set; } = new List<Admission>();

    public virtual ICollection<Allergy> Allergies { get; set; } = new List<Allergy>();

    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();

    public virtual ICollection<Encounter> Encounters { get; set; } = new List<Encounter>();

    public virtual ICollection<PatientIdentifier> PatientIdentifiers { get; set; } = new List<PatientIdentifier>();

    public virtual ICollection<RecordAccessLog> RecordAccessLogs { get; set; } = new List<RecordAccessLog>();
}
