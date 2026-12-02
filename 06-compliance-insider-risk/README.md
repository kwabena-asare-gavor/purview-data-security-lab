# Project 6 – Compliance Manager and Insider Risk

> Status: in progress.

**Scenario:** Weser Maschinenbau GmbH wants to show auditors and management how its Purview controls support ISO/IEC 27001:2022, and to detect data theft by departing employees.

## Lab 6.1 – Compliance Manager overview
- New tenant: compliance score 0% while Compliance Manager calculates for the first time.
- Two default assessments were created automatically: *Data Protection Baseline for Microsoft 365* and *AI Baseline Assessment*.
- The E5 trial includes **3 premium regulation licences**; every extra regulation uses one. Choose deliberately (for Weser: ISO 27001, NIS2, GDPR).

![Score](screenshots/01-compliance-score-0.png)
![Assessments](screenshots/02-assessments-default.png)

## Lab 6.2 – ISO/IEC 27001:2022 assessment
| | Points |
|---|---|
| Microsoft managed | 2,372 / 2,408 |
| Customer (Weser) | 0 / 1,812 |
| Overall | 56 % |

**Finding: shared responsibility.** 56 % looks good, but it comes almost entirely from Microsoft's platform controls. The customer's own share was 0 %. An auditor assesses the customer's controls, not the cloud provider's.

![ISO 27001 assessment](screenshots/03-iso27001-assessment.png)

## Lab 6.3 – Improvement action with control evidence
Action: **Create customized DLP policies for sensitive financial data** (Data Protection Baseline).

| Field | Value | Why |
|---|---|---|
| Owner | Data Security Analyst | Every control needs an accountable owner |
| Implementation status | Implemented (01.12.2026) | Notes describe the SIT, the policy, the locations and the enforcement |
| Test status | **Partially tested** (not "Passed") | Only Exchange was tested; SharePoint, OneDrive and Teams are still open. Honest evidence beats a higher score |
| Evidence reference | Project repo 04-dlp (screenshots, DLP incident runbook) | |

![Improvement action saved](screenshots/04-improvement-action-saved.jpg)

**Findings**
- **The first save failed** ("Your action details did not save"). It succeeded after an owner was assigned. Lesson: assign an owner before changing status.
- **Matching your work to actions takes judgement.** Searching "DLP" returned 10 actions; most were for data types Weser does not have (PCI, ePHI, US PII). Only the financial-data action matched the vendor bank details control.

### Practical: completing the test for the improvement action
To earn the action's points, the test status must be *Passed* with evidence. The next location to test was OneDrive.

| Test | Identity | Result |
|---|---|---|
| Share file with vendor bank details internally | Anna → internal admin | Allowed (correct: rule only applies to external sharing) |
| Share the same file externally (Gmail guest) | Anna → Gmail | Invitation sent |
| Open the link | **Anna's own browser session** | Invalid test: the owner can always open her own file |
| Open the link | **Guest on a phone, one-time code** | ❌ **Guest could read the IBAN** |

![Guest sees IBAN](screenshots/10-external-guest-sees-iban-FAIL.jpg)

**Findings**
- **Test with the right identity.** The first "external" test ran in a browser signed in as Anna and proved nothing. Always check who is signed in before recording a result.
- **OneDrive DLP is asynchronous.** Email is checked at send time; OneDrive files only after indexing. A file shared shortly after creation could be opened externally before DLP scanned it.
- **Response:** contain first (stop sharing), re-test after indexing, keep the test status at *Partially tested*.
- **Mitigation:** SharePoint/OneDrive setting *mark new files as sensitive by default* (`Set-SPOTenant -MarkNewFilesSensitiveByDefault BlockExternalSharing`) blocks external sharing of new files until DLP has scanned them. Defence in depth: never rely on one control.

