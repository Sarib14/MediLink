using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class Ward
{
    public int WardID { get; set; }

    public int HospitalID { get; set; }

    public string? WardName { get; set; }

    public string? WardType { get; set; }

    public virtual ICollection<Bed> Beds { get; set; } = new List<Bed>();

    public virtual Hospital Hospital { get; set; } = null!;
}
