using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class BedAssignment
{
    public int BedAssignmentID { get; set; }

    public int AdmissionID { get; set; }

    public int BedID { get; set; }

    public DateTime? StartDateTime { get; set; }

    public DateTime? EndDateTime { get; set; }

    public virtual Admission Admission { get; set; } = null!;

    public virtual Bed Bed { get; set; } = null!;
}
