using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class EncounterAppointment
{
    public int EncounterID { get; set; }

    public int AppointmentID { get; set; }

    public virtual Appointment Appointment { get; set; } = null!;

    public virtual Encounter Encounter { get; set; } = null!;
}
