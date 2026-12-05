# Project 7 – PowerShell automation: department labels, evidence and offboarding

The portal is good for learning. In a company, configuration is **scripted**: a script can be re-run in another tenant, reviewed like a change record, and its exports serve as system-generated evidence.

This folder turns the lab into repeatable scripts:

| Script | Purpose | Module / connection |
|---|---|---|
| [`00-Connect.ps1`](00-Connect.ps1) | Install modules, sign in (Exchange Online, Security & Compliance, optional Graph) | ExchangeOnlineManagement, Microsoft.Graph |
| [`01-New-DepartmentGroups.ps1`](01-New-DepartmentGroups.ps1) | One private Microsoft 365 group per department (identity first) | Exchange Online |
| [`02-New-DepartmentLabels.ps1`](02-New-DepartmentLabels.ps1) | Parent label + encrypted department label, rights for the group only | Security & Compliance |
| [`03-Publish-DepartmentLabels.ps1`](03-Publish-DepartmentLabels.ps1) | Publish the labels with a label policy | Security & Compliance |
| [`04-Export-Evidence.ps1`](04-Export-Evidence.ps1) | Export labels, policies, groups, DLP + automatic checks + SHA-256 hashes | Both |
| [`05-Invoke-Offboarding.ps1`](05-Invoke-Offboarding.ps1) | Leaver process: block sign-in, revoke sessions, remove from groups, optional hold, log | Graph + Exchange Online |
| [`06-Test-AuditLog.ps1`](06-Test-AuditLog.ps1) | Check / enable the unified audit log (fresh Exchange Online session only) | Exchange Online |
| [`config/departments.json`](config/departments.json) | Departments, groups, members, label names – the only file you edit | – |

## Order of execution

```powershell
pwsh                                             # PowerShell 7 (Windows, macOS, Linux)
cd 07-powershell-automation
# 1. edit config/departments.json (domain, users, label names)
./00-Connect.ps1 -AdminUpn admin@contoso.onmicrosoft.com
./01-New-DepartmentGroups.ps1   -DryRun          # always look first
./01-New-DepartmentGroups.ps1
./02-New-DepartmentLabels.ps1   -DryRun
./02-New-DepartmentLabels.ps1
./03-Publish-DepartmentLabels.ps1
./04-Export-Evidence.ps1                         # evidence + findings
```

Then test manually (see the HR case study below). Label changes can take up to 24 hours to reach Office apps.

## Design decisions

- **Identity first.** Encryption grants rights to people or groups, and the group needs an email address. Groups are created before labels.
- **Access follows group membership.** Joiners, movers and leavers are handled in the group; documents are never touched.
- **Offline access = 0 days.** Every opening is checked online, so removing someone from the group takes effect immediately, including for copies they took.
- **Rights for the group only.** No `AuthenticatedUsers` (any Microsoft account, also outside the company). `02` re-sets the rights list, which removes extra entries; `04` reports them as a finding.
- **Publish to everyone, open only by the group.** Everyone may apply the HR label (e.g. a manager sending a sick note to HR), but only HR can open the result.
- **Dry run first.** `-WhatIf` does not work in Security & Compliance PowerShell, so every script has its own `-DryRun`.
- **No passwords in scripts.** Interactive sign-in only.

## Case study: HR label, finding and fix (5 Dec 2026)

**Goal:** only the HR team (Anna Weber, Clara Schulz) can open HR documents; Ben Fischer (not in HR) is blocked although he is an internal user.

| Step | What happened |
|---|---|
| Group | `HR Team` (hrteam@…) created, private, owner Anna, members Anna + Clara |
| Label | `Sensitive HR information` under `HR confidential Information`, Control access, offline access Never, footer *HR-Confidential-HR team only* |
| Portal check | Summary only showed "Access control" – not who has access |
| **PowerShell check** | `rightsdefinitions` = **AuthenticatedUsers** + hrteam, both Co-Author → the restriction had **no effect** (rights add up) |
| **CHG-0004** | AuthenticatedUsers removed, HR Team kept (14:33) |
| Verification | Same export: `[{"Identity":"hrteam@…","Rights":"VIEW,VIEWRIGHTSDATA,DOCEDIT,EDIT,PRINT,EXTRACT,REPLY,REPLYALL,FORWARD,OBJMODEL"}]` |
| Test T7a (14:51) | Anna emailed a labelled document to Clara and Ben. In Outlook on the web Ben could still read the labelled **email body**; the attachment could not be opened in the browser at all ("protected by IRM – open in desktop Word"). **Inconclusive:** sent 18 minutes after the change, encryption templates are cached. |
| Test T7b | Planned: re-test with new content after propagation, open the attachment in desktop Word as Ben (expected: blocked) and as Clara (expected: opens). |

