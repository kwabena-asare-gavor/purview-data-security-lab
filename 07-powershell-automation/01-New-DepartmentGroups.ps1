<#
.SYNOPSIS
    Creates one private Microsoft 365 group per department (identity first).

.DESCRIPTION
    Label encryption grants rights to people or groups, and the group needs an email
    address. So the department groups must exist before the labels.

    For each department in config/departments.json:
    - creates the group if it does not exist (private, with owner and members)
    - if it exists: adds missing members and REPORTS extra members (it does not remove
      anyone; removing access is a leaver decision, see 05-Invoke-Offboarding.ps1)

    Needs: 00-Connect.ps1 (Exchange Online).

.EXAMPLE
    ./01-New-DepartmentGroups.ps1 -DryRun     # show what would change
    ./01-New-DepartmentGroups.ps1             # make the changes
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'config/departments.json'),
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_Common.ps1')
$cfg = Get-LabConfig -Path $ConfigPath

foreach ($d in $cfg.Departments) {
    $smtp    = "$($d.GroupAlias)@$($cfg.TenantDomain)"
    $owner   = Resolve-Upn $d.Owner $cfg.TenantDomain
    $members = @($d.Members | ForEach-Object { Resolve-Upn $_ $cfg.TenantDomain })

    Write-Host "`n=== $($d.Department): $($d.GroupDisplayName) <$smtp> ===" -ForegroundColor Green

    $group = Get-UnifiedGroup -Identity $smtp -ErrorAction SilentlyContinue

    if (-not $group) {
        Invoke-Change -DryRun:$DryRun -Description "Create private group $($d.GroupDisplayName), owner $owner, members $($members -join ', ')" -Action {
            New-UnifiedGroup -DisplayName $d.GroupDisplayName `
                -Alias $d.GroupAlias `
                -PrimarySmtpAddress $smtp `
                -AccessType Private `
                -Owner $owner `
                -Members $members `
                -Notes $d.GroupDescription | Out-Null
        }
        continue
    }

    # Group exists: compare members with the config
    $current = @(Get-UnifiedGroupLinks -Identity $smtp -LinkType Members |
                 ForEach-Object { $_.PrimarySmtpAddress.ToString().ToLower() })
    $wanted  = @($members | ForEach-Object { $_.ToLower() })

    $missing = $wanted  | Where-Object { $_ -notin $current }
    $extra   = $current | Where-Object { $_ -notin $wanted }

    if ($missing) {
        Invoke-Change -DryRun:$DryRun -Description "Add members: $($missing -join ', ')" -Action {
            Add-UnifiedGroupLinks -Identity $smtp -LinkType Members -Links $missing
        }
    }
    else {
        Write-Host "Members are up to date." -ForegroundColor Gray
    }

    if ($extra) {
        Write-Warning "Members not in the config (not removed, review them): $($extra -join ', ')"
    }
}

Write-Host "`nDone. Check: Get-UnifiedGroupLinks -Identity <group> -LinkType Members" -ForegroundColor Green
