using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using NationalHealthcareAPI.Models;

namespace NationalHealthcareAPI.Data;

public partial class NHCPKContext : DbContext
{
    public NHCPKContext(DbContextOptions<NHCPKContext> options)
        : base(options)
    {
    }

    public virtual DbSet<AccessAuthorization> AccessAuthorizations { get; set; }

    public virtual DbSet<AccreditationRecord> AccreditationRecords { get; set; }

    public virtual DbSet<Admission> Admissions { get; set; }

    public virtual DbSet<Allergy> Allergies { get; set; }

    public virtual DbSet<Appointment> Appointments { get; set; }

    public virtual DbSet<Bed> Beds { get; set; }

    public virtual DbSet<BedAssignment> BedAssignments { get; set; }

    public virtual DbSet<Diagnosis> Diagnoses { get; set; }

    public virtual DbSet<Encounter> Encounters { get; set; }

    public virtual DbSet<EncounterAppointment> EncounterAppointments { get; set; }

    public virtual DbSet<Hospital> Hospitals { get; set; }

    public virtual DbSet<HospitalCredential> HospitalCredentials { get; set; }

    public virtual DbSet<ICD11Catalog> ICD11Catalogs { get; set; }

    public virtual DbSet<LabOrder> LabOrders { get; set; }

    public virtual DbSet<LabResult> LabResults { get; set; }

    public virtual DbSet<LabTestCatalog> LabTestCatalogs { get; set; }

    public virtual DbSet<MedicineCatalog> MedicineCatalogs { get; set; }

    public virtual DbSet<Patient> Patients { get; set; }

    public virtual DbSet<PatientIdentifier> PatientIdentifiers { get; set; }

    public virtual DbSet<Prescription> Prescriptions { get; set; }

    public virtual DbSet<PrescriptionItem> PrescriptionItems { get; set; }

    public virtual DbSet<RecordAccessLog> RecordAccessLogs { get; set; }

    public virtual DbSet<Referral> Referrals { get; set; }

    public virtual DbSet<RegulatoryAuthority> RegulatoryAuthorities { get; set; }

    public virtual DbSet<Staff> Staff { get; set; }

    public virtual DbSet<StaffHospitalAssignment> StaffHospitalAssignments { get; set; }

