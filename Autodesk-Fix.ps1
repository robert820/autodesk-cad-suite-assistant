# ==============================================================================
# Autodesk Environment, Antivirus & Firewall Fix Script (v1.0.0)
# Supports: AutoCAD, Revit, Inventor Pro, Maya, 3ds Max (2020 - Latest)
# Features:
#   - Supports `irm <URL> | iex` with automatic UAC elevation
#   - Non-C: / WOW64-safe dynamic system paths (%ProgramW6432%, %ProgramData%, etc.)
#   - Pre-Install / Post-Install mode with automatic Network Scan restoration
#   - Cleans old Firewall Block rules ONLY (never adds intrusive new Allow rules)
#   - Read-only environment health checks (C: space, %TEMP%, WebView2, AdskLicensing)
#   - Saves lightweight JSON backup before modifying services/IFEO/registry
#   - Pure ASCII English output to prevent PowerShell 5.1 encoding garbling
# ==============================================================================

$ErrorActionPreference = "Continue"

# ------------------------------------------------------------------------------
# 0. Auto-elevate to Administrator (Supports irm <URL> | iex)
# ------------------------------------------------------------------------------
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[!] Requesting Administrator privileges..." -ForegroundColor Yellow
    $tempScript = Join-Path $env:TEMP "Autodesk_Fix_$(Get-Random).ps1"
    if ($PSCommandPath -and (Test-Path $PSCommandPath)) {
        Copy-Item -Path $PSCommandPath -Destination $tempScript -Force
    } else {
        $MyInvocation.MyCommand.ScriptContents | Out-File -FilePath $tempScript -Encoding UTF8 -Force
    }
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$tempScript`" -IsTempElevated" -Verb RunAs
    exit
}

$IsTempElevated = ($args -contains "-IsTempElevated")

# Pause for a key only in a real console; skip when input is redirected (automation / pipes)
function Wait-AnyKey {
    if (-not [Console]::IsInputRedirected) {
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    }
}

Clear-Host
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Autodesk Environment & Antivirus Fix Tool (v1.0.0)       " -ForegroundColor Cyan
Write-Host " (AutoCAD / Revit / Inventor Pro / Maya / 3ds Max)        " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Please select execution mode:" -ForegroundColor White
Write-Host "  [1] Pre-Install  (Cleans blocks & IFEO, disables network scan temporarily)" -ForegroundColor Yellow
Write-Host "  [2] Post-Install (Cleans blocks, restores network scan & adds installed exes)" -ForegroundColor Green
Write-Host "  [3] Restore      (Reverts service/registry changes from latest local backup)" -ForegroundColor Gray
Write-Host ""

do {
    $mode = Read-Host "Enter 1, 2, or 3"
} while ($mode -notin @("1", "2", "3"))

# Dynamic system roots (Non-C: & WOW64-safe)
$Prog64     = if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles }
$Prog86     = if (${env:ProgramFiles(x86)}) { ${env:ProgramFiles(x86)} } else { $Prog64 }
$ProgData   = if ($env:ProgramData) { $env:ProgramData } elseif ($env:ALLUSERSPROFILE) { $env:ALLUSERSPROFILE } else { "$($env:SystemDrive)\ProgramData" }
$SysDrive   = if ($env:SystemDrive) { $env:SystemDrive } else { "C:" }
$BackupDir  = Join-Path $env:LOCALAPPDATA "deitech_AutodeskFix\backups"

# ------------------------------------------------------------------------------
# Mode 3: Restore from Backups (Oldest-to-Newest Merge & Archive)
# ------------------------------------------------------------------------------
if ($mode -eq "3") {
    Write-Host "`n[Restore] Looking for backups in $BackupDir..." -ForegroundColor Cyan
    if (-not (Test-Path $BackupDir)) {
        Write-Host "  -> No backup directory found." -ForegroundColor Yellow
    } else {
        $backups = @(Get-ChildItem -Path $BackupDir -Filter "backup_*.json" | Sort-Object LastWriteTime)
        if ($backups.Count -eq 0) {
            Write-Host "  -> No backup manifest found." -ForegroundColor Yellow
        } else {
            Write-Host "  -> Found $($backups.Count) backup(s); merging oldest-to-newest..." -ForegroundColor Gray
            $netScanVal = $null
            $netScanSet = $false
            $svcMap = @{}
            $commonAppDataSet = $false
            $commonAppDataVal = $null
            $ifeoMap = @{}

            foreach ($file in $backups) {
                $bk = Get-Content -Path $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
                if (-not $netScanSet -and ($null -ne $bk.DisableScanningNetworkFiles)) {
                    $netScanVal = [bool]$bk.DisableScanningNetworkFiles
                    $netScanSet = $true
                }
                if ($bk.Services) {
                    foreach ($svc in $bk.Services) {
                        if ($svc.Name -and -not $svcMap.ContainsKey($svc.Name)) {
                            $svcMap[$svc.Name] = $svc
                        }
                    }
                }
                if (-not $commonAppDataSet -and $bk.CommonAppDataExisted -and $bk.CommonAppDataValue) {
                    $commonAppDataVal = $bk.CommonAppDataValue
                    $commonAppDataSet = $true
                }
                if ($bk.RemovedIFEO) {
                    foreach ($item in $bk.RemovedIFEO) {
                        if ($item.Exe -and -not $ifeoMap.ContainsKey($item.Exe)) {
                            $ifeoMap[$item.Exe] = $item
                        }
                    }
                }
            }

            if ($netScanSet) {
                Set-MpPreference -DisableScanningNetworkFiles $netScanVal -ErrorAction SilentlyContinue
                Write-Host "  -> Restored DisableScanningNetworkFiles = $netScanVal" -ForegroundColor Gray
            }

            foreach ($svc in $svcMap.Values) {
                $startMode = switch ($svc.StartType) {
                    "Automatic" { "Automatic" }
                    "Manual"    { "Manual" }
                    "Disabled"  { "Disabled" }
                    default     { "Manual" }
                }
                Set-Service -Name $svc.Name -StartupType $startMode -ErrorAction SilentlyContinue
                if ($svc.Status -eq "Running") {
                    Start-Service -Name $svc.Name -ErrorAction SilentlyContinue
                }
                Write-Host "  -> Restored service $($svc.Name) (StartType=$startMode, Status=$($svc.Status))" -ForegroundColor Gray
            }

            if ($commonAppDataSet) {
                $ShellPath = "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\explorer\Shell Folders"
                if (Test-Path $ShellPath) {
                    Set-ItemProperty -Path $ShellPath -Name "Common AppData" -Value $commonAppDataVal -Type String -ErrorAction SilentlyContinue
                    Write-Host "  -> Restored Common AppData = $commonAppDataVal" -ForegroundColor Gray
                }
            }

            if ($ifeoMap.Count -gt 0) {
                $IFEOPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
                foreach ($item in $ifeoMap.Values) {
                    $subKey = Join-Path $IFEOPath $item.Exe
                    if (-not (Test-Path $subKey)) { New-Item -Path $subKey -Force | Out-Null }
                    New-ItemProperty -Path $subKey -Name "Debugger" -Value $item.Debugger -PropertyType String -Force | Out-Null
                    Write-Host "  -> Restored IFEO Debugger on $($item.Exe)" -ForegroundColor Gray
                }
            }

            $archiveDir = Join-Path $BackupDir ("restored_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
            New-Item -Path $archiveDir -ItemType Directory -Force | Out-Null
            foreach ($file in $backups) {
                Move-Item -Path $file.FullName -Destination (Join-Path $archiveDir $file.Name) -Force
            }
            Write-Host "  -> Archived $($backups.Count) backup(s) to $archiveDir" -ForegroundColor Gray
            Write-Host "`n  -> Restore completed." -ForegroundColor Green
        }
    }

    Write-Host "`nPress any key to exit..." -ForegroundColor Cyan
    Wait-AnyKey
    if ($IsTempElevated -and $PSCommandPath) { Remove-Item -Path $PSCommandPath -Force -ErrorAction SilentlyContinue }
    exit
}

