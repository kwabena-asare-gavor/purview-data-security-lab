# Part 4 – Data loss prevention: design, simulate, test, enforce

**Goal:** vendor bank details can never leave the company; engineering drawings can, with a business justification.

## Step 1 – Design (on paper)
| Policy | Detects | Action | Override | Severity |
|---|---|---|---|---|
| DLP – Vendor Bank Details – External Sharing | Weser Vendor Bank Details (High) **AND** shared outside the organisation | Block external | **None** | High |
| DLP – Drawing Numbers – External Sharing | Weser Drawing Number (High) AND shared outside | Block external | **With business justification** | Medium |

Locations: Exchange, SharePoint, OneDrive, Teams. Different risks, different controls.

## Step 2 – Create the policy
Purview → **Data Loss Prevention → Policies → Create policy**
1. Category **Enterprise applications & devices** → template **Custom**.
2. Name and description. ⚠️ **Trap:** the Custom template appends its own text to the description. Select all (Cmd/Ctrl+A) before pasting yours, and check the review page.
3. Locations: Exchange, SharePoint, OneDrive, Teams.
4. **Create advanced DLP rule**:
   - Condition 1: *Content contains* → your SIT, confidence High
   - Condition 2: *Content is shared from Microsoft 365* → ⚠️ **Trap:** default is *only with people inside my organization*. Change to **outside**.
   - Action: *Restrict access or encrypt* → **Block only people outside your organization**
   - **User notifications** on, custom policy tip text explaining *why*
   - Overrides: off (bank details) / **with business justification** (drawings)
   - Incident reports: severity, **send an alert**, and an incident email for High
5. Mode: **Run the policy in simulation mode** + **show policy tips**.
6. Submit. Wait for **Sync completed**.

⚠️ **Trap:** create exactly **one** rule per policy. Our first attempt produced three copies: duplicate alerts and an unauditable policy.

## Step 3 – Test in simulation (as a business user)
As Anna in Outlook on the web, email to an **external** address:
```
Lieferantenstammdaten - neuer Kreditor
Firma: Beispiel Stahl GmbH, HRB 12345 HB
Bankverbindung IBAN: DE89 3704 0044 0532 0130 00
```
Expected: policy tip while typing, notification email, **email still delivered** (simulation).

⚠️ **Traps**
- No tip? The recipient isn't resolved yet. The *external* condition only matches once the address is a real recipient (press Enter).
- A bounce message isn't always DLP. Read it: *"the receiving server outside Office 365 reported an error"* = the external server (we had a typo in the address).
- The tip says "blocked" even in simulation, because the text is static. Tell pilot users.

## Step 4 – Enforce in stages
Highest risk first: edit the bank-details policy → **Turn the policy on immediately** → wait for sync → then the drawings policy.

Re-test:
- Bank details → **"Send blocked"**, only *Remove recipient* offered ✅
- Drawing number → **Override** → *I have a business justification* → text → delivered ✅ (justification is logged)

## Step 5 – Test OneDrive and SharePoint, with the right identity
1. As Anna: create a Word file with the same text in OneDrive, share it with an external guest.
2. Open the link **as the guest on a separate device or clean browser**.

⚠️ **Traps**
- Opening the link in the owner's browser proves nothing: the owner can always open her own file.
- **DLP in OneDrive is asynchronous.** In our lab, a file shared minutes after creation was readable by the guest. After indexing, a red DLP icon appeared and the guest was blocked. Mitigation: SharePoint *mark new files as sensitive by default* (`Set-SPOTenant -MarkNewFilesSensitiveByDefault BlockExternalSharing`).
- Read block messages carefully: a **removed share**, a **tenant guest setting** and **DLP** look different. Change one variable at a time.

## Step 6 – Write the incident runbook
Detect → triage (true/false positive; who, when, where to, what) → severity → contain → investigate → escalate (SOC, HR, DPO with GDPR 72 h, Finance, Legal) → close and learn. See `04-dlp/dlp-incident-runbook.md`.

**False negative** = data left with no alert. You won't find it in the alert queue, only through testing and activity reviews.

## Done when
- [ ] 2 policies enforced, sync completed
- [ ] Test table: simulation, enforce, override, OneDrive with a real guest
- [ ] Runbook written
