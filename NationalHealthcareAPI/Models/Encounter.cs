using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Encounter
{
    public int EncounterID { get; set; }

    public int PatientID { get; set; }

    public int HospitalID { get; set; }

    public int ResponsibleStaffID { get; set; }

    public string? EncounterType { get; set; }

    public DateTime? StartDateTime { get; set; }

    public DateTime? EndDateTime { get; set; }

    public virtual ICollection<Diagnosis> Diagnoses { get; set; } = new List<Diagnosis>();

    public virtual EncounterAppointment? EncounterAppointment { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual ICollection<LabOrder> LabOrders { get; set; } = new List<LabOrder>();

    public virtual Patient Patient { get; set; } = null!;

    public virtual ICollection<Prescription> Prescriptions { get; set; } = new List<Prescription>();

    public virtual ICollection<Referral> Referrals { get; set; } = new List<Referral>();

    public virtual Staff ResponsibleStaff { get; set; } = null!;
}