# ------------------------------------------------------------------------------
# Create Pre-Change Backup Snapshot (Modes 1 & 2)
# ------------------------------------------------------------------------------
Write-Host "`n[0/5] Saving pre-change backup snapshot..." -ForegroundColor Cyan
New-Item -Path $BackupDir -ItemType Directory -Force | Out-Null

$netScanBefore = $null
try { $netScanBefore = (Get-MpPreference -ErrorAction SilentlyContinue).DisableScanningNetworkFiles } catch {}

$killerBackup = @()
Get-Service -Name "*Killer*" -ErrorAction SilentlyContinue | ForEach-Object {
    $killerBackup += [PSCustomObject]@{
        Name      = $_.Name
        Status    = $_.Status.ToString()
        StartType = $_.StartType.ToString()
    }
}

$ShellPath = "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\explorer\Shell Folders"
$commonAppDataExisted = $false
$commonAppDataBefore = $null
if (Test-Path $ShellPath) {
    $prop = Get-ItemProperty -Path $ShellPath -Name "Common AppData" -ErrorAction SilentlyContinue
    if ($null -ne $prop."Common AppData") {
        $commonAppDataExisted = $true
        $commonAppDataBefore = $prop."Common AppData"
    }
}

$removedIFEOBackup = @()
$removedFirewallBackup = @()