## Walkthrough: reading the score (after first calculation)
| View | What it showed |
|---|---|
| Overall | 54 % = 12,693 / 23,254. Customer 174 / 10,642 (≈ 2 %), Microsoft 12,519 / 12,612 (≈ 99 %) |
| Key improvement actions | 576 open, 8 completed. Retention policy and retention label showed **Failed high risk** although both were created that day: automatic tests run on a schedule (up to 24 h) |
| Solutions | DLP 9 / 479 and Data lifecycle 0 / 316: the biggest levers for the data security analyst role |
| Breakdown | Protect information 4 %, Govern information 0 %, Manage internal risks 0 % (insider risk) |
| ISO controls | 123 = clauses 4–10 (30) + Annex A (93: A.5 37, A.6 8, A.7 14, A.8 34) |

### Control A.8.12 Data leakage prevention
*"Data leakage prevention measures shall be applied to systems, networks and any other devices that process, store or transmit sensitive information."*

| | Action | Points | Status |
|---|---|---|---|
| Microsoft | Use of External Information Systems – Reciprocal Security | 27 | Done |
| Customer | Prevent the sharing of sensitive information within business communication platforms | 27 | None |
| Customer | Review the reports for data loss prevention | 1 | None |

Score 27 / 55: only Microsoft's half is achieved.

![A.8.12](screenshots/11-iso-a812-data-leakage-prevention.jpg)

**Finding: the action we documented earlier belongs to a different assessment.** "Create customized DLP policies for sensitive financial data" is part of the Data Protection Baseline. ISO A.8.12 is fulfilled by two other actions. The same DLP policy is evidence for both, but each action must be documented where it is mapped. Lesson: start from the control you need to evidence, then document its actions.

## Lab 6.3b – Evidencing ISO A.8.12 (done by hand)
Action: **Prevent the sharing of sensitive information within business communication platforms** (27 points, technical).

1. **Read "How to implement" first.** The action is about **Teams**. Email and OneDrive tests are only indirect evidence for it.
2. **Implementation status: Implemented.** The policy includes Teams chat and channel messages. Notes name the SIT, policy, locations, action, date, person and evidence ID (EV-1004).
3. **Test status: Partially tested.** Exchange passed, OneDrive failed, Teams not tested (no external organisation or guest in the lab).

**Design vs operating effectiveness:** implementation status answers "is the control set up?"; test status answers "does it work everywhere?". Compliance Manager keeps them in separate fields, as auditors do.

**Review of the first draft notes** ("fully implemented and tested to ensure it meets its expected performance"): vague, unmeasurable, and untrue (OneDrive had failed). Rewritten to be specific, true and verifiable.

**Save trap:** the panel's Save only stages changes. They are stored only after *Save* at the top of the page and the green banner. Twice the save failed until the owner was removed and selected again from the suggestions.

![Saved](screenshots/15-iso-action-saved.jpg)

## Evidence like a real organisation
Screenshots are the weakest evidence (easy to crop or fake, often undated, one moment only). Preferred order: system-generated exports → system logs and reports → approved documents → records of activity (tickets, sign-offs) → screenshots as illustration.

**EV-1004-01: DLP configuration export** via Security & Compliance PowerShell, timestamped, with exporter's account, filtered to the two custom policies, SHA-256 hash recorded in the [evidence register](evidence/evidence-register.md), uploaded to the ISO A.8.12 action.

![Evidence uploaded](screenshots/17-evidence-ev-1004-01-uploaded.png)

**What the export showed that screenshots could not:**
- `TeamsLocation : {All}` proves the Teams scope the ISO action asks for.
- `BlockAccessScope : PerUser` = block external users only (matches the internal sharing test).
- `NotifyAllowOverride` empty (bank details) vs `WithJustification` (drawings) matches the design.
- **Finding:** `GenerateIncidentReport : {}` is empty for both rules, so no incident report emails are configured. Alert generation to be checked (`GenerateAlert`).

**Supply-chain hygiene:** before installing `ExchangeOnlineManagement` from the untrusted PSGallery, the publisher (Microsoft Corporation) was verified with `Find-Module`, and only that module was approved (no global trust change).

