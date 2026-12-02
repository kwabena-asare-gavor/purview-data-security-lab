# Lab 6.5 – Gap analysis: ISO/IEC 27001:2022 Annex A (Weser Maschinenbau GmbH)

Prepared by K. Asare Gavor, 02.12.2026. Scope: Microsoft 365 / Microsoft Purview controls built in this lab.

| Control | What Weser has | Status | Gap | Next action |
|---|---|---|---|---|
| **A.5.12 Classification of information** | 3 custom sensitive information types (vendor bank details with IBAN checksum and supporting keywords, customer number, drawing number), tested with positive and negative samples | Partially implemented | Covers only 3 data types; no documented classification scheme (levels, owners, criteria) for all information; no trainable classifiers or exact data match | Approve a classification scheme with data owners; extend SITs to personal/HR data; review false positives quarterly |
| **A.5.13 Labelling of information** | 4 sensitivity labels (Public, Internal, Confidential, Highly Confidential) with content marking; encryption on Highly Confidential; published to all users with default label "Internal" | Partially implemented | No auto-labelling; relies on default and user choice. Encryption not tested with a second user. A label marks content but does not stop sharing | Auto-labelling with the custom SITs; test encryption with an unauthorised user; awareness training |
| **A.8.10 Information deletion** | 3 retention labels per AO/HGB (8/6/10 years, configured 9/7/11 with one-year buffer, delete at end) published to Exchange, SharePoint, OneDrive, M365 Groups; Teams baseline 7 years then delete | Partially implemented | Labels not yet applied to any content (no auto-apply); buffer means up to one year of over-retention (needs documented justification); no disposition review; legal hold must override deletion (verified for one case) | Auto-apply labels using SITs / locations; document buffer rationale with Legal and DPO; consider event-based retention for exact year-end; disposition review for Jahresabschluss |
| **A.8.12 Data leakage prevention** | 2 DLP policies enforced on Exchange, SharePoint, OneDrive, Teams (vendor bank details: block, no override, High, alert + incident email; drawings: override with justification, Medium); runbook; evidence EV-1004-01 v2 | Partially implemented | OneDrive exposure window before files are scanned (F1); Teams not tested (F2) | Enable "mark new files as sensitive by default"; test Teams with a guest user; approve DLP guideline EV-1004-03 |
| **A.8.15 Logging** | Unified audit log enabled on 02.12.2026 by K. Asare Gavor after it was found disabled (Activity explorer banner); had been assumed active since 30.11.2026 | Partially implemented | No audit records for 30.11–02.12.2026, so DLP tests, eDiscovery actions and policy changes in that period cannot be evidenced from the log; enablement not yet verified; audit retention not defined | Verify with `Get-AdminAuditLogConfig` (UnifiedAuditLogIngestionEnabled = True) and an audit search returning records; define audit retention; alert if auditing is disabled |
| **A.8.16 Monitoring activities** | Insider risk policy "Data theft by departing users" (02.12.2026): scope all users (required by Entra deletion trigger), priority content customer number and vendor bank details, 11 indicators, pseudonymised usernames, linked to High-severity DLP alerts | Partially implemented | No HR connector, so scoring starts only after account deletion; no role assigned to review alerts; audit log was off; works council agreement and DPIA not in place | Connect HR (resignation date); assign IRM Analyst/Investigator roles (segregation of duties); works council agreement (§ 87(1) No. 6 BetrVG) and DPIA (GDPR Art. 35) |

## Summary
No control is fully implemented yet; all six are **partially implemented**. The technical controls exist, but each lacks either automation (labelling, retention), coverage (DLP on Teams), verification (logging) or governance (approved scheme, works council, roles).

**Priorities**
1. **Logging (A.8.15):** without it, no other control can be evidenced over time.
2. **DLP gaps (A.8.12):** high risk of invoice fraud through leaked bank details.
3. **Governance:** approve the classification scheme and DLP guideline; works council and DPIA before monitoring.

**Lesson:** a gap analysis is only credible if every statement is true, tested and filed under the right control.