# ------------------------------------------------------------------------------
# 1. Microsoft Defender Exclusions & Network Scan Toggle
# ------------------------------------------------------------------------------
Write-Host "`n[1/5] Configuring Microsoft Defender Antivirus..." -ForegroundColor Green

$DefenderPaths = [System.Collections.Generic.List[string]]@(
    "$SysDrive\Autodesk",
    "$Prog64\Autodesk",
    "$Prog64\Common Files\Autodesk Shared",
    "$Prog86\Autodesk",
    "$Prog86\Common Files\Autodesk",
    "$Prog86\Common Files\Autodesk Shared",
    "$ProgData\Autodesk",
    "$ProgData\Autodesk\ApplicationPlugins",
    "$ProgData\Flexnet",
    "$SysDrive\temp\AutoDeskViewer"
)

$UsersRoot = "$SysDrive\Users"
if (Test-Path $UsersRoot) {
    Get-ChildItem $UsersRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notin @("Public", "Default", "Default User", "All Users") } |
        ForEach-Object {
            $DefenderPaths.Add("$($_.FullName)\AppData\Roaming\Autodesk")
            $DefenderPaths.Add("$($_.FullName)\AppData\Local\Autodesk")
            $DefenderPaths.Add("$($_.FullName)\Documents\Acade")
        }
}

$DefenderExtensions = @(
    "3ds","ac$","apj","atc","bak","ctb","cui","cuix","dcl","dst","dwf","dwg",
    "dwl","dwl2","dwt","fbx","ipt","iam","idw","ipn","ipj","lin","ma","mat",
    "max","mb","mns","mnu","pat","pgp","rfa","rft","rte","rvt","rws","dat",
    "slog","shp","shx","stb","sv$","xml","mms","grs","sqlite","wdp","ldb",
    "mdb","mui","aux","chm","xls","json","dyn"
)

# Covers both AdSSO (2020-2023) and Identity Manager (2024+)
$DefenderProcesses = [System.Collections.Generic.List[string]]@(
    "$Prog86\Common Files\Autodesk Shared\AdskLicensing\Current\AdskLicensingAgent\AdskLicensingAgent.exe",
    "$Prog86\Common Files\Autodesk Shared\AdskLicensing\Current\AdskLicensingService\AdskLicensingService.exe",
    "$Prog86\Common Files\Autodesk Shared\AdskLicensing\Current\helper\AdskLicensingInstHelper.exe",
    "$Prog64\Common Files\Macrovision Shared\FlexNet Publisher\FNPLicensingService64.exe",
    "$Prog64\Autodesk\Autodesk AdSSO\AdSSO.exe",
    "$Prog64\Autodesk\AdskIdentityManager\Current\AdskIdentityManager.exe",
    "$Prog64\Autodesk\AdskIdentityManager\AdskIdentityManager.exe",
    "$Prog64\Autodesk\AdODIS\V1\Installer.exe"
)

