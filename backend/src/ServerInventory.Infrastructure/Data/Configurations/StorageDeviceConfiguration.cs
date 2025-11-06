using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using ServerInventory.Domain.Entities;

namespace ServerInventory.Infrastructure.Data.Configurations;

public class StorageDeviceConfiguration : IEntityTypeConfiguration<StorageDevice>
{
    public void Configure(EntityTypeBuilder<StorageDevice> builder)
    {
        builder.ToTable("StorageDevices");

        builder.HasKey(s => s.Id);

        builder.Property(s => s.Id)
            .ValueGeneratedOnAdd();

        builder.Property(s => s.DriveLetter)
            .HasMaxLength(10);

        builder.Property(s => s.DeviceName)
            .HasMaxLength(255);

        builder.Property(s => s.FileSystem)
            .HasMaxLength(50);

        builder.Property(s => s.TotalSizeGB)
            .HasPrecision(10, 2);

        builder.Property(s => s.UsedSizeGB)
            .HasPrecision(10, 2);

        builder.Property(s => s.FreeSpaceGB)
            .HasPrecision(10, 2);

        builder.Property(s => s.UsagePercent)
            .HasPrecision(5, 2);

        builder.Property(s => s.MountPoint)
            .HasMaxLength(500);

        builder.Property(s => s.VolumeLabel)
            .HasMaxLength(100);

        builder.Property(s => s.DriveType)
            .HasMaxLength(50);

        builder.Property(s => s.UpdatedAt)
            .IsRequired();

        // Relationship
        builder.HasOne<Server>()
            .WithMany()
            .HasForeignKey(s => s.ServerId)
            .OnDelete(DeleteBehavior.Cascade);

        // Index
        builder.HasIndex(s => s.ServerId);
    }
}