    public virtual DbSet<Ward> Wards { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AccessAuthorization>(entity =>
        {
            entity.HasKey(e => e.AuthorizationID).HasName("PK__AccessAu__09019C37768D2063");

            entity.ToTable("AccessAuthorization");

            entity.Property(e => e.AuthorizedPartyRole)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Scope)
                .HasMaxLength(300)
                .IsUnicode(false);
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Patient).WithMany(p => p.AccessAuthorizations)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__AccessAut__Patie__339FAB6E");
        });

        modelBuilder.Entity<AccreditationRecord>(entity =>
        {
            entity.HasKey(e => e.AccreditationID).HasName("PK__Accredit__901ABFF3E7352EE2");

            entity.ToTable("AccreditationRecord");

            entity.Property(e => e.AccreditationBody)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.AccreditationLevel)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.AccreditationStatus)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.Standard)
                .HasMaxLength(150)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.AccreditationRecords)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Accredita__Hospi__66603565");
        });

        modelBuilder.Entity<Admission>(entity =>
        {
            entity.HasKey(e => e.AdmissionID).HasName("PK__Admissio__C97EEFA2C958097F");

            entity.ToTable("Admission");

            entity.Property(e => e.AdmissionDateTime).HasColumnType("datetime");
            entity.Property(e => e.DischargeDateTime).HasColumnType("datetime");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.Admissions)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Admission__Hospi__2CF2ADDF");

            entity.HasOne(d => d.Patient).WithMany(p => p.Admissions)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Admission__Patie__2BFE89A6");
        });

        modelBuilder.Entity<Allergy>(entity =>
        {
            entity.HasKey(e => e.AllergyID).HasName("PK__Allergy__A49EBE62DFA03304");

            entity.ToTable("Allergy");

            entity.Property(e => e.Reaction)
                .HasMaxLength(200)
                .IsUnicode(false);
            entity.Property(e => e.Severity)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.Substance)
                .HasMaxLength(100)
                .IsUnicode(false);

            entity.HasOne(d => d.Patient).WithMany(p => p.Allergies)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Allergy__Patient__0B91BA14");
        });

        modelBuilder.Entity<Appointment>(entity =>
        {
            entity.HasKey(e => e.AppointmentID).HasName("PK__Appointm__8ECDFCA2FADC4F90");

            entity.ToTable("Appointment");

            entity.Property(e => e.AppointmentDateTime).HasColumnType("datetime");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.DoctorStaff).WithMany(p => p.Appointments)
                .HasForeignKey(d => d.DoctorStaffID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Appointme__Docto__778AC167");

            entity.HasOne(d => d.Hospital).WithMany(p => p.Appointments)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Appointme__Hospi__76969D2E");

            entity.HasOne(d => d.Patient).WithMany(p => p.Appointments)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Appointme__Patie__75A278F5");
        });

        modelBuilder.Entity<Bed>(entity =>
        {
            entity.HasKey(e => e.BedID).HasName("PK__Bed__A8A71060C2A67C81");

            entity.ToTable("Bed");

            entity.HasIndex(e => new { e.WardID, e.BedNumber }, "UQ__Bed__9575A73ED73C50A3").IsUnique();

            entity.Property(e => e.BedNumber)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.BedStatus)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Ward).WithMany(p => p.Beds)
                .HasForeignKey(d => d.WardID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Bed__WardID__29221CFB");
        });

        modelBuilder.Entity<BedAssignment>(entity =>
        {
            entity.HasKey(e => e.BedAssignmentID).HasName("PK__BedAssig__A85EC3CECE839D1E");

            entity.ToTable("BedAssignment");

            entity.Property(e => e.EndDateTime).HasColumnType("datetime");
            entity.Property(e => e.StartDateTime).HasColumnType("datetime");

            entity.HasOne(d => d.Admission).WithMany(p => p.BedAssignments)
                .HasForeignKey(d => d.AdmissionID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__BedAssign__Admis__2FCF1A8A");

            entity.HasOne(d => d.Bed).WithMany(p => p.BedAssignments)
                .HasForeignKey(d => d.BedID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__BedAssign__BedID__30C33EC3");
        });

        modelBuilder.Entity<Diagnosis>(entity =>
        {
            entity.HasKey(e => e.DiagnosisID).HasName("PK__Diagnosi__0C54CB93DB685102");

            entity.ToTable("Diagnosis");

            entity.Property(e => e.PrimaryFlag)
                .HasMaxLength(10)
                .IsUnicode(false);

            entity.HasOne(d => d.Encounter).WithMany(p => p.Diagnoses)
                .HasForeignKey(d => d.EncounterID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Diagnosis__Encou__06CD04F7");

            entity.HasOne(d => d.ICD11Code).WithMany(p => p.Diagnoses)
                .HasForeignKey(d => d.ICD11CodeID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Diagnosis__ICD11__08B54D69");

            entity.HasOne(d => d.RecordedByStaff).WithMany(p => p.Diagnoses)
                .HasForeignKey(d => d.RecordedByStaffID)
                .HasConstraintName("FK__Diagnosis__Recor__07C12930");
        });

        modelBuilder.Entity<Encounter>(entity =>
        {
            entity.HasKey(e => e.EncounterID).HasName("PK__Encounte__4278DD168A22EA47");

            entity.ToTable("Encounter");

            entity.Property(e => e.EncounterType)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.EndDateTime).HasColumnType("datetime");
            entity.Property(e => e.StartDateTime).HasColumnType("datetime");

            entity.HasOne(d => d.Hospital).WithMany(p => p.Encounters)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Encounter__Hospi__7B5B524B");

            entity.HasOne(d => d.Patient).WithMany(p => p.Encounters)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Encounter__Patie__7A672E12");

            entity.HasOne(d => d.ResponsibleStaff).WithMany(p => p.Encounters)
                .HasForeignKey(d => d.ResponsibleStaffID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Encounter__Respo__7C4F7684");
        });

        modelBuilder.Entity<EncounterAppointment>(entity =>
        {
            entity.HasKey(e => e.EncounterID).HasName("PK__Encounte__4278DD16FEF7AD20");

            entity.ToTable("EncounterAppointment");

            entity.HasIndex(e => e.AppointmentID, "UQ__Encounte__8ECDFCA39144AC4E").IsUnique();

            entity.Property(e => e.EncounterID).ValueGeneratedNever();

            entity.HasOne(d => d.Appointment).WithOne(p => p.EncounterAppointment)
                .HasForeignKey<EncounterAppointment>(d => d.AppointmentID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Encounter__Appoi__01142BA1");

            entity.HasOne(d => d.Encounter).WithOne(p => p.EncounterAppointment)
                .HasForeignKey<EncounterAppointment>(d => d.EncounterID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Encounter__Encou__00200768");
        });

        modelBuilder.Entity<Hospital>(entity =>
        {
            entity.HasKey(e => e.HospitalID).HasName("PK__Hospital__38C2E58FF77198FF");

            entity.ToTable("Hospital");

            entity.Property(e => e.Address)
                .HasMaxLength(300)
                .IsUnicode(false);
            entity.Property(e => e.CareLevel)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.District)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.FacilityType)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Name)
                .HasMaxLength(200)
                .IsUnicode(false);
            entity.Property(e => e.Ownership)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.ProvinceRegion)
                .HasMaxLength(100)
                .IsUnicode(false);

            entity.HasOne(d => d.Regulator).WithMany(p => p.Hospitals)
                .HasForeignKey(d => d.RegulatorID)
                .HasConstraintName("FK__Hospital__Regula__5EBF139D");
        });

        modelBuilder.Entity<HospitalCredential>(entity =>
        {
            entity.HasKey(e => e.CredentialID).HasName("PK__Hospital__2C58F9EC8D0E6AB7");

            entity.ToTable("HospitalCredential");

            entity.HasIndex(e => e.CredentialNumber, "UQ__Hospital__73455C1B70E4A571").IsUnique();

            entity.Property(e => e.CredentialNumber)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.CredentialStatus)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.CredentialType)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Scope)
                .HasMaxLength(300)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.HospitalCredentials)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__HospitalC__Hospi__628FA481");

            entity.HasOne(d => d.Regulator).WithMany(p => p.HospitalCredentials)
                .HasForeignKey(d => d.RegulatorID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__HospitalC__Regul__6383C8BA");
        });

        modelBuilder.Entity<ICD11Catalog>(entity =>
        {
            entity.HasKey(e => e.ICD11CodeID).HasName("PK__ICD11Cat__9A86D9EF734A5FA6");

            entity.ToTable("ICD11Catalog");

            entity.HasIndex(e => new { e.ICD11Identifier, e.ICD11Release }, "UQ__ICD11Cat__9D0EDCBF14409912").IsUnique();

            entity.Property(e => e.ICD11Identifier)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.ICD11Release)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.ICD11Title)
                .HasMaxLength(150)
                .IsUnicode(false);
        });

        modelBuilder.Entity<LabOrder>(entity =>
        {
            entity.HasKey(e => e.LabOrderID).HasName("PK__LabOrder__9CBC009E22FD8689");

            entity.ToTable("LabOrder");

            entity.Property(e => e.OrderDateTime).HasColumnType("datetime");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Encounter).WithMany(p => p.LabOrders)
                .HasForeignKey(d => d.EncounterID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__LabOrder__Encoun__19DFD96B");

            entity.HasOne(d => d.OrderedByStaff).WithMany(p => p.LabOrders)
                .HasForeignKey(d => d.OrderedByStaffID)
                .HasConstraintName("FK__LabOrder__Ordere__1BC821DD");

            entity.HasOne(d => d.Test).WithMany(p => p.LabOrders)
                .HasForeignKey(d => d.TestID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__LabOrder__TestID__1AD3FDA4");
        });

        modelBuilder.Entity<LabResult>(entity =>
        {
            entity.HasKey(e => e.ResultID).HasName("PK__LabResul__97690228B76DD790");

            entity.ToTable("LabResult");

            entity.Property(e => e.ReferenceRange)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.ResultDateTime).HasColumnType("datetime");
            entity.Property(e => e.ResultStatus)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.ResultValue)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Units)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.LabOrder).WithMany(p => p.LabResults)
                .HasForeignKey(d => d.LabOrderID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__LabResult__LabOr__1EA48E88");
        });

        modelBuilder.Entity<LabTestCatalog>(entity =>
        {
            entity.HasKey(e => e.TestID).HasName("PK__LabTestC__8CC33100C4079905");

            entity.ToTable("LabTestCatalog");

            entity.Property(e => e.Description)
                .HasMaxLength(300)
                .IsUnicode(false);
            entity.Property(e => e.SpecimenType)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.TestName)
                .HasMaxLength(100)
                .IsUnicode(false);
        });

        modelBuilder.Entity<MedicineCatalog>(entity =>
        {
            entity.HasKey(e => e.MedicineID).HasName("PK__Medicine__4F2128F069D381E1");

            entity.ToTable("MedicineCatalog");

            entity.Property(e => e.MedicineID)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.MedicineName)
                .HasMaxLength(100)
                .IsUnicode(false);
        });

        modelBuilder.Entity<Patient>(entity =>
        {
            entity.HasKey(e => e.PatientID).HasName("PK__Patient__970EC3460A574683");

            entity.ToTable("Patient");

            entity.HasIndex(e => e.NationalMRNumber, "UQ__Patient__9FDF41045A25FE86").IsUnique();

            entity.Property(e => e.Contact)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.FullName)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.IdentityVerificationStatus)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.NationalMRNumber)
                .HasMaxLength(50)
                .IsUnicode(false);
        });

        modelBuilder.Entity<PatientIdentifier>(entity =>
        {
            entity.HasKey(e => e.IdentifierID).HasName("PK__PatientI__5EB5E79643779FA4");

            entity.ToTable("PatientIdentifier");

            entity.HasIndex(e => e.ProtectedIdentifier, "UQ__PatientI__3EBBD8B53B5DD0AD").IsUnique();

            entity.Property(e => e.IdentifierType)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.Issuer)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.ProtectedIdentifier)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.VerificationStatus)
                .HasMaxLength(50)
                .IsUnicode(false);

            entity.HasOne(d => d.Patient).WithMany(p => p.PatientIdentifiers)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__PatientId__Patie__6D0D32F4");
        });

        modelBuilder.Entity<Prescription>(entity =>
        {
            entity.HasKey(e => e.PrescriptionID).HasName("PK__Prescrip__40130812AF24303A");

            entity.ToTable("Prescription");

            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Encounter).WithMany(p => p.Prescriptions)
                .HasForeignKey(d => d.EncounterID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Prescript__Encou__0E6E26BF");

            entity.HasOne(d => d.PrescriberStaff).WithMany(p => p.Prescriptions)
                .HasForeignKey(d => d.PrescriberStaffID)
                .HasConstraintName("FK__Prescript__Presc__0F624AF8");
        });

        modelBuilder.Entity<PrescriptionItem>(entity =>
        {
            entity.HasKey(e => e.PrescriptionItemID).HasName("PK__Prescrip__1AADD9DA3B10694A");

            entity.ToTable("PrescriptionItem");

            entity.Property(e => e.Dose)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.Duration)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.Frequency)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.MedicineID)
                .HasMaxLength(50)
                .IsUnicode(false);
            entity.Property(e => e.Route)
                .HasMaxLength(50)
                .IsUnicode(false);

            entity.HasOne(d => d.Medicine).WithMany(p => p.PrescriptionItems)
                .HasForeignKey(d => d.MedicineID)
                .HasConstraintName("FK__Prescript__Medic__151B244E");

            entity.HasOne(d => d.Prescription).WithMany(p => p.PrescriptionItems)
                .HasForeignKey(d => d.PrescriptionID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Prescript__Presc__14270015");
        });

        modelBuilder.Entity<RecordAccessLog>(entity =>
        {
            entity.HasKey(e => e.AccessLogID).HasName("PK__RecordAc__9ABDB0FF5F5D2902");

            entity.ToTable("RecordAccessLog");

            entity.Property(e => e.AccessTime).HasColumnType("datetime");
            entity.Property(e => e.Action)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Outcome)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.Purpose)
                .HasMaxLength(200)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.RecordAccessLogs)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__RecordAcc__Hospi__3864608B");

            entity.HasOne(d => d.Patient).WithMany(p => p.RecordAccessLogs)
                .HasForeignKey(d => d.PatientID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__RecordAcc__Patie__367C1819");

            entity.HasOne(d => d.UserStaff).WithMany(p => p.RecordAccessLogs)
                .HasForeignKey(d => d.UserStaffID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__RecordAcc__UserS__37703C52");
        });

        modelBuilder.Entity<Referral>(entity =>
        {
            entity.HasKey(e => e.ReferralID).HasName("PK__Referral__A2C4A9467A0F3138");

            entity.ToTable("Referral");

            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false);

            entity.HasOne(d => d.Encounter).WithMany(p => p.Referrals)
                .HasForeignKey(d => d.EncounterID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Referral__Encoun__2180FB33");

            entity.HasOne(d => d.ToHospital).WithMany(p => p.Referrals)
                .HasForeignKey(d => d.ToHospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Referral__ToHosp__22751F6C");
        });

        modelBuilder.Entity<RegulatoryAuthority>(entity =>
        {
            entity.HasKey(e => e.RegulatorID).HasName("PK__Regulato__01FFE8326C44BB24");

            entity.ToTable("RegulatoryAuthority");

            entity.Property(e => e.AuthorityType)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Jurisdiction)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false);
        });

        modelBuilder.Entity<Staff>(entity =>
        {
            entity.HasKey(e => e.StaffID).HasName("PK__Staff__96D4AAF730BDB93C");

            entity.Property(e => e.ActiveStatus)
                .HasMaxLength(30)
                .IsUnicode(false);
            entity.Property(e => e.Contact)
                .HasMaxLength(20)
                .IsUnicode(false);
            entity.Property(e => e.FullName)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.ProfessionalRegistrationNo)
                .HasMaxLength(100)
                .IsUnicode(false);
        });

        modelBuilder.Entity<StaffHospitalAssignment>(entity =>
        {
            entity.HasKey(e => e.AssignmentID).HasName("PK__StaffHos__32499E57B8B0353D");

            entity.ToTable("StaffHospitalAssignment");

            entity.Property(e => e.Role)
                .HasMaxLength(50)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.StaffHospitalAssignments)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__StaffHosp__Hospi__72C60C4A");

            entity.HasOne(d => d.Staff).WithMany(p => p.StaffHospitalAssignments)
                .HasForeignKey(d => d.StaffID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__StaffHosp__Staff__71D1E811");
        });

        modelBuilder.Entity<Ward>(entity =>
        {
            entity.HasKey(e => e.WardID).HasName("PK__Ward__C6BD9BEA23D888B6");

            entity.ToTable("Ward");

            entity.Property(e => e.WardName)
                .HasMaxLength(100)
                .IsUnicode(false);
            entity.Property(e => e.WardType)
                .HasMaxLength(50)
                .IsUnicode(false);

            entity.HasOne(d => d.Hospital).WithMany(p => p.Wards)
                .HasForeignKey(d => d.HospitalID)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__Ward__HospitalID__25518C17");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