$DynamicScanDirs = @(
    "$Prog64\Autodesk",
    "$Prog64\Common Files\Autodesk Shared\AdLM"
) | Where-Object { Test-Path $_ }

$DynamicExeNames = @(
    "LMU.exe",
    "acad.exe",
    "revit.exe",
    "Inventor.exe",
    "InventorView.exe",
    "TaskScheduler.exe",
    "maya.exe",
    "mayabatch.exe",
    "3dsmax.exe",
    "3dsmaxbatch.exe"
)

$FoundInstalledExes = @()
if ($DynamicScanDirs.Count -gt 0) {
    $FoundInstalledExes = Get-ChildItem -Path $DynamicScanDirs -Recurse -Filter "*.exe" -ErrorAction SilentlyContinue |
        Where-Object { $DynamicExeNames -contains $_.Name }
    foreach ($file in $FoundInstalledExes) {
        $DefenderProcesses.Add($file.FullName)
    }
}

# Autodesk Access components of the ODIS engine (AdskAccess*.exe), scanned by full path
$AccessRoot = "$Prog64\Autodesk\AdODIS\V1"
if (Test-Path $AccessRoot) {
    Get-ChildItem -Path $AccessRoot -Recurse -Filter "AdskAccess*.exe" -ErrorAction SilentlyContinue |
        ForEach-Object { $DefenderProcesses.Add($_.FullName) }
}

try {
    Add-MpPreference -ExclusionPath ($DefenderPaths | Select-Object -Unique) -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionExtension $DefenderExtensions -ErrorAction SilentlyContinue
    Add-MpPreference -ExclusionProcess ($DefenderProcesses | Select-Object -Unique) -ErrorAction SilentlyContinue

    if ($mode -eq "1") {
        Set-MpPreference -DisableScanningNetworkFiles $true -ErrorAction SilentlyContinue
        Write-Host "  -> [Pre-Install] Temporarily disabled network file scanning for smooth installation." -ForegroundColor Yellow
    } else {
        Set-MpPreference -DisableScanningNetworkFiles $false -ErrorAction SilentlyContinue
        Write-Host "  -> [Post-Install] Restored network file scanning (Security protection active)." -ForegroundColor Gray
    }

    foreach ($file in $FoundInstalledExes) {
        Add-MpPreference -ControlledFolderAccessAllowedApplications $file.FullName -ErrorAction SilentlyContinue
    }
    Write-Host "  -> Defender exclusions and folder access rules updated." -ForegroundColor Gray
} catch {
    Write-Host "  -> [Skipped] Could not modify Microsoft Defender (third-party AV may be active)." -ForegroundColor DarkYellow
}

# ------------------------------------------------------------------------------
# 2. Fix Known Conflicting Services & Registry Keys
# ------------------------------------------------------------------------------
Write-Host "`n[2/5] Checking conflicting services and registry keys..." -ForegroundColor Green

$killerServices = Get-Service -Name "*Killer*" -ErrorAction SilentlyContinue
if ($killerServices) {
    foreach ($svc in $killerServices) {
        Stop-Service $svc.Name -Force -ErrorAction SilentlyContinue
        Set-Service $svc.Name -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "  -> Disabled conflicting service: $($svc.Name)" -ForegroundColor Gray
    }
} else {
    Write-Host "  -> No Killer Network services detected." -ForegroundColor Gray
}

if (Test-Path $ShellPath) {
    if ([string]::IsNullOrWhiteSpace($commonAppDataBefore)) {
        New-ItemProperty -Path $ShellPath -Name "Common AppData" -Value $ProgData -PropertyType String -Force | Out-Null
        Write-Host "  -> Restored missing Common AppData registry key ($ProgData)." -ForegroundColor Yellow
    } else {
        Write-Host "  -> Common AppData registry key is valid ($commonAppDataBefore)." -ForegroundColor Gray
    }
}

if ($env:ALLUSERSPROFILE -and ($env:ALLUSERSPROFILE -ne $ProgData)) {
    Write-Host "  -> [Warning] ALLUSERSPROFILE ($env:ALLUSERSPROFILE) differs from ProgramData ($ProgData)." -ForegroundColor Yellow
}

