# Part 1 – Tenant, users, roles, audit

**Goal:** a test tenant with realistic users, least-privilege admin roles and auditing that is **verified** on.

## Step 1 – Get an E5 trial
1. **admin.microsoft.com** → **Marketplace** → search *Microsoft 365 E5* → **Start free trial**.
2. Check the renewal settings: **Billing → Your products → the trial → Recurring billing**.

⚠️ **Trap:** the trial may default to a **1-year** renewal. Change it to monthly and **turn off recurring billing** before the trial ends.

## Step 2 – Create test users
Admin center → **Users → Active users → Add a user**. One user per business role, each with an E5 licence:

| User | Role in the scenario |
|---|---|
| Anna Weber | Finance – handles vendor bank details |
| Ben Fischer | HR |
| Clara Schulz | Compliance |
| David Klein | Sales – departing employee |

⚠️ **Traps**
- Check spelling **before** saving. A typo in a username stays as an alias.
- The licence list can show "Unlicensed" for a few minutes. Refresh before you assign twice.
- Never paste passwords into chats, tickets or screenshots. If it happens, reset the password.

## Step 3 – Least privilege for daily work
Don't do Purview work as Global Administrator if a narrower role is enough.
1. **purview.microsoft.com** → **Settings → Roles and scopes → Role groups**.
2. Add your working account to **Compliance Administrator** (and later only the specific groups you need, e.g. *eDiscovery Manager*).
3. Check **Settings → My permissions**: role groups "mapped from Entra ID" come automatically with Global Admin. That is why Global Admin is risky.

## Step 4 – Turn on the unified audit log, and **verify** it
Purview → **Audit** → if a banner says *Start recording user and admin activity*, click it.

Then verify in Exchange Online PowerShell:
```powershell
Install-Module ExchangeOnlineManagement -Scope CurrentUser   # verify the publisher first: Find-Module ExchangeOnlineManagement
Connect-ExchangeOnline -UserPrincipalName admin@yourtenant.onmicrosoft.com
Get-AdminAuditLogConfig | Format-List UnifiedAuditLogIngestionEnabled   # must be True
```

⚠️ **Trap (from this lab):** we believed auditing was on from day 1. On day 3, Activity explorer showed *"turn on auditing"*. Result: empty alerts, empty audit searches and no log evidence for two days. **Check `UnifiedAuditLogIngestionEnabled = True` on day 1.** Recording can take up to 24 hours to start.

## Done when
- [ ] 4 users with licences
- [ ] Working account in least-privilege role groups
- [ ] `UnifiedAuditLogIngestionEnabled : True`
