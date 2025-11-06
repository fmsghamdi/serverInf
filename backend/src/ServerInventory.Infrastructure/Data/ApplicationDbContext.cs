using Microsoft.EntityFrameworkCore;
using ServerInventory.Domain.Entities;

namespace ServerInventory.Infrastructure.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : base(options)
    {
    }

    public DbSet<Server> Servers => Set<Server>();
    public DbSet<Owner> Owners => Set<Owner>();
    public DbSet<Location> Locations => Set<Location>();
    public DbSet<Hardware> Hardware => Set<Hardware>();
    public DbSet<Domain.Entities.OperatingSystem> OperatingSystems => Set<Domain.Entities.OperatingSystem>();
    public DbSet<NetworkInterface> NetworkInterfaces => Set<NetworkInterface>();
    public DbSet<StorageDevice> StorageDevices => Set<StorageDevice>();
    public DbSet<EDRStatus> EDRStatuses => Set<EDRStatus>();
    public DbSet<ActiveDirectoryInfo> ActiveDirectoryInfos => Set<ActiveDirectoryInfo>();
    public DbSet<Tag> Tags => Set<Tag>();
    public DbSet<ServerTag> ServerTags => Set<ServerTag>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Server configuration
        modelBuilder.Entity<Server>(entity =>
        {
            entity.ToTable("Servers");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Hostname).IsRequired().HasMaxLength(255);
            entity.HasIndex(e => e.Hostname);
            
            entity.HasOne(e => e.Owner)
                .WithMany(o => o.Servers)
                .HasForeignKey(e => e.OwnerId)
                .OnDelete(DeleteBehavior.SetNull);
            
            entity.HasOne(e => e.Location)
                .WithMany(l => l.Servers)
                .HasForeignKey(e => e.LocationId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // Owner configuration
        modelBuilder.Entity<Owner>(entity =>
        {
            entity.ToTable("Owners");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Name).IsRequired().HasMaxLength(255);
            entity.Property(e => e.Email).IsRequired().HasMaxLength(255);
            entity.HasIndex(e => e.Email).IsUnique();
        });

        // Location configuration
        modelBuilder.Entity<Location>(entity =>
        {
            entity.ToTable("Locations");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Name).IsRequired().HasMaxLength(255);
        });

        // Hardware configuration - Apply detailed configuration
        modelBuilder.ApplyConfiguration(new Configurations.HardwareConfiguration());

        // OperatingSystem configuration
        modelBuilder.Entity<Domain.Entities.OperatingSystem>(entity =>
        {
            entity.ToTable("OperatingSystems");
            entity.HasKey(e => e.Id);
        });

        // StorageDevice configuration - Apply detailed configuration
        modelBuilder.ApplyConfiguration(new Configurations.StorageDeviceConfiguration());

        // NetworkInterface configuration
        modelBuilder.Entity<NetworkInterface>(entity =>
        {
            entity.ToTable("NetworkInterfaces");
            entity.HasKey(e => e.Id);
            entity.HasOne(e => e.Server)
                .WithMany(s => s.NetworkInterfaces)
                .HasForeignKey(e => e.ServerId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // EDRStatus configuration
        modelBuilder.Entity<EDRStatus>(entity =>
        {
            entity.ToTable("EDRStatuses");
            entity.HasKey(e => e.Id);
            entity.HasOne(e => e.Server)
                .WithOne(s => s.EDRStatus)
                .HasForeignKey<EDRStatus>(e => e.ServerId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // Tag configuration
        modelBuilder.Entity<Tag>(entity =>
        {
            entity.ToTable("Tags");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Name).IsRequired().HasMaxLength(100);
            entity.HasIndex(e => e.Name).IsUnique();
        });

        // ServerTag (many-to-many) configuration
        modelBuilder.Entity<ServerTag>(entity =>
        {
            entity.ToTable("ServerTags");
            entity.HasKey(e => e.Id);
            
            entity.HasOne(e => e.Server)
                .WithMany(s => s.ServerTags)
                .HasForeignKey(e => e.ServerId)
                .OnDelete(DeleteBehavior.Cascade);
            
            entity.HasOne(e => e.Tag)
                .WithMany(t => t.ServerTags)
                .HasForeignKey(e => e.TagId)
                .OnDelete(DeleteBehavior.Cascade);
            
            entity.HasIndex(e => new { e.ServerId, e.TagId }).IsUnique();
        });
    }
}