# ------------------------------------------------------------------------------
# 3. Clean Leftover AV IFEO Debugger Hijacks
# ------------------------------------------------------------------------------
Write-Host "`n[3/5] Cleaning Image File Execution Options (IFEO) blocks..." -ForegroundColor Green

$IFEOPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
$BlockedExes = @(
    "DownloadManager.exe",
    "ProcessManager.exe",
    "AdskAccessUIHost.exe",
    "Setup.exe",
    "Installer.exe",
    "AdskLicensingInstHelper.exe",
    "AdskLicensingService.exe",
    "AdskLicensingAgent.exe"
)

foreach ($exe in $BlockedExes) {
    $targetKey = Join-Path $IFEOPath $exe
    if (Test-Path $targetKey) {
        $props = Get-ItemProperty -Path $targetKey -ErrorAction SilentlyContinue
        if ($null -ne $props.Debugger) {
            $removedIFEOBackup += [PSCustomObject]@{ Exe = $exe; Debugger = $props.Debugger }
            Remove-ItemProperty -Path $targetKey -Name "Debugger" -Force -ErrorAction SilentlyContinue
            Write-Host "  -> Removed IFEO Debugger hijack on: $exe" -ForegroundColor Yellow
        }
    }
}
if ($removedIFEOBackup.Count -eq 0) {
    Write-Host "  -> No IFEO Debugger hijacks found." -ForegroundColor Gray
}

# ------------------------------------------------------------------------------
# 4. Remove Old Firewall Block Rules Only (No new rules created)
# ------------------------------------------------------------------------------
Write-Host "`n[4/5] Cleaning leftover Windows Defender Firewall Block rules..." -ForegroundColor Green

$RemovedCount = 0
Get-NetFirewallApplicationFilter -ErrorAction SilentlyContinue |
    Where-Object { $_.Program -like "*Autodesk*" } |
    ForEach-Object {
        $rule = $_ | Get-NetFirewallRule -ErrorAction SilentlyContinue
        if ($rule -and ($rule.Action -eq "Block")) {
            $removedFirewallBackup += [PSCustomObject]@{
                DisplayName = $rule.DisplayName
                Program     = $_.Program
                Direction   = $rule.Direction.ToString()
            }
            Remove-NetFirewallRule -Name $rule.Name -ErrorAction SilentlyContinue
            Write-Host "  -> Removed Firewall Block rule: $($rule.DisplayName)" -ForegroundColor Yellow
            $RemovedCount++
        }
    }

if ($RemovedCount -eq 0) {
    Write-Host "  -> No blocking firewall rules found." -ForegroundColor Gray
}

# ------------------------------------------------------------------------------
# 5. Read-Only Environment Health Checks (No system modifications)
# ------------------------------------------------------------------------------
Write-Host "`n[5/5] Running read-only environment health checks..." -ForegroundColor Green

# 5a. System drive free space (Autodesk requires ~2x installer size on OS drive)
try {
    $driveInfo = New-Object System.IO.DriveInfo($SysDrive)
    $freeGB = [math]::Round($driveInfo.AvailableFreeSpace / 1GB, 1)
    if ($freeGB -lt 20) {
        Write-Host "  -> [Warning] System drive ($SysDrive) free space is low: $freeGB GB (20+ GB recommended, about 2x the installer size)." -ForegroundColor Yellow
    } else {
        Write-Host "  -> [OK] System drive ($SysDrive) free space: $freeGB GB." -ForegroundColor Gray
    }
} catch {
    Write-Host "  -> [Info] Could not check free space on $SysDrive." -ForegroundColor DarkGray
}

