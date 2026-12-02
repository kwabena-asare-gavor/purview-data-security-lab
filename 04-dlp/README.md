# Project 4 – Data Loss Prevention (DLP)

> Status: in progress. Policies built and tested in simulation; bank-details policy now enforced. Alert handling, KPIs and the incident runbook follow.

**Scenario:** Weser Maschinenbau GmbH (fictional) must stop vendor bank details and engineering drawings from leaving the company by email, SharePoint, OneDrive or Teams, without stopping legitimate supplier collaboration.

**Approach (rollout strategy):** design → simulation mode → review matches → agree exceptions → enforce in stages.

---

## Policy design

| Policy | Purpose | Detects | Action | Overrides | Severity |
|---|---|---|---|---|---|
| DLP – Vendor Bank Details – External Sharing | Prevent invoice fraud and leakage of vendor master data | Weser Vendor Bank Details (High) AND shared outside the organisation | Block external recipients | None (no exceptions) | High |
| DLP – Drawing Numbers – External Sharing | Protect engineering IP while allowing supplier collaboration | Weser Drawing Number (High) AND shared outside the organisation | Block external recipients, user can override | Allowed with business justification | Medium |

Locations for both: Exchange email, SharePoint sites, OneDrive accounts, Teams chat and channel messages. Devices (endpoint DLP), non-Microsoft cloud apps and on-premises repositories were out of scope for this lab.

**Design decisions**
- **Different risk levels, different controls.** Bank details have no legitimate reason to leave by email, so they are blocked. Drawings are routinely shared with suppliers, so the policy warns and records a business justification (exception process).
- **Severity matches risk,** so the SOC triages high-severity alerts first.
- **Policy tips explain why,** turning each block into user training.
- **Simulation mode first,** to measure false positives and business impact before anyone is blocked.

![Policy list](screenshots/12-dlp-two-custom-policies.png)
![Clean review page](screenshots/10-policy-review-clean.jpg)

---

## Quality checks during the build
- **Wrong default in the sharing condition.** "Content is shared from Microsoft 365" defaults to *only with people inside my organization*, the opposite of what an external-sharing policy needs. Changed to *with people outside my organization*.
- **Duplicate rules.** A first build attempt produced three copies of the same rule (two of them off). The policy was rebuilt with one rule. Duplicate rules cause duplicate alerts and make policies hard to audit.
- **Template text in the description.** The Custom policy template appends its own text ("Create a custom policy from scratch…") to the description field. Removed after review. Prevention: select all in the description field before pasting.

| Before | After |
|---|---|
| ![Before](screenshots/14-finding-template-text-in-description.png) | ![After](screenshots/15-drawing-policy-description-fixed.jpg) |

## Observation: existing default policies
The tenant already contained Microsoft default DLP policies (Teams and devices: On; Microsoft 365 Copilot: simulation). In a real role, reviewing existing policies is the first step, because users may already be affected by controls nobody designed deliberately.

---

## Testing in simulation mode (Lab 4.3)
Tests were run as **Anna Weber (Finance)** in Outlook on the web, sending to an external Yahoo address.

| # | Test | Expected | Result |
|---|---|---|---|
| 1 | Vendor bank details (IBAN + keywords) to external | Policy tip, user notification, no block (simulation) | ✅ Tip and notification email shown; email delivered |
| 2 | Drawing number ZN-482913 to external | Policy tip asking for business justification | ✅ Tip shown; no override button in simulation |
| 3 | Same content, recipient not yet resolved | No tip (external condition not met) | ✅ No tip until the address was a valid recipient |

![Policy tip in Outlook](screenshots/21-policy-tip-details.png)
![DLP user notification](screenshots/22-dlp-notification-resend.png)
![Drawing number tip](screenshots/25-drawing-number-policy-tip.png)

**Findings**
- **The first email bounced, but not because of DLP.** The NDR said the *external* server rejected it. The address contained a typo. Lesson: read the NDR before blaming the policy. Delivery errors and DLP blocks look different.
- **The policy tip says "blocked" in simulation mode.** The tip text is static, so users see "blocked" while the email is still delivered. In a real pilot, either announce the pilot or use neutral wording.
- **Simulation mode lets real data leave.** The test IBAN reached Yahoo. Simulation should be short and time-boxed.
- **A label alone does not stop sharing.** The email carried the default label footer "Weser Maschinenbau – Internal" and still went external. The label marks content; DLP enforces. ![Received externally](screenshots/24-yahoo-received-test-mode.png)
- **Override needs enforcement.** In simulation nothing is blocked, so Outlook offers no override. The exception process can only be tested in enforce mode.

## Staged enforcement
The highest-risk policy (vendor bank details) was switched to **On** first. The drawing-number policy followed as stage two after a short check (in a real rollout the gap would be days, not minutes).

![Staged rollout](screenshots/28-policy-list-bank-on-drawing-sim.png)

## Enforcement tests (Lab 4.4)
| # | Test | Expected | Result |
|---|---|---|---|
| 4 | Vendor bank details to external (enforce) | Hard block, no override | ✅ "Send blocked" in Outlook, nothing left the tenant |
| 5 | Drawing number to external (enforce) | Override with business justification | ✅ Override dialog with two options (business justification / false positive); email delivered after justification |

![Send blocked](screenshots/31-send-blocked.png)
![Override option](screenshots/32-drawing-override-option.png)
![Justification dialog](screenshots/33-override-justification-dialog.png)

**Findings**
- **The override dialog is also a false-positive channel.** "This message doesn't contain sensitive information" lets users report false positives, which feeds SIT tuning.
- **"Your explanation may be subject to review later"** makes users accountable; the justification is the audit trail for the exception process.
- **Alerts and Activity explorer stayed empty shortly after the tests.** Activity explorer showed "We're preparing the audit log… up to 24 hours". Both depend on the unified audit log, which was only recently enabled in this tenant. Lesson: in a new tenant, enable auditing first and allow a day before relying on DLP reporting.

![Audit log preparing](screenshots/36-activity-explorer-audit-preparing.png)

---

## Next steps
- [x] Wait for policy sync to complete
- [x] Test as a business user in simulation
- [x] Switch the bank-details policy to enforcement
- [x] Re-test: IBAN email to external is blocked
- [ ] Review DLP alerts in Purview and Defender XDR
- [x] Enforce the drawing-number policy and test override with justification
- [ ] Handle the resulting alert as an incident
- [ ] KPI table from DLP reports and Activity explorer
- [x] DLP incident runbook → [dlp-incident-runbook.md](dlp-incident-runbook.md)