**Lessons**
1. The portal summary showed the setting, the PowerShell export showed the **actual permission**. System-generated evidence found what a screenshot would have hidden.
2. Never mark a control effective on the first test right after a change: cached templates and existing content keep the old rights for a while.
3. Word on the web cannot open encrypted files until "process content in Office online files with encrypted sensitivity labels" is turned on for SharePoint/OneDrive (open change CHG-0003). Desktop Word works.

## Who does what when someone leaves

| Phase | Tool | Role |
|---|---|---|
| Notice period | Insider Risk Management | **Detects** exfiltration (mass download, USB, personal email) |
| Notice period | DLP | **Prevents** sensitive data from leaving |
| Last day | Entra ID (`05-Invoke-Offboarding.ps1`) | **Ends access**: block sign-in, revoke sessions, remove from groups |
| After leaving | Label encryption (offline access 0) | Copies the person took can no longer be opened |
| After leaving | Retention / litigation hold / eDiscovery | **Preserves and searches** the data for legal or audit needs |

DLP and eDiscovery do not revoke access – identity does.

## Command reference (one-liners used in the lab)

```powershell
# Connect
Connect-ExchangeOnline -UserPrincipalName admin@contoso.onmicrosoft.com
Connect-IPPSSession    -UserPrincipalName admin@contoso.onmicrosoft.com
Connect-MgGraph -Scopes 'User.ReadWrite.All','User.RevokeSessions.All'

# Labels: list, and read the real encryption rights (the Encryption* properties can be empty)
Get-Label | Format-Table DisplayName, Name, ParentLabelDisplayName, Priority
((Get-Label -Identity "HR labels information").LabelActions | ConvertFrom-Json |
  Where-Object Type -eq "encrypt").Settings | Format-Table Key, Value -AutoSize

# Label policies: which labels are published to whom
Get-LabelPolicy | Format-List Name, Labels, ExchangeLocation

# Fix rights: replace the whole list with the group only (CHG-0004)
Set-Label -Identity "HR labels information" -EncryptionRightsDefinitions "hrteam@contoso.onmicrosoft.com:VIEW,VIEWRIGHTSDATA,DOCEDIT,EDIT,PRINT,EXTRACT,REPLY,REPLYALL,FORWARD,OBJMODEL"

# Groups
Get-UnifiedGroupLinks -Identity hrteam@contoso.onmicrosoft.com -LinkType Members

# DLP export (evidence EV-1004-01)
Get-DlpCompliancePolicy | Format-List Name, Mode, WhenChanged
Get-DlpComplianceRule   | Format-List Name, ParentPolicyName, BlockAccess, GenerateAlert, GenerateIncidentReport

# Audit log - Exchange Online session ONLY (always False in Security & Compliance PowerShell)
Get-AdminAuditLogConfig | Format-List UnifiedAuditLogIngestionEnabled

# Evidence integrity
Get-FileHash ./export.txt -Algorithm SHA256
```

## Limits

- **Label groups (modern label scheme):** `New-Label` has an `-IsLabelGroup` switch that Microsoft does not document yet. The scripts create a normal parent label unless `-UseLabelGroup` is passed. Check the result in the portal.
- **IDs differ per tenant** (label GUIDs, template IDs). The scripts use names and email addresses only.
- **Propagation:** label and policy changes can take up to 24 hours to reach clients.
- **Mac:** the Microsoft Purview Information Protection client for macOS (File Labeler) was still a preview; its own sign-in failed in this lab ("Working Offline"). Labelling Office files with the built-in **Sensitivity** button in Word for Mac worked after Word was fully restarted with the tenant account.
- **Not tested end to end yet:** scripts `01`–`06` were written from the commands run manually in the lab and checked against the Microsoft cmdlet documentation. Run them with `-DryRun` in a test tenant before any real use.

All names and data are fictional test data.
