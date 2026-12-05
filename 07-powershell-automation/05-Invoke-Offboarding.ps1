<#
.SYNOPSIS
    Leaver process: ends a user's access and preserves their data, with a log.

.DESCRIPTION
    What actually ends access is IDENTITY (Entra ID), not DLP or eDiscovery:
      1. Block sign-in                     (Update-MgUser -AccountEnabled:$false)
      2. Revoke sessions / refresh tokens  (Revoke-MgUserSignInSession)
      3. Remove from department groups     (Remove-UnifiedGroupLinks)
         -> because the department labels use offline access = 0 days, copies of
            protected files the person took can no longer be opened
      4. Optional: litigation hold on the mailbox (preserve data for legal/audit)
    A log with timestamps and a SHA-256 hash is written for the evidence register.

    Not done here (by design):
      - DLP and Insider Risk are policies that run BEFORE the leaving date
        (prevent / detect exfiltration during the notice period)
      - Deleting the user or removing the licence: decide after hold and handover
        (OneDrive hand-over to the manager, retention, works council rules)

    Needs: 00-Connect.ps1 -Graph (Exchange Online + Microsoft Graph).
    A change ticket is mandatory, as in a real leaver process.

.EXAMPLE
    ./05-Invoke-Offboarding.ps1 -UserUpn ben.fischer@contoso.onmicrosoft.com -TicketId CHG-0005 -DryRun
    ./05-Invoke-Offboarding.ps1 -UserUpn ben.fischer@contoso.onmicrosoft.com -TicketId CHG-0005 -LitigationHold
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$UserUpn,
    [Parameter(Mandatory)][string]$TicketId,
    [string]$ConfigPath = (Join-Path $PSScriptRoot 'config/departments.json'),
    [switch]$LitigationHold,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '_Common.ps1')
$cfg = Get-LabConfig -Path $ConfigPath

$logDir = Join-Path $PSScriptRoot 'evidence'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$log = Join-Path $logDir ("offboarding_{0}_{1}.log" -f ($UserUpn -replace '[@.]', '_'), (Get-Date -Format 'yyyy-MM-dd_HHmm'))

function Write-Log([string]$Text) {
    $line = "{0:yyyy-MM-dd HH:mm:ss} {1}" -f (Get-Date), $Text
    Write-Host $line
    Add-Content -Path $log -Value $line
}

Write-Log "Offboarding $UserUpn | Ticket $TicketId | DryRun=$DryRun | Admin=$((Get-ConnectionInformation | Select-Object -First 1).UserPrincipalName)"

# 0. Before state: user and department group memberships
$user = Get-MgUser -UserId $UserUpn -Property Id, DisplayName, AccountEnabled
Write-Log "Before: $($user.DisplayName) AccountEnabled=$($user.AccountEnabled)"

$memberOf = @()
foreach ($d in $cfg.Departments) {
    $smtp = "$($d.GroupAlias)@$($cfg.TenantDomain)"
    $members = @(Get-UnifiedGroupLinks -Identity $smtp -LinkType Members -ErrorAction SilentlyContinue | ForEach-Object { $_.PrimarySmtpAddress.ToString().ToLower() })
    $owners  = @(Get-UnifiedGroupLinks -Identity $smtp -LinkType Owners  -ErrorAction SilentlyContinue | ForEach-Object { $_.PrimarySmtpAddress.ToString().ToLower() })
    if ($UserUpn.ToLower() -in $members) {
        $memberOf += [pscustomobject]@{ Group = $smtp; IsOwner = ($UserUpn.ToLower() -in $owners); OwnerCount = $owners.Count }
    }
}
Write-Log "Before: member of $(@($memberOf.Group) -join ', ')"

# 1. Block sign-in
Invoke-Change -DryRun:$DryRun -Description "Block sign-in for $UserUpn" -Action {
    Update-MgUser -UserId $UserUpn -AccountEnabled:$false
}
Write-Log "Step 1 block sign-in: $(if ($DryRun) {'dry run'} else {'done'})"

# 2. Revoke sessions (refresh tokens, browser session cookies)
Invoke-Change -DryRun:$DryRun -Description "Revoke all sign-in sessions of $UserUpn" -Action {
    Revoke-MgUserSignInSession -UserId $UserUpn | Out-Null
}
Write-Log "Step 2 revoke sessions: $(if ($DryRun) {'dry run'} else {'done'})"

# 3. Remove from department groups (owner link first, then member link)
foreach ($m in $memberOf) {
    if ($m.IsOwner) {
        if ($m.OwnerCount -le 1) {
            Write-Warning "$UserUpn is the ONLY owner of $($m.Group). Assign a new owner first; owner link not removed."
            Write-Log "Step 3 $($m.Group): only owner - NOT removed as owner (manual action needed)"
        }
        else {
            Invoke-Change -DryRun:$DryRun -Description "Remove $UserUpn as owner of $($m.Group)" -Action {
                Remove-UnifiedGroupLinks -Identity $m.Group -LinkType Owners -Links $UserUpn -Confirm:$false
            }
        }
    }
    if (-not $m.IsOwner -or $m.OwnerCount -gt 1) {
        Invoke-Change -DryRun:$DryRun -Description "Remove $UserUpn from $($m.Group)" -Action {
            Remove-UnifiedGroupLinks -Identity $m.Group -LinkType Members -Links $UserUpn -Confirm:$false
        }
        Write-Log "Step 3 removed from $($m.Group): $(if ($DryRun) {'dry run'} else {'done'})"
    }
}

# 4. Preserve data (optional)
if ($LitigationHold) {
    Invoke-Change -DryRun:$DryRun -Description "Enable litigation hold on mailbox $UserUpn" -Action {
        Set-Mailbox -Identity $UserUpn -LitigationHoldEnabled $true -LitigationHoldOwner $TicketId
    }
    Write-Log "Step 4 litigation hold: $(if ($DryRun) {'dry run'} else {'enabled'})"
}

# 5. After state
if (-not $DryRun) {
    $after = Get-MgUser -UserId $UserUpn -Property AccountEnabled
    Write-Log "After: AccountEnabled=$($after.AccountEnabled)"
}

$hash = (Get-FileHash $log -Algorithm SHA256).Hash.ToLower()
Write-Host "`nLog: $log`nSHA-256: $hash" -ForegroundColor Green
Write-Host "Next: test that a protected department document no longer opens for this user (with NEW content after propagation)." -ForegroundColor Green
