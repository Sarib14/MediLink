using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Hospital
{
    public int HospitalID { get; set; }

    public int? RegulatorID { get; set; }

    public string Name { get; set; } = null!;

    public string? FacilityType { get; set; }

    public string? CareLevel { get; set; }

    public string? Ownership { get; set; }

    public string? Address { get; set; }

    public string? District { get; set; }

    public string? ProvinceRegion { get; set; }

    public virtual ICollection<AccreditationRecord> AccreditationRecords { get; set; } = new List<AccreditationRecord>();

    public virtual ICollection<Admission> Admissions { get; set; } = new List<Admission>();

    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();

    public virtual ICollection<Encounter> Encounters { get; set; } = new List<Encounter>();

    public virtual ICollection<HospitalCredential> HospitalCredentials { get; set; } = new List<HospitalCredential>();

    public virtual ICollection<RecordAccessLog> RecordAccessLogs { get; set; } = new List<RecordAccessLog>();

    public virtual ICollection<Referral> Referrals { get; set; } = new List<Referral>();

    public virtual RegulatoryAuthority? Regulator { get; set; }

    public virtual ICollection<StaffHospitalAssignment> StaffHospitalAssignments { get; set; } = new List<StaffHospitalAssignment>();

    public virtual ICollection<Ward> Wards { get; set; } = new List<Ward>();
}
