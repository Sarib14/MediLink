using System;
using System.Collections.Generic;

namespace NationalHealthcareAPI.Models;

public partial class LabTestCatalog
{
    public int TestID { get; set; }

    public string TestName { get; set; } = null!;

    public string? SpecimenType { get; set; }

    public string? Description { get; set; }

    public virtual ICollection<LabOrder> LabOrders { get; set; } = new List<LabOrder>();
}