**Alert check:** `GenerateAlert : {true}`, `AggregationType : None` for both rules, so an alert is created for every match. The empty Alerts page was caused by the audit pipeline still preparing, not by the rules.

**Finding: configuration does not match the runbook.** The DLP incident runbook (04-dlp) says High-severity events send an email notification to the DLP admin group, but `GenerateIncidentReport` is empty. Either the rule or the runbook must change; a control and its documented procedure must agree.

**Tool finding: status fields not persisted (01.12.2026, open).** After a green "Your action details have been saved" banner, a fresh reload of both documented actions showed the owner and evidence files stored, but implementation status, test status and notes empty ("Select" / "None"). Re-checked at 16:50 with the same result. Possible causes: background processing in a new tenant (Microsoft states up to 24 hours for action updates) or a product issue. To re-check on 02.12.2026. **Lesson:** never let a vendor tool be the only place evidence lives; the notes are kept in this repository and the evidence register.

## Re-test OneDrive (02.12.2026)
| Check | Result |
|---|---|
| Both files open in Word with the policy tip | Classified by DLP overnight |
| OneDrive "My files": red DLP icon on both files, sharing still **Shared** (Kreditor_Beispiel_Stahl shared with the Gmail guest) | Guest permission still exists |
| Guest opens the link on a separate device | **Blocked** ("You can't access this site … as a guest user") |

**Conclusion:** once indexed, DLP removes external access even though the sharing permission still exists. **T5 re-test: Passed after indexing.** Residual risk F1 remains: the exposure window between upload and scan. Mitigation still recommended: *mark new files as sensitive by default*.

![DLP icon](screenshots/22-onedrive-dlp-icon-shared.png)
![Guest blocked](screenshots/21-guest-blocked-retest.jpg)

**Root-cause finding (02.12.2026): unified audit log not enabled.** Activity explorer showed "To use this feature, turn on auditing". This explains the empty audit search, DLP alerts and Activity explorer since 01.12.2026. Gap against ISO A.8.15 Logging; the setup step in Project 1 was assumed, not verified.

![Audit off](screenshots/18-audit-not-on-root-cause.jpg)

## Lab 6.4 – Insider Risk Management (departing user)
**Scenario:** David Klein (Sales) is leaving; Legal has a hold (WMB-2026-001). Goal: detect data theft before he leaves.

| Setting | Choice | Reason |
|---|---|---|
| Analytics (scan all users) | **Off** | Org-wide behavioural scanning needs works council agreement (§ 87(1) No. 6 BetrVG) and a DPIA; not justified for one case |
| Privacy | **Pseudonymised usernames** | Analysts triage behaviour, not people (GDPR Art. 25) |
| Indicators (11 of 128) | External sharing (SharePoint files/folders/sites), download (SharePoint, OneDrive), email with attachments to external / free public domains / self, Teams messages with SITs | Only indicators matching data theft; deletion indicators left off (sabotage, not theft) |
| DLP alert indicator | Both DLP policies linked | Only **High**-severity DLP alerts raise the score, so only the vendor-bank-details policy feeds it |
| Pay-as-you-go indicators | Not enabled | Costs; not needed |
| Template | Data theft by departing users | |
| Priority content | Weser customer Number, Weser Vendor Bank Details | Activity involving classified data scores higher |
| Trigger | Account deleted from Entra ID | No HR connector |
| Scope | **All users** (design was David only) | **Deviation:** the Entra trigger requires all users. Scoring starts only after account deletion, so in practice only leavers are scored |

![Policy healthy](screenshots/35-irm-policy-healthy.png)

**Findings**
- **Tool constraint forced a wider scope.** Documented as a deviation, with the policy description updated to match (documentation must match configuration).
- **No HR connector = late trigger.** Account deletion happens after the person has left; data theft happens in the weeks before. Priority recommendation: connect HR (resignation date).
- **Role gap:** the Policies page warned that the admin is not in a role group that can view alerts. Creating policies and reviewing alerts are separate roles (*Insider Risk Management Analysts / Investigators*): segregation of duties.
