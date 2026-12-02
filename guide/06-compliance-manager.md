# Part 6 – Compliance Manager, evidence and gap analysis

**Goal:** show an auditor that the DLP control meets ISO/IEC 27001:2022, with evidence that holds up.

## How Compliance Manager is structured
```
Regulation (ISO/IEC 27001:2022)
 └ Assessment (your copy for your organisation)
    └ Control (e.g. A.8.12 Data leakage prevention)
       └ Improvement action (the concrete task in Microsoft 365)
```
- **Points:** preventive mandatory 27, detective/corrective 3 (discretionary less). Points only count when the test status is **Passed**.
- **Shared responsibility:** Microsoft actions (platform) vs your actions (configuration, process). A 56 % score can be 99 % Microsoft and 0 % you.
- The score only covers assessments you've added; it is **not a certification**.
- The E5 trial includes 3 premium regulation templates; choose deliberately.

## Step 1 – Add the ISO assessment
Compliance Manager → **Assessments → Add assessment** → *ISO/IEC 27001:2022* → group (e.g. your company) → Microsoft 365 → create.

## Step 2 – Read the score properly
- **Overview:** your points vs Microsoft points.
- **Solutions that affect your score:** where your effort pays off (DLP, lifecycle).
- **Breakdown by area:** who owns what (data protection vs devices vs threats).
- ⚠️ Automatic tests run on a schedule. A *Failed* for something you built today may just be stale.

## Step 3 – Start from the control, not the action list
Assessment → **Controls → Technological controls → A.8.12** → read the description → open each of **your** improvement actions → read **How to implement**.

⚠️ **Trap:** we first documented a DLP action that belonged to a different assessment. And A.8.12's action is specifically about **Teams**: email tests are only indirect evidence for it.

## Step 4 – Document the action
Order matters:
1. **Owner first:** type the name → **click it in the suggestion list**.
2. **Edit details → Implementation:** status (*Implemented* = it is set up) + notes: **what, where, action, when/who, evidence ID**.
3. **Test and Verification:** status (*Passed / Partially tested / Failed …* = does it work everywhere?) + notes: what was tested, with which identity, result per location, open items.
4. Panel **Save**, then **Save at the top** and wait for the green banner.
5. **Reload** to verify.

⚠️ **Traps**
- Implementation and test are separate questions (design vs operating effectiveness).
- Write only what is **true and tested**. "Fully implemented and tested" when OneDrive had failed would be false evidence.
- The panel Save only stages changes. If the top Save fails, remove and re-select the owner.
- In our tenant the status fields didn't persist after reload. **Keep your own evidence repository**; never let a vendor tool be the only copy.

## Step 5 – Evidence like a real organisation
Preference order: system-generated exports → logs/reports → approved documents → records (tickets, sign-offs) → screenshots.

DLP configuration export (Security & Compliance PowerShell):
```powershell
Connect-IPPSSession -UserPrincipalName admin@yourtenant.onmicrosoft.com
$ts   = Get-Date -Format "yyyy-MM-dd_HHmm"
$file = "$HOME/Desktop/EV-1004-01_DLP-config-export_$ts.txt"
"Exported: $(Get-Date -Format o) by $((Get-ConnectionInformation).UserPrincipalName)" | Out-File $file
Get-DlpCompliancePolicy | Where-Object Name -like "DLP –*" |
  Format-List Name, Mode, ExchangeLocation, SharePointLocation, OneDriveLocation, TeamsLocation, WhenChanged | Out-File $file -Append
Get-DlpComplianceRule | Where-Object ParentPolicyName -like "DLP –*" |
  Format-List Name, BlockAccess, BlockAccessScope, NotifyAllowOverride, ReportSeverityLevel, GenerateAlert, GenerateIncidentReport, WhenChanged | Out-File $file -Append
Get-FileHash $file -Algorithm SHA256
```
- Record ID, source, date, owner and **hash** in an **evidence register**.
- Compare the export with your runbook. ⚠️ Ours showed no incident email although the runbook required one. Fix it as a **change record** (CHG-0001), verify, re-export (v2), keep v1.
- Redact personal data the auditor doesn't need.

## Step 6 – Gap analysis
For each control: **has → status → gap → next action**. Every statement must be true, tested and under the right control. See `06-compliance-insider-risk/gap-analysis.md`.

## Done when
- [ ] ISO assessment added
- [ ] One control fully documented (owner, status, notes) and verified by reload
- [ ] System-generated evidence with hash in a register
- [ ] Gap analysis for 5–6 controls
