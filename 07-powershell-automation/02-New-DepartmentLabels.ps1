<#
.SYNOPSIS
    Creates (or corrects) one encrypted sensitivity label per department.

.DESCRIPTION
    For each department in config/departments.json:
    - a parent label (e.g. "HR confidential Information") that groups the department labels
    - a sublabel (e.g. "Sensitive HR information") with encryption:
        * Co-Author rights for the department group ONLY (no "AuthenticatedUsers")
        * offline access 0 days = every opening is checked online, so removing a person
          from the group takes effect immediately
        * content never expires
        * footer text from the config

    If the sublabel already exists, its encryption is SET again from the config.
    -EncryptionRightsDefinitions replaces the whole list, so an extra entry such as
    AuthenticatedUsers is removed. This is exactly the fix from CHG-0004.

    Needs: 00-Connect.ps1 (Security & Compliance) and 01-New-DepartmentGroups.ps1.

    Modern label scheme: label groups ("+ Create > Label group" in the portal) replace
    parent labels. New-Label has an -IsLabelGroup switch, but Microsoft does not document
    it yet, so it is only used when you pass -UseLabelGroup. Check the result in the portal.

.EXAMPLE
    ./02-New-DepartmentLabels.ps1 -DryRun
    ./02-New-DepartmentLabels.ps1
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'config/departments.json'),
    [switch]$UseLabelGroup,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_Common.ps1')
$cfg = Get-LabConfig -Path $ConfigPath

foreach ($d in $cfg.Departments) {
    $groupSmtp = "$($d.GroupAlias)@$($cfg.TenantDomain)"
    # Syntax: Identity:Rights1,Rights2   (more identities separated by ;)
    $rights    = "$($groupSmtp):$($cfg.CoAuthorRights)"

    Write-Host "`n=== $($d.Department) ===" -ForegroundColor Green

    # The group must exist, otherwise the label would protect content nobody can open
    if (-not $DryRun -and -not (Get-UnifiedGroup -Identity $groupSmtp -ErrorAction SilentlyContinue)) {
        throw "Group $groupSmtp not found. Run 01-New-DepartmentGroups.ps1 first."
    }

    # 1. Parent label / label group
    if (-not (Get-Label -Identity $d.ParentLabelName -ErrorAction SilentlyContinue)) {
        Invoke-Change -DryRun:$DryRun -Description "Create parent label '$($d.ParentLabelDisplayName)'" -Action {
            $p = @{
                Name        = $d.ParentLabelName
                DisplayName = $d.ParentLabelDisplayName
                Tooltip     = "Labels for the $($d.Department) department"
            }
            if ($UseLabelGroup) { $p.IsLabelGroup = $true }
            New-Label @p | Out-Null
        }
    }
    else {
        Write-Host "Parent label '$($d.ParentLabelDisplayName)' exists." -ForegroundColor Gray
    }

    # 2. Encryption + marking settings, shared by New-Label and Set-Label
    $protection = @{
        EncryptionEnabled                           = $true
        EncryptionProtectionType                    = 'Template'
        EncryptionRightsDefinitions                 = $rights
        EncryptionOfflineAccessDays                 = 0
        EncryptionContentExpiredOnDateInDaysOrNever = 'Never'
        ApplyContentMarkingFooterEnabled            = $true
        ApplyContentMarkingFooterText               = $d.FooterText
    }

    # 3. Department sublabel
    $existing = Get-Label -Identity $d.LabelName -ErrorAction SilentlyContinue
    if (-not $existing) {
        Invoke-Change -DryRun:$DryRun -Description "Create label '$($d.LabelDisplayName)' encrypted for $groupSmtp only" -Action {
            New-Label -Name $d.LabelName `
                -DisplayName $d.LabelDisplayName `
                -Tooltip $d.LabelTooltip `
                -ParentId $d.ParentLabelName `
                -ContentType 'File, Email' `
                @protection | Out-Null
        }
    }
    else {
        $enc = Get-LabelEncryption -Label $existing
        Write-Host "Label exists. Current rights: $($enc.RightsDefinitions)" -ForegroundColor Gray
        if ($enc.RightsDefinitions -match 'AuthenticatedUsers') {
            Write-Warning "FINDING: '$($d.LabelDisplayName)' grants access to AuthenticatedUsers (any Microsoft account)."
        }
        Invoke-Change -DryRun:$DryRun -Description "Set encryption of '$($d.LabelDisplayName)' to $groupSmtp only (Co-Author), offline access 0 days" -Action {
            Set-Label -Identity $d.LabelName @protection
        }
    }
}

Write-Host "`nDone. Verify with ./04-Export-Evidence.ps1 (labels file shows the rights)." -ForegroundColor Green
Write-Host "Label changes can take up to 24 hours to reach Office apps. Re-test with NEW content." -ForegroundColor Green
