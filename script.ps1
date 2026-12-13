#Requires -RunAsAdministrator

$ErrorActionPreference = 'SilentlyContinue'
$Host.UI.RawUI.WindowTitle = "IWBY ACTIVATED SERVICES"

function Show-Banner {
    Clear-Host
    Write-Host ""
    Write-Host "  ================================================================" -ForegroundColor Magenta
    Write-Host "                     IWBY ACTIVATED SERVICES                      " -ForegroundColor White
    Write-Host "               SYSTEM SERVICE & DRIVER RESTORATION                " -ForegroundColor Gray
    Write-Host "  ================================================================" -ForegroundColor Magenta
    Write-Host ""
}

$Services = @(
    @{ Name = 'DPS';        Label = 'Diagnostic Policy Service';                Type = 'Service' }
    @{ Name = 'Diagtrack';  Label = 'Connected User Experiences and Telemetry'; Type = 'Service' }
    @{ Name = 'AppInfo';    Label = 'Application Information';                  Type = 'Service' }
    @{ Name = 'Dusmsvc';    Label = 'Data Usage';                               Type = 'Service' }
    @{ Name = 'WSearch';    Label = 'Windows Search';                           Type = 'Service' }
    @{ Name = 'BAM';        Label = 'Background Activity Moderator Driver';     Type = 'Driver'  }
    @{ Name = 'SysMain';    Label = 'SysMain (Superfetch)';                     Type = 'Service' }
    @{ Name = 'PcaSvc';     Label = 'Program Compatibility Assistant Service';  Type = 'Service' }
    @{ Name = 'EventLog';   Label = 'Windows Event Log';                        Type = 'Service' }
    @{ Name = 'Schedule';   Label = 'Task Scheduler';                           Type = 'Service' }
    @{ Name = 'DcomLaunch'; Label = 'DCOM Server Process Launcher';             Type = 'Service' }
)

Show-Banner
Write-Host "  [ INITIALIZING SERVICES ]" -ForegroundColor Magenta
Write-Host "  ----------------------------------------------------------------" -ForegroundColor Gray

foreach ($Svc in $Services) {
    $PaddedName = $Svc.Name.PadRight(12)

    if ($Svc.Type -eq 'Driver') {
        sc.exe config $Svc.Name start= auto | Out-Null
        sc.exe start $Svc.Name | Out-Null
        $Query = sc.exe query $Svc.Name | Out-String

        if ($Query -match "RUNNING") {
            Write-Host "  [ OK ] " -ForegroundColor Magenta -NoNewline
            Write-Host "$PaddedName - $($Svc.Label)" -ForegroundColor White
        } else {
            Write-Host "  [FAIL] " -ForegroundColor Red -NoNewline
            Write-Host "$PaddedName - $($Svc.Label)" -ForegroundColor Gray
        }
        continue
    }

    $Current = Get-Service -Name $Svc.Name -ErrorAction SilentlyContinue
    if ($null -ne $Current -and $Current.Status -eq 'Running') {
        Set-Service -Name $Svc.Name -StartupType Automatic -ErrorAction SilentlyContinue
        Write-Host "  [ OK ] " -ForegroundColor Magenta -NoNewline
        Write-Host "$PaddedName - $($Svc.Label)" -ForegroundColor White
        continue
    }

    try {
        Set-Service -Name $Svc.Name -StartupType Automatic -ErrorAction Stop
        Start-Service -Name $Svc.Name -ErrorAction Stop
        Write-Host "  [ OK ] " -ForegroundColor Magenta -NoNewline
        Write-Host "$PaddedName - $($Svc.Label)" -ForegroundColor White
    } catch {
        Write-Host "  [FAIL] " -ForegroundColor Red -NoNewline
        Write-Host "$PaddedName - $($Svc.Label)" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "  [ FINAL STATUS REPORT ]" -ForegroundColor Magenta
Write-Host "  ----------------------------------------------------------------" -ForegroundColor Gray

$Pending = @()

foreach ($Svc in $Services) {
    $PaddedName = $Svc.Name.PadRight(12)

    if ($Svc.Type -eq 'Driver') {
        $Query = sc.exe query $Svc.Name | Out-String
        if ($Query -match "RUNNING") {
            Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
            Write-Host "RUNNING" -ForegroundColor Magenta
        } elseif ($Query -match "1060") {
            Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
            Write-Host "NOT FOUND" -ForegroundColor DarkGray
            $Pending += $Svc.Name
        } else {
            Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
            Write-Host "STOPPED" -ForegroundColor Yellow
            $Pending += $Svc.Name
        }
        continue
    }

    $StatusObj = Get-Service -Name $Svc.Name -ErrorAction SilentlyContinue
    if ($null -eq $StatusObj) {
        Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
        Write-Host "NOT FOUND" -ForegroundColor DarkGray
        $Pending += $Svc.Name
        continue
    }

    if ($StatusObj.Status -eq 'Running') {
        Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
        Write-Host "RUNNING" -ForegroundColor Magenta
    } else {
        Write-Host "  $PaddedName : " -ForegroundColor Gray -NoNewline
        Write-Host "$($StatusObj.Status.ToString().ToUpper())" -ForegroundColor Yellow
        $Pending += $Svc.Name
    }
}

Write-Host ""
Write-Host "  ================================================================" -ForegroundColor Magenta

if ($Pending.Count -gt 0) {
    Write-Host "  [!] INACTIVE SERVICES: $($Pending -join ', ')" -ForegroundColor Yellow
    Write-Host "      A system restart may be required to apply all changes." -ForegroundColor Gray
} else {
    Write-Host "  [+] ALL SERVICES ARE RUNNING PROPERLY." -ForegroundColor Magenta
}

Write-Host "  ================================================================" -ForegroundColor Magenta
Write-Host ""

$Choice = Read-Host "  Do you want to restart your PC now? [Y/N]"
if ($Choice -match '^[Yy]$') {
    Write-Host ""
    Write-Host "  Restarting system in 5 seconds..." -ForegroundColor Magenta
    shutdown /r /t 5
} else {
    Write-Host ""
    Write-Host "  Restart skipped. Exiting..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
}