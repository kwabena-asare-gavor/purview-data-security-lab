<#
.SYNOPSIS
    Checks (and optionally enables) the unified audit log.

.DESCRIPTION
    Without the audit log there are no DLP alerts in Activity explorer, no audit search
    results and no evidence of who changed a label. In this lab it was found OFF on day 3.

    IMPORTANT: run this in a FRESH PowerShell window connected ONLY to Exchange Online.
    Get-AdminAuditLogConfig also exists in Security & Compliance PowerShell, but there
    UnifiedAuditLogIngestionEnabled is ALWAYS False (Microsoft documentation). If both
    sessions are open in one window, you may get the misleading False value.

.EXAMPLE
    ./06-Test-AuditLog.ps1 -AdminUpn admin@contoso.onmicrosoft.com
    ./06-Test-AuditLog.ps1 -AdminUpn admin@contoso.onmicrosoft.com -Enable
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$AdminUpn,
    [switch]$Enable
)

$ErrorActionPreference = 'Stop'

Connect-ExchangeOnline -UserPrincipalName $AdminUpn -ShowBanner:$false

$state = (Get-AdminAuditLogConfig).UnifiedAuditLogIngestionEnabled
Write-Host "UnifiedAuditLogIngestionEnabled = $state" -ForegroundColor Cyan

if (-not $state -and $Enable) {
    Write-Host "Enabling the unified audit log (record this as a change) ..." -ForegroundColor Yellow
    Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true
    $state = (Get-AdminAuditLogConfig).UnifiedAuditLogIngestionEnabled
    Write-Host "Now: UnifiedAuditLogIngestionEnabled = $state (it can take up to 60 minutes to take effect)" -ForegroundColor Green
}
elseif (-not $state) {
    Write-Warning "Audit log is OFF. Run again with -Enable (after approval / change record)."
}

Disconnect-ExchangeOnline -Confirm:$false
