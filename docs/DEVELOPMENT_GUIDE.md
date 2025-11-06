# Development Guide
## Server Inventory Management System

**تاريخ آخر تحديث:** 28 أكتوبر 2025  
**الإصدار:** 1.0

---

## 📊 حالة التطوير الحالية

### ✅ ما تم إنجازه

#### 1. التوثيق الكامل (100% Complete)
- ✅ Architecture Documentation
- ✅ Database Schema (35+ tables)
- ✅ API Documentation (50+ endpoints)
- ✅ MVP Development Plan (12 weeks)
- ✅ Docker Configuration
- ✅ Project Summary

#### 2. Domain Layer (90% Complete)
```
backend/src/ServerInventory.Domain/
├── Enums/ ✅
│   ├── ServerType.cs
│   ├── ServerEnvironment.cs
│   └── ServerStatus.cs
├── Entities/ ✅
│   ├── BaseEntity.cs
│   ├── Server.cs
│   ├── Owner.cs
│   ├── Location.cs
│   ├── Hardware.cs
│   ├── OperatingSystem.cs
│   ├── NetworkInterface.cs
│   ├── StorageDevice.cs
│   ├── EDRStatus.cs
│   ├── ActiveDirectoryInfo.cs
│   ├── Tag.cs
│   └── ServerTag.cs
└── Interfaces/ ✅
    ├── IRepository.cs
    └── IServerRepository.cs
```

**Files Created:** 18 files  
**Status:** Core domain models complete

### ⏳ ما يجب إكماله

#### 1. Domain Layer (10% Remaining)
- [ ] IOwnerRepository.cs
- [ ] ILocationRepository.cs
- [ ] IUnitOfWork.cs
- [ ] Domain Events
- [ ] Value Objects (if needed)
- [ ] ServerInventory.Domain.csproj

#### 2. Application Layer (0% Complete)
- [ ] Commands (CreateServer, UpdateServer, DeleteServer, etc.)
- [ ] Queries (GetServerById, GetAllServers, etc.)
- [ ] Command/Query Handlers (MediatR)
- [ ] Validators (FluentValidation)
- [ ] DTOs
- [ ] AutoMapper Profiles
- [ ] Application Services
- [ ] ServerInventory.Application.csproj

#### 3. Infrastructure Layer (0% Complete)
- [ ] DbContext (ApplicationDbContext)
- [ ] Entity Configurations (Fluent API)
- [ ] Repository Implementations
- [ ] Unit of Work Implementation
- [ ] Migrations
- [ ] External Service Clients (AD, EDR, CMDB)
- [ ] Discovery Services (WMI, SSH, SNMP)
- [ ] Caching Service
- [ ] Background Jobs Setup
- [ ] ServerInventory.Infrastructure.csproj

#### 4. API Layer (0% Complete)
- [ ] Controllers (ServersController, OwnersController, etc.)
- [ ] Middleware (Error Handling, Logging, etc.)
- [ ] Authentication/Authorization Setup
- [ ] Swagger Configuration
- [ ] API Versioning
- [ ] Rate Limiting
- [ ] CORS Configuration
- [ ] Health Checks
- [ ] ServerInventory.API.csproj
- [ ] Program.cs
- [ ] appsettings.json

#### 5. Shared Layer (0% Complete)
- [ ] Common DTOs
- [ ] Constants
- [ ] Extensions
- [ ] Helpers
- [ ] ServerInventory.Shared.csproj

#### 6. Frontend (0% Complete)
- [ ] Next.js 14 Setup
- [ ] TypeScript Configuration
- [ ] Tailwind CSS Setup
- [ ] Shadcn/UI Components
- [ ] API Client
- [ ] Pages (Dashboard, Servers, etc.)
- [ ] Components (Tables, Forms, etc.)
- [ ] State Management
- [ ] Authentication Flow

#### 7. Testing (0% Complete)
- [ ] Unit Tests
- [ ] Integration Tests
- [ ] E2E Tests

---

## 🚀 خطوات التطوير التالية

### Phase 1: إكمال Domain Layer (1-2 أيام)

#### Step 1: إنشاء .csproj للـ Domain
```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
```

#### Step 2: إضافة Repository Interfaces الإضافية
- `IOwnerRepository.cs`
- `ILocationRepository.cs`
- `IUnitOfWork.cs`

### Phase 2: Application Layer (3-5 أيام)

#### Step 1: إنشاء Project
```bash
cd backend/src
dotnet new classlib -n ServerInventory.Application
```

#### Step 2: إضافة NuGet Packages
```bash
dotnet add package MediatR
dotnet add package FluentValidation
dotnet add package AutoMapper
```

#### Step 3: إنشاء CQRS Structure
```
Application/
├── Commands/
│   └── Servers/
│       ├── CreateServerCommand.cs
│       ├── CreateServerCommandHandler.cs
│       ├── CreateServerCommandValidator.cs
│       ├── UpdateServerCommand.cs
│       └── ...
├── Queries/
│   └── Servers/
│       ├── GetServerByIdQuery.cs
│       ├── GetServerByIdQueryHandler.cs
│       ├── GetAllServersQuery.cs
│       └── ...
├── DTOs/
│   ├── ServerDto.cs
│   ├── OwnerDto.cs
│   └── ...
└── Mappings/
    └── MappingProfile.cs
```

