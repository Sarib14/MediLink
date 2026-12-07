using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Appointment
{
    public int AppointmentID { get; set; }

    public int PatientID { get; set; }

    public int HospitalID { get; set; }

    public int DoctorStaffID { get; set; }

    public DateTime? AppointmentDateTime { get; set; }

    public string? Status { get; set; }

    public virtual Staff DoctorStaff { get; set; } = null!;

    public virtual EncounterAppointment? EncounterAppointment { get; set; }

    public virtual Hospital Hospital { get; set; } = null!;

    public virtual Patient Patient { get; set; } = null!;
}
