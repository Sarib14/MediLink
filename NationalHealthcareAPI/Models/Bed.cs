using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Bed
{
    public int BedID { get; set; }

    public int WardID { get; set; }

    public string? BedNumber { get; set; }

    public string? BedStatus { get; set; }

    public virtual ICollection<BedAssignment> BedAssignments { get; set; } = new List<BedAssignment>();

    public virtual Ward Ward { get; set; } = null!;
}