#### مثال: CreateServerCommand
```csharp
public record CreateServerCommand : IRequest<ServerDto>
{
    public string Hostname { get; init; } = string.Empty;
    public ServerType ServerType { get; init; }
    public ServerEnvironment Environment { get; init; }
    public Guid? OwnerId { get; init; }
    // ... more properties
}

public class CreateServerCommandHandler : IRequestHandler<CreateServerCommand, ServerDto>
{
    private readonly IUnitOfWork _unitOfWork;
    private readonly IMapper _mapper;
    
    public CreateServerCommandHandler(IUnitOfWork unitOfWork, IMapper mapper)
    {
        _unitOfWork = unitOfWork;
        _mapper = mapper;
    }
    
    public async Task<ServerDto> Handle(CreateServerCommand request, CancellationToken cancellationToken)
    {
        var server = _mapper.Map<Server>(request);
        await _unitOfWork.Servers.AddAsync(server, cancellationToken);
        await _unitOfWork.SaveChangesAsync(cancellationToken);
        return _mapper.Map<ServerDto>(server);
    }
}
```

### Phase 3: Infrastructure Layer (5-7 أيام)

#### Step 1: إنشاء Project
```bash
dotnet new classlib -n ServerInventory.Infrastructure
```

#### Step 2: إضافة Packages
```bash
dotnet add package Microsoft.EntityFrameworkCore
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Microsoft.EntityFrameworkCore.Design
```

#### Step 3: إنشاء DbContext
```csharp
public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) 
        : base(options) { }
    
    public DbSet<Server> Servers => Set<Server>();
    public DbSet<Owner> Owners => Set<Owner>();
    public DbSet<Location> Locations => Set<Location>();
    // ... more DbSets
    
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.ApplyConfigurationsFromAssembly(Assembly.GetExecutingAssembly());
        base.OnModelCreating(modelBuilder);
    }
}
```

#### Step 4: Entity Configurations
```csharp
public class ServerConfiguration : IEntityTypeConfiguration<Server>
{
    public void Configure(EntityTypeBuilder<Server> builder)
    {
        builder.ToTable("Servers");
        
        builder.HasKey(s => s.Id);
        
        builder.Property(s => s.Hostname)
            .IsRequired()
            .HasMaxLength(255);
            
        builder.HasIndex(s => s.Hostname)
            .IsUnique();
            
        builder.HasOne(s => s.Owner)
            .WithMany(o => o.Servers)
            .HasForeignKey(s => s.OwnerId)
            .OnDelete(DeleteBehavior.SetNull);
            
        // ... more configurations
    }
}
```

#### Step 5: Repository Implementation
```csharp
public class ServerRepository : Repository<Server>, IServerRepository
{
    public ServerRepository(ApplicationDbContext context) : base(context) { }
    
    public async Task<Server?> GetByHostnameAsync(string hostname, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .FirstOrDefaultAsync(s => s.Hostname == hostname, cancellationToken);
    }
    
    public async Task<Server?> GetByIdWithDetailsAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await _context.Servers
            .Include(s => s.Owner)
            .Include(s => s.Location)
            .Include(s => s.Hardware)
            .Include(s => s.OperatingSystem)
            .Include(s => s.NetworkInterfaces)
            .Include(s => s.EDRStatus)
            .FirstOrDefaultAsync(s => s.Id == id, cancellationToken);
    }
    
    // ... implement other methods
}
```

### Phase 4: API Layer (3-5 أيام)

#### Step 1: إنشاء Web API Project
```bash
dotnet new webapi -n ServerInventory.API
```

#### Step 2: إضافة Project References
```bash
dotnet add reference ../ServerInventory.Application
dotnet add reference ../ServerInventory.Infrastructure
```

#### Step 3: Program.cs Setup
```csharp
var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Database
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

// MediatR
builder.Services.AddMediatR(cfg => 
    cfg.RegisterServicesFromAssembly(typeof(CreateServerCommand).Assembly));

// AutoMapper
builder.Services.AddAutoMapper(typeof(MappingProfile));

// Repositories
builder.Services.AddScoped<IServerRepository, ServerRepository>();
builder.Services.AddScoped<IUnitOfWork, UnitOfWork>();

// Authentication
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options => { /* ... */ });

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

#### Step 4: Controllers
```csharp
[ApiController]
[Route("api/v1/[controller]")]
public class ServersController : ControllerBase
{
    private readonly IMediator _mediator;
    
    public ServersController(IMediator mediator)
    {
        _mediator = mediator;
    }
    
