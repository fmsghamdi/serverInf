using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServerInventory.Domain.Entities;

namespace ServerInventory.Infrastructure.Data.Configurations;

public class HardwareConfiguration : IEntityTypeConfiguration<Hardware>
{
    public void Configure(EntityTypeBuilder<Hardware> builder)
    {
        builder.ToTable("Hardware");

        builder.HasKey(h => h.Id);

        builder.Property(h => h.Id)
            .ValueGeneratedOnAdd();

        builder.Property(h => h.CPUModel)
            .HasMaxLength(255);

        builder.Property(h => h.CPUSpeed)
            .HasPrecision(10, 2);

        builder.Property(h => h.CPUUsagePercent)
            .HasPrecision(5, 2);

        builder.Property(h => h.RAMTotalGB)
            .HasPrecision(10, 2);

        builder.Property(h => h.RAMUsedGB)
            .HasPrecision(10, 2);

        builder.Property(h => h.BIOSVersion)
            .HasMaxLength(100);

        builder.Property(h => h.BIOSManufacturer)
            .HasMaxLength(100);

        builder.Property(h => h.UpdatedAt)
            .IsRequired();

        // Relationship - One Server has One Hardware
        builder.HasOne<Server>()
            .WithMany()
            .HasForeignKey(h => h.ServerId)
            .IsRequired()
            .OnDelete(DeleteBehavior.Cascade);

        // Index
        builder.HasIndex(h => h.ServerId);
    }
}
