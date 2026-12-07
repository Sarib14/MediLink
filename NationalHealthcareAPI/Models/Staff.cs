using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Staff
{
    public int StaffID { get; set; }

    public string FullName { get; set; } = null!;

    public string? ProfessionalRegistrationNo { get; set; }

    public string? Contact { get; set; }

    public string? ActiveStatus { get; set; }

    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();

    public virtual ICollection<Diagnosis> Diagnoses { get; set; } = new List<Diagnosis>();

    public virtual ICollection<Encounter> Encounters { get; set; } = new List<Encounter>();

    public virtual ICollection<LabOrder> LabOrders { get; set; } = new List<LabOrder>();

    public virtual ICollection<Prescription> Prescriptions { get; set; } = new List<Prescription>();

    public virtual ICollection<RecordAccessLog> RecordAccessLogs { get; set; } = new List<RecordAccessLog>();

    public virtual ICollection<StaffHospitalAssignment> StaffHospitalAssignments { get; set; } = new List<StaffHospitalAssignment>();
}
