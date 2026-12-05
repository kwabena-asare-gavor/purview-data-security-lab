<#
.SYNOPSIS
    Connects to Exchange Online, Security & Compliance (Purview) and optionally Microsoft Graph.

.DESCRIPTION
    Step 0 for every other script in this folder.
    - Exchange Online:        groups (New-UnifiedGroup), mailboxes, audit log configuration
    - Security & Compliance:  labels, label policies, DLP (Get-Label, New-Label, Get-DlpCompliancePolicy ...)
    - Microsoft Graph:        user accounts and sessions (offboarding only)

    You sign in interactively in the browser. Never put passwords in scripts.

.EXAMPLE
    ./00-Connect.ps1 -AdminUpn admin@contoso.onmicrosoft.com
    ./00-Connect.ps1 -AdminUpn admin@contoso.onmicrosoft.com -Graph
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$AdminUpn,

    # Also connect to Microsoft Graph (needed for 05-Invoke-Offboarding.ps1)
    [switch]$Graph
)

$ErrorActionPreference = 'Stop'

# 1. Make sure the modules are installed (install once per machine)
$modules = @('ExchangeOnlineManagement')
if ($Graph) { $modules += 'Microsoft.Graph.Users', 'Microsoft.Graph.Users.Actions' }

foreach ($m in $modules) {
    if (-not (Get-Module -ListAvailable -Name $m)) {
        Write-Host "Installing module $m for the current user ..." -ForegroundColor Yellow
        Install-Module -Name $m -Scope CurrentUser -Force
    }
}

# 2. Exchange Online (groups, mailboxes, audit configuration)
Write-Host "Connecting to Exchange Online as $AdminUpn ..." -ForegroundColor Cyan
Connect-ExchangeOnline -UserPrincipalName $AdminUpn -ShowBanner:$false

# 3. Security & Compliance PowerShell (Purview: labels, policies, DLP)
Write-Host "Connecting to Security & Compliance PowerShell ..." -ForegroundColor Cyan
Connect-IPPSSession -UserPrincipalName $AdminUpn

# 4. Microsoft Graph (users and sessions) - least privilege scopes for offboarding
if ($Graph) {
    Write-Host "Connecting to Microsoft Graph ..." -ForegroundColor Cyan
    Connect-MgGraph -Scopes 'User.ReadWrite.All', 'User.RevokeSessions.All' -NoWelcome
}

# 5. Quick check that the sessions work
Write-Host "`nConnected. Quick check:" -ForegroundColor Green
Get-Label | Select-Object -First 3 DisplayName, Priority | Format-Table -AutoSize

Write-Host "When you are finished, disconnect with:" -ForegroundColor Gray
Write-Host "  Disconnect-ExchangeOnline -Confirm:`$false" -ForegroundColor Gray
if ($Graph) { Write-Host "  Disconnect-MgGraph" -ForegroundColor Gray }