# 5b. %TEMP% clutter check (bounded scan so large temp folders never hang)
try {
    if ($env:TEMP -and (Test-Path $env:TEMP)) {
        $tempSample = @(Get-ChildItem -Path $env:TEMP -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 5000)
        $tempBytes = ($tempSample | Measure-Object -Property Length -Sum).Sum
        if ($null -eq $tempBytes) { $tempBytes = 0 }
        $tempMB = [math]::Round($tempBytes / 1MB, 1)
        if (($tempSample.Count -ge 5000) -or ($tempMB -ge 2048)) {
            Write-Host "  -> [Warning] %TEMP% is large ($tempMB MB, $($tempSample.Count)+ files). Clean %TEMP% before installing to avoid Error 1603." -ForegroundColor Yellow
        } else {
            Write-Host "  -> [OK] %TEMP% size: $tempMB MB ($($tempSample.Count) files)." -ForegroundColor Gray
        }
    }
} catch {
    Write-Host "  -> [Info] Could not inspect %TEMP% folder." -ForegroundColor DarkGray
}

# 5c. Microsoft Edge WebView2 Runtime (required by Autodesk Licensing sign-in)
$wv2Keys = @(
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}",
    "HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}",
    "HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}"
)
$wv2Ver = $null
foreach ($key in $wv2Keys) {
    if (Test-Path $key) {
        $pv = (Get-ItemProperty -Path $key -Name "pv" -ErrorAction SilentlyContinue).pv
        if (-not [string]::IsNullOrWhiteSpace($pv) -and ($pv -ne "0.0.0.0")) {
            $wv2Ver = $pv
            break
        }
    }
}
if ($wv2Ver) {
    Write-Host "  -> [OK] Microsoft Edge WebView2 Runtime detected (v$wv2Ver)." -ForegroundColor Gray
} else {
    Write-Host "  -> [Warning] Microsoft Edge WebView2 Runtime not detected (required for Autodesk sign-in)." -ForegroundColor Yellow
}

# 5d. Autodesk Desktop Licensing Service status (read-only)
$licSvc = Get-Service -Name "AdskLicensingService" -ErrorAction SilentlyContinue
if ($null -eq $licSvc) {
    if ($mode -eq "1") {
        Write-Host "  -> [Info] AdskLicensingService not installed yet (normal before first install)." -ForegroundColor Gray
    } else {
        Write-Host "  -> [Warning] AdskLicensingService not found. Reinstall Autodesk Desktop Licensing Service if launch fails." -ForegroundColor Yellow
    }
} elseif ($licSvc.Status -eq "Running") {
    Write-Host "  -> [OK] AdskLicensingService is Running (StartType: $($licSvc.StartType))." -ForegroundColor Gray
} else {
    Write-Host "  -> [Warning] AdskLicensingService is $($licSvc.Status) (StartType: $($licSvc.StartType)). Check services.msc if licensing fails." -ForegroundColor Yellow
}

# 5e. Interoperability Engine Manager background lock check (2025+ Error 1603)
if ($mode -eq "1") {
    $hiveProc = Get-Process -Name "adsk_hive_host" -ErrorAction SilentlyContinue
    if ($hiveProc) {
        Write-Host "  -> [Warning] adsk_hive_host.exe is running in background (may trigger Error 1603 on 2025+ installs)." -ForegroundColor Yellow
    }
}

# Write backup manifest
$backupPayload = [PSCustomObject]@{
    Timestamp                   = (Get-Date).ToString("o")
    Mode                        = if ($mode -eq "1") { "Pre-Install" } else { "Post-Install" }
    DisableScanningNetworkFiles = $netScanBefore
    Services                    = $killerBackup
    CommonAppDataExisted        = $commonAppDataExisted
    CommonAppDataValue          = $commonAppDataBefore
    RemovedIFEO                 = $removedIFEOBackup
    RemovedFirewallBlocks       = $removedFirewallBackup
}
$backupFile = Join-Path $BackupDir ("backup_" + (Get-Date).ToString("yyyyMMdd_HHmmss") + ".json")
$backupPayload | ConvertTo-Json -Depth 5 | Out-File -FilePath $backupFile -Encoding UTF8 -Force
Write-Host "`n  -> Backup saved: $backupFile" -ForegroundColor DarkGray

Write-Host "`n==========================================================" -ForegroundColor Cyan
Write-Host " All done! Press any key to exit...                       " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Cyan
Wait-AnyKey
if ($IsTempElevated -and $PSCommandPath) { Remove-Item -Path $PSCommandPath -Force -ErrorAction SilentlyContinue }
