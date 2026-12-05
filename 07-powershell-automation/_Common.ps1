# Shared helpers, dot-sourced by the numbered scripts. Not meant to be run on its own.

function Get-LabConfig {
    param([string]$Path = (Join-Path $PSScriptRoot 'config/departments.json'))
    if (-not (Test-Path $Path)) { throw "Config file not found: $Path" }
    $cfg = Get-Content $Path -Raw | ConvertFrom-Json
    if ($cfg.TenantDomain -eq 'contoso.onmicrosoft.com') {
        Write-Warning "config/departments.json still uses the sample domain contoso.onmicrosoft.com. Edit it first."
    }
    return $cfg
}

# Turns 'anna.weber' into 'anna.weber@<tenant>' (full addresses are left unchanged)
function Resolve-Upn {
    param([string]$Name, [string]$Domain)
    if ($Name -like '*@*') { return $Name }
    return "$Name@$Domain"
}

# Runs a change, or only prints it when -DryRun is set.
# (-WhatIf does not work in Security & Compliance PowerShell, so we use our own dry run.)
function Invoke-Change {
    param(
        [string]$Description,
        [scriptblock]$Action,
        [switch]$DryRun
    )
    if ($DryRun) {
        Write-Host "[DRY RUN] $Description" -ForegroundColor Yellow
    }
    else {
        Write-Host "[CHANGE]  $Description" -ForegroundColor Cyan
        & $Action
    }
}

# Reads the encryption settings of a label from its LabelActions JSON.
# (The older Encryption* properties of Get-Label can come back empty.)
function Get-LabelEncryption {
    param([Parameter(Mandatory)]$Label)
    $result = [ordered]@{
        Encrypted         = $false
        RightsDefinitions = $null
        OfflineAccessDays = $null
        ContentExpires    = $null
    }
    if (-not $Label.LabelActions) { return [pscustomobject]$result }
    foreach ($actionJson in $Label.LabelActions) {
        $action = $actionJson | ConvertFrom-Json
        if ($action.Type -ne 'encrypt') { continue }
        $settings = @{}
        foreach ($s in $action.Settings) { $settings[$s.Key] = $s.Value }
        $result.Encrypted         = ($settings['disabled'] -eq 'false')
        $result.RightsDefinitions = $settings['rightsdefinitions']
        $result.OfflineAccessDays = $settings['offlineaccessdays']
        $result.ContentExpires    = $settings['contentexpiredondateindaysornever']
    }
    return [pscustomobject]$result
}
