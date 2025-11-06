<#
.SYNOPSIS
    Script لاكتشاف Windows Servers وإرسال بياناتها للنظام

.DESCRIPTION
    يقوم بجمع معلومات الخوادم من Active Directory أو قائمة محددة
    ثم يرسل البيانات إلى Server Inventory API

.PARAMETER ApiUrl
    عنوان API (Default: http://localhost:5000/api/v1)

.PARAMETER ComputerNames
    قائمة أسماء الخوادم (optional)

.PARAMETER UseActiveDirectory
    استخدام Active Directory لاكتشاف الخوادم

.PARAMETER SearchBase
    OU للبحث في Active Directory

.EXAMPLE
    .\Discover-WindowsServers.ps1 -UseActiveDirectory

.EXAMPLE
    .\Discover-WindowsServers.ps1 -ComputerNames "SERVER01","SERVER02"

.NOTES
    Author: Server Inventory System
    Version: 1.0
#>

param(
    [string]$ApiUrl = "http://localhost:5000/api/v1",
    [string[]]$ComputerNames,
    [switch]$UseActiveDirectory,
    [string]$SearchBase = ""
)

# ==================== Functions ====================

function Write-ColorOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

function Get-ServersFromAD {
    Write-ColorOutput "🔍 Discovering servers from Active Directory..." "Cyan"
    
    try {
        $filter = "(&(objectClass=computer)(operatingSystem=*Server*))"
        $searcher = New-Object System.DirectoryServices.DirectorySearcher
        $searcher.Filter = $filter
        
        if ($SearchBase) {
            $searcher.SearchRoot = New-Object System.DirectoryServices.DirectoryEntry("LDAP://$SearchBase")
        }
        
        $searcher.PropertiesToLoad.AddRange(@("name", "dNSHostName", "operatingSystem", "lastLogonTimestamp"))
        $results = $searcher.FindAll()
        
        $servers = @()
        foreach ($result in $results) {
            $servers += $result.Properties["dNSHostName"][0]
        }
        
        Write-ColorOutput "✅ Found $($servers.Count) servers in AD" "Green"
        return $servers
    }
    catch {
        Write-ColorOutput "❌ Error discovering from AD: $_" "Red"
        return @()
    }
}

function Get-ServerInfo {
    param([string]$ComputerName)
    
    Write-ColorOutput "  📊 Collecting data from $ComputerName..." "Yellow"
    
    try {
        # Test connectivity
        if (-not (Test-Connection -ComputerName $ComputerName -Count 1 -Quiet)) {
            Write-ColorOutput "  ❌ $ComputerName is not reachable" "Red"
            return $null
        }
        
        # Get System Info
        $os = Get-WmiObject -Class Win32_OperatingSystem -ComputerName $ComputerName -ErrorAction Stop
        $cs = Get-WmiObject -Class Win32_ComputerSystem -ComputerName $ComputerName -ErrorAction Stop
        $cpu = Get-WmiObject -Class Win32_Processor -ComputerName $ComputerName -ErrorAction Stop | Select-Object -First 1
        $disks = Get-WmiObject -Class Win32_LogicalDisk -ComputerName $ComputerName -Filter "DriveType=3" -ErrorAction Stop
        $network = Get-WmiObject -Class Win32_NetworkAdapterConfiguration -ComputerName $ComputerName -Filter "IPEnabled=True" -ErrorAction Stop
        
        # Calculate total disk space
        $totalDiskGB = ($disks | Measure-Object -Property Size -Sum).Sum / 1GB
        
        # Get first active network adapter
        $firstNic = $network | Select-Object -First 1
        
        # Build server object
        $serverData = @{
            hostname = $cs.Name
            fqdn = "$($cs.Name).$($cs.Domain)"
            serverType = 0  # Physical (0) or Virtual (1)
            environment = 3  # Production (default)
            status = 0  # Active
            hardware = @{
                manufacturer = $cs.Manufacturer
                model = $cs.Model
                cpuModel = $cpu.Name
                cpuCores = $cpu.NumberOfCores
                cpuThreads = $cpu.NumberOfLogicalProcessors
                ramGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
                totalDiskGB = [math]::Round($totalDiskGB, 2)
            }
            operatingSystem = @{
                name = $os.Caption
                version = $os.Version
                buildNumber = $os.BuildNumber
                architecture = $os.OSArchitecture
                installDate = $os.ConvertToDateTime($os.InstallDate)
                lastBootTime = $os.ConvertToDateTime($os.LastBootUpTime)
            }
            networkInterfaces = @(
                @{
                    name = $firstNic.Description
                    ipAddress = $firstNic.IPAddress[0]
                    macAddress = $firstNic.MACAddress
                    subnetMask = $firstNic.IPSubnet[0]
                    defaultGateway = if ($firstNic.DefaultIPGateway) { $firstNic.DefaultIPGateway[0] } else { "" }
                }
            )
        }
        
        Write-ColorOutput "  ✅ Data collected successfully" "Green"
        return $serverData
    }
    catch {
        Write-ColorOutput "  ❌ Error collecting data: $_" "Red"
        return $null
    }
}

function Send-ToApi {
    param($ServerData)
    
    try {
        $json = $ServerData | ConvertTo-Json -Depth 10
        $response = Invoke-RestMethod -Uri "$ApiUrl/servers" -Method POST -Body $json -ContentType "application/json"
        Write-ColorOutput "  ✅ Sent to API successfully (ID: $($response.id))" "Green"
        return $true
    }
    catch {
        Write-ColorOutput "  ❌ Error sending to API: $_" "Red"
        return $false
    }
}

# ==================== Main Script ====================

Write-ColorOutput "" "Cyan"
Write-ColorOutput "╔════════════════════════════════════════════╗" "Cyan"
Write-ColorOutput "║   Server Discovery & Inventory Script    ║" "Cyan"
Write-ColorOutput "╚════════════════════════════════════════════╝" "Cyan"
Write-ColorOutput "" "Cyan"

# Get list of servers
$servers = @()

if ($UseActiveDirectory) {
    $servers = Get-ServersFromAD
}
elseif ($ComputerNames) {
    $servers = $ComputerNames
}
else {
    Write-ColorOutput "❌ Please specify either -UseActiveDirectory or -ComputerNames" "Red"
    exit 1
}

if ($servers.Count -eq 0) {
    Write-ColorOutput "❌ No servers found!" "Red"
    exit 1
}

Write-ColorOutput "" "Cyan"
Write-ColorOutput "📋 Processing $($servers.Count) servers..." "Cyan"
Write-ColorOutput "" "Cyan"

# Process each server
$successCount = 0
$failCount = 0

foreach ($server in $servers) {
    $serverData = Get-ServerInfo -ComputerName $server
    
    if ($serverData) {
        $result = Send-ToApi -ServerData $serverData
        if ($result) {
            $successCount++
        } else {
            $failCount++
        }
    } else {
        $failCount++
    }
    
    Write-Host ""  # Blank line between servers
}

# Summary
Write-ColorOutput "" "Cyan"
Write-ColorOutput "╔════════════════════════════════════════════╗" "Cyan"
Write-ColorOutput "║              Summary Report               ║" "Cyan"
Write-ColorOutput "╠════════════════════════════════════════════╣" "Cyan"
Write-ColorOutput "║  Total Servers: $($servers.Count.ToString().PadLeft(27)) ║" "Cyan"
Write-ColorOutput "║  Success: $($successCount.ToString().PadLeft(33)) ║" "Green"
Write-ColorOutput "║  Failed: $($failCount.ToString().PadLeft(34)) ║" $(if ($failCount -gt 0) { "Red" } else { "Cyan" })
Write-ColorOutput "╚════════════════════════════════════════════╝" "Cyan"
Write-ColorOutput "" "Cyan"

# Exit code
exit $(if ($failCount -eq 0) { 0 } else { 1 })
