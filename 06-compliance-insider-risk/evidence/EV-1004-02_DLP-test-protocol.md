# EV-1004-02 – DLP Test Protocol

| | |
|---|---|
| **Control** | ISO/IEC 27001:2022 A.8.12 Data leakage prevention |
| **Policy under test** | DLP – Vendor Bank Details – External Sharing (rule: Vendor bank details shared externally) |
| **Configuration reference** | EV-1004-01 v2 (SHA-256 9d38e08e…a8c236b4) |
| **Tester** | K. Asare Gavor, Data Security Analyst |
| **Test user** | Anna Weber (Finance) |
| **Test date** | 01.12.2026 |
| **Test data** | Fictional vendor master data with test IBAN DE89 3704 0044 0532 0130 00 |

## Test cases

| # | Location | Mode | Scenario | Expected | Actual | Result |
|---|---|---|---|---|---|---|
| T1 | Exchange | Simulation | Email with vendor bank details to external address | Policy tip, user notification, delivered | As expected | Pass |
| T2 | Exchange | Enforce | Same email to external address | Send blocked, no override | "Send blocked", only "Remove recipient" offered | **Pass** |
| T3 | Exchange | Enforce | Recipient not yet resolved | No tip (external condition not met) | No tip | Pass |
| T4 | OneDrive | Enforce | File shared with internal user | Allowed (rule is external only) | Allowed | Pass |
| T5 | OneDrive | Enforce | File shared with external Gmail guest, opened on a separate device | Access blocked for guest | **Guest could read the IBAN** | **Fail** |
| T5b | OneDrive | Enforce | Re-test 02.12.2026 after indexing: same file, guest permission still present | Access blocked | Red DLP icon on file; guest blocked on separate device | **Pass** |
| T6 | Teams | Enforce | Chat message with vendor bank details to external/guest user | Message blocked | Not tested (no external organisation or guest in lab) | Not tested |

## Deviations and follow-up

| ID | Finding | Risk | Action | Owner | Due |
|---|---|---|---|---|---|
| F1 | T5: file shared before DLP scanned it | High: real bank data could leave | Contain (sharing removed); re-test after indexing; evaluate "mark new files as sensitive by default" | K. Asare Gavor | 02.12.2026 |
| F2 | T6 not testable | Medium: Teams effectiveness unproven | Create guest user, repeat test | K. Asare Gavor | 02.12.2026 |
| F3 | Runbook required email for High severity, configuration had none | Low: alerts existed, email missing | CHG-0001 implemented and verified 01.12.2026 | K. Asare Gavor | Closed |

## Conclusion
Exchange: operating effectively. OneDrive: effective after indexing (T5b); exposure window for newly created files remains (F1). Teams: not yet demonstrated (F2). **Overall test status: Partially tested.**

| Role | Name | Date | Sign-off |
|---|---|---|---|
| Tester | K. Asare Gavor | 01.12.2026 | |
| Control owner / reviewer | (e.g. Head of IT Security) | | |
