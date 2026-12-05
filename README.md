# Microsoft Purview Data Security Lab

Hands-on portfolio project: implementing and evidencing data security controls in Microsoft Purview for a fictional German manufacturer, **Weser Maschinenbau GmbH** (Bremen, Microsoft 365 E5 test tenant).

**Author:** Kwabena Asare Gavor – IT GRC / Data Security
**Focus:** data classification, sensitivity labels, DLP, retention, eDiscovery, compliance evidence (ISO/IEC 27001:2022, GDPR, German AO/HGB)

## Learn it yourself
A step-by-step **[hands-on guide](guide/README.md)** walks through every part of this lab, including the traps and how to avoid them.

## Projects

| # | Project | What was built | Key findings |
|---|---|---|---|
| 1 | [Tenant setup](01-tenant-setup/) | Test users per department, least-privilege admin roles, unified audit log | Audit must be enabled on day 1; reporting depends on it |
| 2 | [Data classification](02-data-classification/) | 3 custom sensitive information types (vendor bank details with IBAN checksum, customer number, drawing number), positive/negative tests | Typos in keywords cause false negatives; tested with a deliberate failure |
| 3 | [Sensitivity labels](03-sensitivity-labels/) | Label hierarchy, content marking, encryption, default label | A label marks content but does not stop sharing |
| 4 | [Data loss prevention](04-dlp/) | 2 DLP policies (hard block vs override with justification), simulation → staged enforcement, incident runbook | Email blocked instantly; OneDrive allowed external access before the file was scanned |
| 5 | [Retention & eDiscovery](05-retention/) | AO/HGB retention labels (8/6/10 years) with buffer, Teams baseline, legal hold, search, review set, audit search | Purview counts from creation date, German law from year-end; an empty search query returns everything |
| 6 | [Compliance, evidence & insider risk](06-compliance-insider-risk/) | ISO/IEC 27001:2022 assessment, A.8.12 evidenced with system-generated exports, evidence register, change record, [gap analysis](06-compliance-insider-risk/gap-analysis.md), insider risk policy for departing users | Runbook did not match configuration (fixed via CHG-0001); audit log found off; tool forced all-user scope for insider risk |
| 7 | [PowerShell automation](07-powershell-automation/) | Scripts for department groups, group-scoped encrypted labels, publishing, evidence export with SHA-256 and automatic checks, offboarding with log; HR label case study | PowerShell export showed the HR label also granted **AuthenticatedUsers** (any Microsoft account) – fixed via CHG-0004; portal summary did not show it |

## Control lifecycle demonstrated (ISO/IEC 27001:2022 A.8.12)
Requirement → design → implementation → test (passed / failed / not tested, honestly recorded) → system-generated evidence with SHA-256 hash → gap found → managed change → re-verification → evidence register.

## Evidence
See [evidence register](06-compliance-insider-risk/evidence/evidence-register.md): configuration exports, test protocol, DLP guideline, change records.

## Notes
- All data is fictional test data. Tenant identifiers are removed from screenshots.
- Built with a Microsoft 365 E5 trial in December 2026.
