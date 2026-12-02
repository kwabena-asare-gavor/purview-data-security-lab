# Project 5 – Retention and Lifecycle Management

> Status: in progress.

**Scenario:** Weser Maschinenbau GmbH must keep commercial and tax records for the periods required by German law (AO, HGB) and delete them afterwards (GDPR storage limitation). Legal provides the periods; the data security analyst implements them in Microsoft Purview.

## Lab 5.1 – Retention labels

| Label | Legal period | Purview setting | Action | Owner |
|---|---|---|---|---|
| Weser – Buchungsbeleg – 8 Jahre | 8 years (§ 147 AO, § 257 HGB; shortened from 10 by BEG IV from 01.01.2025) | 9 years from creation | Delete | Finance |
| Weser – Geschäftsbrief – 6 Jahre | 6 years | 7 years from creation | Delete | Legal |
| Weser – Jahresabschluss – 10 Jahre | 10 years | 11 years from creation | Delete | Finance |

![Three retention labels](screenshots/05-three-labels.png)

**Finding: Purview and German law count differently.**
AO/HGB periods start at the end of the calendar year; Purview starts on the creation date. An invoice created on 15 March 2026 would be deleted by an 8-year label on 15 March 2034, but must be kept until 31 December 2034. Fix: a one-year buffer on every label, documented in the admin description. Alternative for exact dates: event-based retention (Records Management), triggered by Finance at year-end close.

**Finding: retention label names cannot be changed after creation.** Naming rule used: the name shows the legal period (what users and Legal recognise); the admin description records the technical setting and the reason.

| Before | After |
|---|---|
| ![8 years](screenshots/02-label-created.png) | ![9 years](screenshots/03-label-fixed-9-years.png) |

## Lab 5.2 – Publishing
All three labels published to Exchange, SharePoint, OneDrive and Microsoft 365 Groups for all users (policy *Weser – Retention Labels – Alle Mitarbeitenden*). Published labels can take up to 7 days to appear in apps, so publishing belongs early in a rollout plan.

![Label policy](screenshots/06-label-policy-published.png)

## Lab 5.3 – Retention policy for Teams (baseline)
| | Retention label | Retention policy |
|---|---|---|
| Applies to | Single items | Whole locations |
| Use | Specific record types | Baseline for everything |
| User action | Manual or auto-apply | None |

**Design decision:** Teams chats with suppliers can be business correspondence (§ 257 HGB, 6 years). A short delete-after-2-years policy could destroy legally required records. Baseline: retain 7 years (6 + 1 buffer), then delete, for Teams chats and channel messages.

![Teams retention policy](screenshots/07-teams-retention-policy.png)

**Observation:** the portal offers "Set up billing" for AI-related retention policies (pay-as-you-go). Not needed for this scenario and deliberately not enabled, to avoid costs in the trial tenant.

## Lab 5.4 – eDiscovery: case, legal hold, search, review set
**Scenario:** David Klein (Sales) is leaving; Legal suspects customer data exfiltration and asks for his mailbox and OneDrive to be preserved.

| Step | What | Result |
|---|---|---|
| Role | Added self to **eDiscovery Manager** (not Administrator: least privilege, only own cases) | ✅ |
| Case | WMB-2026-001 – Ausscheiden David Klein | ✅ |
| Hold | Whole mailbox and OneDrive, **no query** (preserve everything) | ✅ On hold |
| Search | Keywords Kundennummer, Kundendaten, Debitor, vertraulich (one per row) | 1 hit |
| Review set | REVIEW – WMB-2026-001, tags *Relevant* / *Nicht relevant* | 2 items tagged |

![Hold on](screenshots/12-hold-on-david.png)
![Search statistics](screenshots/14-search-statistics-1-hit.png)
![Review set](screenshots/16-review-set-2-items.png)

**Findings**
- **Hold preserves, search finds.** Adding keyword, subject and date conditions to the hold would have turned it into a query-based hold, preserving only matching items and missing future emails. Conditions removed before applying. ([experiment](screenshots/13-experiment-query-hold.png))
- **OneDrive was not on hold.** A OneDrive is only provisioned at the user's first sign-in; David had never signed in, so only the mailbox was held. In a real case, record this and re-check the source.
- **Numbers did not reconcile (search 1, review set 2).** The search was edited while the add-to-review-set job ran with an empty query, which returns everything in the location. Lesson: confirm the query before adding to a review set; an empty search query conflicts with GDPR data minimisation. The extra item was tagged *Nicht relevant*.
- **Least privilege:** "My permissions" showed that Global Admin silently brings several Purview role groups via Entra mapping. ([permissions](screenshots/09-my-permissions.png))

## Lab 5.5 – Audit search (control evidence)
Goal: prove who placed the hold, ran the search and changed policies for case WMB-2026-001.

| Search | Range (UTC) | Filter | Result |
|---|---|---|---|
| First attempt | 30.11 00:00 – 01.12 00:00 | none (unfiltered) | 0 (range ended before the day's work) |
| AUDIT – WMB-2026-001 – Admin activities 01.12.2026 | 30.11 00:00 – 01.12 13:00 | user: admin | 0 (audit pipeline still preparing) |

![Audit search](screenshots/20-audit-search-0-results.png)

**Findings**
- **The time range is in UTC and the end date cannot be in the future.** The first search ended at 00:00 UTC on the day of the work, so it could never contain it. Fix: set the end time after the activity (13:00 UTC = 14:00 Berlin).
- **Only one unfiltered search can run at a time.** Adding a user (or activity) makes the search filtered, with 10 concurrent slots.
- **0 results even with the correct range:** the unified audit log in a new tenant can take up to 24 hours before records appear (also shown in Activity explorer). Lesson: enable auditing on day 1 of any Purview project; it is the evidence base for DLP reporting, investigations and auditors.
- **Next:** re-run the same search with *Copy this search* once the audit log is populated.
