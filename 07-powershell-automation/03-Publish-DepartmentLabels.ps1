<#
.SYNOPSIS
    Publishes the department labels with a label policy.

.DESCRIPTION
    A label that is not in a publishing policy does not appear in Word or Outlook.
    The policy is published to everyone (ExchangeLocation All): everybody may APPLY
    the department label, but only the department group can OPEN the protected content.

    Creates the policy if it does not exist, otherwise adds any missing labels.

    Needs: 00-Connect.ps1 (Security & Compliance) and 02-New-DepartmentLabels.ps1.

.EXAMPLE
    ./03-Publish-DepartmentLabels.ps1 -DryRun
    ./03-Publish-DepartmentLabels.ps1
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'config/departments.json'),
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_Common.ps1')
$cfg = Get-LabConfig -Path $ConfigPath

# Parent labels and sublabels, by internal name
$labels = @()
foreach ($d in $cfg.Departments) { $labels += $d.ParentLabelName, $d.LabelName }

$policy = Get-LabelPolicy -Identity $cfg.LabelPolicyName -ErrorAction SilentlyContinue

if (-not $policy) {
    Invoke-Change -DryRun:$DryRun -Description "Create label policy '$($cfg.LabelPolicyName)' with: $($labels -join ', ') for $($cfg.LabelPolicyScope)" -Action {
        New-LabelPolicy -Name $cfg.LabelPolicyName -Labels $labels -ExchangeLocation $cfg.LabelPolicyScope | Out-Null
    }
}
else {
    # Policy.Labels holds label names; compare case-insensitive
    $current = @($policy.Labels | ForEach-Object { $_.ToString().ToLower() })
    $missing = @($labels | Where-Object { $_.ToLower() -notin $current })
    if ($missing.Count -gt 0) {
        # One call with the full list (Microsoft warns against adding in a loop)
        Invoke-Change -DryRun:$DryRun -Description "Add to '$($cfg.LabelPolicyName)': $($missing -join ', ')" -Action {
            Set-LabelPolicy -Identity $cfg.LabelPolicyName -AddLabels $missing
        }
    }
    else {
        Write-Host "Policy '$($cfg.LabelPolicyName)' already contains all department labels." -ForegroundColor Gray
    }
}

Write-Host "`nDone. Check: Get-LabelPolicy | Format-List Name,Labels,ExchangeLocation" -ForegroundColor Green