    [HttpGet]
    public async Task<ActionResult<IEnumerable<ServerDto>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50)
    {
        var query = new GetAllServersQuery { Page = page, PageSize = pageSize };
        var result = await _mediator.Send(query);
        return Ok(result);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<ServerDto>> GetById(Guid id)
    {
        var query = new GetServerByIdQuery { Id = id };
        var result = await _mediator.Send(query);
        return result != null ? Ok(result) : NotFound();
    }
    
    [HttpPost]
    public async Task<ActionResult<ServerDto>> Create(CreateServerCommand command)
    {
        var result = await _mediator.Send(command);
        return CreatedAtAction(nameof(GetById), new { id = result.Id }, result);
    }
    
    [HttpPut("{id}")]
    public async Task<ActionResult> Update(Guid id, UpdateServerCommand command)
    {
        if (id != command.Id) return BadRequest();
        await _mediator.Send(command);
        return NoContent();
    }
    
    [HttpDelete("{id}")]
    public async Task<ActionResult> Delete(Guid id)
    {
        await _mediator.Send(new DeleteServerCommand { Id = id });
        return NoContent();
    }
}
```

### Phase 5: Frontend (7-10 أيام)

#### Step 1: Create Next.js Project
```bash
cd frontend
npx create-next-app@latest . --typescript --tailwind --app --no-src-dir
```

#### Step 2: Install Dependencies
```bash
npm install @tanstack/react-query axios zustand
npm install @radix-ui/react-dialog @radix-ui/react-dropdown-menu
npm install recharts react-hook-form zod
npm install @hookform/resolvers
npx shadcn-ui@latest init
```

#### Step 3: Project Structure
```
frontend/
├── app/
│   ├── (auth)/
│   │   └── login/
│   ├── (dashboard)/
│   │   ├── layout.tsx
│   │   ├── page.tsx (Dashboard)
│   │   ├── servers/
│   │   ├── owners/
│   │   └── reports/
│   └── api/
├── components/
│   ├── ui/ (shadcn)
│   ├── layout/
│   ├── servers/
│   └── shared/
├── lib/
│   ├── api.ts
│   ├── auth.ts
│   └── utils.ts
└── types/
    └── index.ts
```

#### Step 4: API Client
```typescript
// lib/api.ts
import axios from 'axios';

const api = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const serversApi = {
  getAll: (params?: any) => api.get('/servers', { params }),
  getById: (id: string) => api.get(`/servers/${id}`),
  create: (data: any) => api.post('/servers', data),
  update: (id: string, data: any) => api.put(`/servers/${id}`, data),
  delete: (id: string) => api.delete(`/servers/${id}`),
};
```

---

## 📝 ملفات المشروع المطلوبة

### Backend Structure (كاملة)
```
backend/
├── ServerInventory.sln
├── src/
│   ├── ServerInventory.Domain/
│   │   ├── ServerInventory.Domain.csproj
│   │   ├── Entities/
│   │   ├── Enums/
│   │   ├── Interfaces/
│   │   └── ValueObjects/
│   ├── ServerInventory.Application/
│   │   ├── ServerInventory.Application.csproj
│   │   ├── Commands/
│   │   ├── Queries/
│   │   ├── DTOs/
│   │   ├── Validators/
│   │   ├── Mappings/
│   │   └── Services/
│   ├── ServerInventory.Infrastructure/
│   │   ├── ServerInventory.Infrastructure.csproj
│   │   ├── Data/
│   │   │   ├── ApplicationDbContext.cs
│   │   │   ├── Configurations/
│   │   │   └── Migrations/
│   │   ├── Repositories/
│   │   ├── Services/
│   │   └── ExternalServices/
│   ├── ServerInventory.API/
│   │   ├── ServerInventory.API.csproj
│   │   ├── Controllers/
│   │   ├── Middleware/
│   │   ├── Program.cs
│   │   └── appsettings.json
│   └── ServerInventory.Shared/
│       ├── ServerInventory.Shared.csproj
│       ├── Constants/
│       ├── Extensions/
│       └── Helpers/
└── tests/
    ├── ServerInventory.Domain.Tests/
    ├── ServerInventory.Application.Tests/
    └── ServerInventory.API.Tests/
```

---

## 🎯 ملخص سريع للبدء الفوري

### الخطوات الثلاث القادمة:

1. **إنشاء Solution و .csproj files**
   ```bash
   cd backend
   dotnet new sln -n ServerInventory
   cd src/ServerInventory.Domain
   dotnet new classlib
   cd ../..
   dotnet sln add src/ServerInventory.Domain
   ```

2. **إنشاء Application Layer**
   - أضف MediatR, FluentValidation, AutoMapper
   - أنشئ Commands/Queries structure
   - implement handlers

3. **إنشاء Infrastructure Layer**
   - أضف EF Core
   - أنشئ DbContext
   - implement Repositories
   - أضف Migrations

**الوقت المقدر لإكمال MVP: 8-10 أسابيع**

---

## 💡 نصائح مهمة

1. **ابدأ صغيراً**: ركز على Server CRUD أولاً
2. **اختبر بشكل مستمر**: اكتب Unit Tests مع كل feature
3. **استخدم Git بشكل فعال**: commit regularly
4. **اتبع المعايير**: Clean Code & SOLID Principles
5. **وثق التغييرات**: Update documentation as you go

---

**تم إعداده بواسطة:** فريق التطوير  
**آخر تحديث:** 28 أكتوبر 2025
