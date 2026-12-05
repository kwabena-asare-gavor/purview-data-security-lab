<#
.SYNOPSIS
    Exports the current Purview configuration as system-generated, hashed evidence.

.DESCRIPTION
    Creates a time-stamped folder with:
    - labels.csv          all labels incl. encryption rights read from LabelActions
    - label-policies.txt  publishing policies (which labels, for whom)
    - groups.txt          department groups and their members
    - dlp.txt             DLP policies and rules (same fields as EV-1004-01)
    - findings.txt        automatic control checks (e.g. AuthenticatedUsers in a label)
    - SHA256SUMS.txt      SHA-256 hash of every file, for the evidence register

    Run it after every change (before/after = proof of the change), and periodically
    to detect configuration drift.

    Needs: 00-Connect.ps1 (Exchange Online + Security & Compliance).

.EXAMPLE
    ./04-Export-Evidence.ps1
    ./04-Export-Evidence.ps1 -OutputRoot ~/Desktop/evidence
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'config/departments.json'),
    [string]$OutputRoot = (Join-Path $PSScriptRoot 'evidence')
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_Common.ps1')
$cfg = Get-LabConfig -Path $ConfigPath

$ts  = Get-Date -Format 'yyyy-MM-dd_HHmm'
$out = Join-Path $OutputRoot "export_$ts"
New-Item -ItemType Directory -Path $out -Force | Out-Null
$findings = [System.Collections.Generic.List[string]]::new()

Write-Host "Exporting to $out" -ForegroundColor Cyan

# 1. Labels with encryption details
$labelRows = foreach ($l in Get-Label) {
    $enc = Get-LabelEncryption -Label $l
    if ($enc.Encrypted -and $enc.RightsDefinitions -match 'AuthenticatedUsers') {
        $findings.Add("HIGH: label '$($l.DisplayName)' grants rights to AuthenticatedUsers (any Microsoft account, also outside the company).")
    }
    if ($enc.Encrypted -and $enc.OfflineAccessDays -and $enc.OfflineAccessDays -ne '0') {
        $findings.Add("INFO: label '$($l.DisplayName)' allows offline access for $($enc.OfflineAccessDays) days (removed users keep access that long; -1 = unlimited).")
    }
    [pscustomobject]@{
        Name              = $l.Name
        DisplayName       = $l.DisplayName
        Parent            = $l.ParentLabelDisplayName
        Priority          = $l.Priority
        ContentType       = $l.ContentType
        Encrypted         = $enc.Encrypted
        RightsDefinitions = $enc.RightsDefinitions
        OfflineAccessDays = $enc.OfflineAccessDays
        ContentExpires    = $enc.ContentExpires
        WhenChanged       = $l.WhenChanged
    }
}
$labelRows | Export-Csv -Path (Join-Path $out 'labels.csv') -NoTypeInformation -Encoding utf8

# 2. Label publishing policies, and labels that are published nowhere
$policies = Get-LabelPolicy
$policies | Format-List Name, Labels, ExchangeLocation, ModernGroupLocation, WhenChanged |
    Out-File (Join-Path $out 'label-policies.txt') -Encoding utf8

$published = @($policies | ForEach-Object { $_.Labels } | ForEach-Object { $_.ToString().ToLower() })
foreach ($l in $labelRows) {
    if ($l.Name.ToLower() -notin $published -and $l.DisplayName.ToLower() -notin $published) {
        $findings.Add("LOW: label '$($l.DisplayName)' is not in any publishing policy (users cannot apply it).")
    }
}

# 3. Department groups and members
$groupLines = foreach ($d in $cfg.Departments) {
    $smtp = "$($d.GroupAlias)@$($cfg.TenantDomain)"
    $g = Get-UnifiedGroup -Identity $smtp -ErrorAction SilentlyContinue
    if (-not $g) { "$smtp : NOT FOUND"; $findings.Add("HIGH: department group $smtp does not exist."); continue }
    $m = Get-UnifiedGroupLinks -Identity $smtp -LinkType Members | ForEach-Object PrimarySmtpAddress
    "$($g.DisplayName) <$smtp> AccessType=$($g.AccessType) Members: $($m -join ', ')"
}
$groupLines | Out-File (Join-Path $out 'groups.txt') -Encoding utf8

# 4. DLP (same fields as evidence EV-1004-01)
& {
    "=== DLP policies ==="
    Get-DlpCompliancePolicy | Format-List Name, Mode, ExchangeLocation, SharePointLocation, OneDriveLocation, TeamsLocation, WhenCreated, WhenChanged
    "=== DLP rules ==="
    Get-DlpComplianceRule | Format-List Name, ParentPolicyName, BlockAccess, BlockAccessScope, NotifyAllowOverride, ReportSeverityLevel, GenerateAlert, GenerateIncidentReport, WhenChanged
} | Out-File (Join-Path $out 'dlp.txt') -Encoding utf8

# 5. Findings
if ($findings.Count -eq 0) { $findings.Add('No findings from the automatic checks.') }
$findings | Out-File (Join-Path $out 'findings.txt') -Encoding utf8

# 6. Hashes for the evidence register
Get-ChildItem $out -File | Where-Object Name -ne 'SHA256SUMS.txt' | ForEach-Object {
    $h = Get-FileHash $_.FullName -Algorithm SHA256
    "$($h.Hash.ToLower())  $($_.Name)"
} | Out-File (Join-Path $out 'SHA256SUMS.txt') -Encoding utf8

Write-Host "`nFindings:" -ForegroundColor Yellow
$findings | ForEach-Object { Write-Host "  $_" }
Write-Host "`nDone. Record the files and hashes in the evidence register:" -ForegroundColor Green
Get-Content (Join-Path $out 'SHA256SUMS.txt')
