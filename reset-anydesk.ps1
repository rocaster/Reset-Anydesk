#Requires -Version 5.1
#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Resets AnyDesk by removing its data folders for all users on this computer.
.DESCRIPTION
    Stops the AnyDesk service and processes, then deletes the AnyDesk folders in
    ProgramData and in every user's AppData\Roaming.
    Do not run it from inside an AnyDesk session: the connection will drop and the
    unattended access password will be removed.
.PARAMETER Backup
    Copies each folder to ProgramData\AnyDesk-Backup-<timestamp> before deleting it.
    Only Administrators and SYSTEM can read the backup.
.PARAMETER Force
    Skips the confirmation prompt.
.EXAMPLE
    .\reset-anydesk.ps1 -WhatIf
.EXAMPLE
    .\reset-anydesk.ps1 -Backup
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Backup,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# AnyDesk folders in ProgramData and in every user profile (junctions are skipped)
$profileDirs = Get-ChildItem "$env:SystemDrive\Users" -Directory -Force |
    Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) }

$folders = @("$env:ProgramData\AnyDesk", "$env:APPDATA\AnyDesk")
$folders += $profileDirs | ForEach-Object { "$($_.FullName)\AppData\Roaming\AnyDesk" }
$folders = @($folders | Sort-Object -Unique | Where-Object { Test-Path -LiteralPath $_ })

if ($folders.Count -eq 0) {
    Write-Host 'No AnyDesk data folders found. Nothing to do.'
    exit 0
}

Write-Host 'AnyDesk data folders found:'
$folders | ForEach-Object { Write-Host "  $_" }

if (-not $Force -and -not $WhatIfPreference) {
    $question = 'This closes AnyDesk (including any active remote session) and deletes the ' +
        'folders above for ALL users. Continue?'
    # Default answer is No (index 1)
    $answer = $Host.UI.PromptForChoice('Reset AnyDesk', $question, [System.Management.Automation.Host.ChoiceDescription[]]('&Yes', '&No'), 1)
    if ($answer -ne 0) {
        Write-Host 'Cancelled. Nothing was changed.'
        exit 0
    }
}

# Stop the service first, so it does not restart the processes
try {
    foreach ($service in @(Get-Service -Name 'AnyDesk*' | Where-Object { $_.Status -ne 'Stopped' })) {
        if ($PSCmdlet.ShouldProcess($service.Name, 'Stop service')) {
            Write-Host "Stopping service $($service.Name)..."
            Stop-Service -Name $service.Name -Force -Confirm:$false
            $service.WaitForStatus('Stopped', '00:00:20')
        }
    }

    foreach ($process in @(Get-Process -Name 'AnyDesk*' -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess("$($process.Name) ($($process.Id))", 'Stop process')) {
            Write-Host "Stopping process $($process.Name) ($($process.Id))..."
            # The process may already have exited on its own
            Stop-Process -Id $process.Id -Force -Confirm:$false -ErrorAction SilentlyContinue
            Wait-Process -Id $process.Id -Timeout 15 -ErrorAction SilentlyContinue
        }
    }
} catch {
    Write-Warning "Could not stop AnyDesk: $($_.Exception.Message)"
    Write-Warning 'No folder was deleted.'
    exit 1
}

# The backup holds the AnyDesk ID and access settings, so restrict it before copying
$backupRoot = "$env:ProgramData\AnyDesk-Backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
if ($Backup -and $PSCmdlet.ShouldProcess($backupRoot, 'Create backup folder')) {
    try {
        New-Item -Path $backupRoot -ItemType Directory | Out-Null
        # S-1-5-32-544 = Administrators, S-1-5-18 = SYSTEM (works in any Windows language)
        icacls.exe $backupRoot /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "icacls failed with exit code $LASTEXITCODE" }
    } catch {
        Write-Warning "Could not create the backup folder: $($_.Exception.Message)"
        Write-Warning 'No folder was deleted.'
        exit 1
    }
}

$failures = 0
foreach ($folder in $folders) {
    if (-not (Test-Path -LiteralPath $folder)) { continue }
    if (-not $PSCmdlet.ShouldProcess($folder, 'Delete folder')) { continue }
    try {
        # A failed backup jumps to catch, so the folder is kept
        if ($Backup) {
            $backupName = $folder -replace '[:\\/]+', '_'
            Copy-Item -LiteralPath $folder -Destination (Join-Path $backupRoot $backupName) -Recurse -Force
        }
        Remove-Item -LiteralPath $folder -Recurse -Force -Confirm:$false
        Write-Host "Deleted: $folder"
    } catch {
        $failures++
        Write-Warning "Could not back up or delete ${folder}: $($_.Exception.Message)"
    }
}

if ($WhatIfPreference) {
    Write-Host 'Simulation finished. Nothing was changed.'
    exit 0
}
if ($Backup) { Write-Host "Backup folder: $backupRoot" }
if ($failures -gt 0) {
    Write-Warning "$failures folder(s) not removed. Restart the computer and run the script again before opening AnyDesk."
    exit 1
}
Write-Host 'Done.'
exit 0
