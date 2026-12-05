# Evidence register – Weser Maschinenbau GmbH

| ID | Control | Evidence | Type | Source | Date | Owner | Integrity (SHA-256) | Stored in |
|---|---|---|---|---|---|---|---|---|
| EV-1004-01 | ISO/IEC 27001:2022 A.8.12 Data leakage prevention | DLP configuration export (policies and rules) – v1, superseded by v2, kept for history | System-generated | Security & Compliance PowerShell (`Get-DlpCompliancePolicy`, `Get-DlpComplianceRule`) | 01.12.2026 16:22 | K. Asare Gavor | 12f610ba00a06f872cef173b60d3938bd96a4408df5f078e287dff24049f5de8 | Compliance Manager (action evidence), repo `evidence/` |
| EV-1004-01 v2 | A.8.12 | DLP configuration export after CHG-0001 (adds GenerateAlert, incident report, rule change time) | System-generated | Security & Compliance PowerShell | 01.12.2026 16:37 | K. Asare Gavor | 9d38e08ee372c7d4e813626271e88bdfc0e0b0d6401eae4ba88cefc4a8c236b4 | Compliance Manager (next to v1), repo `evidence/` |
| EV-1004-02 | A.8.12 | DLP test protocol T1–T6 with deviations F1–F3 ([file](EV-1004-02_DLP-test-protocol.md)) | Record of activity | Tests in Outlook / OneDrive as Anna Weber | 01.12.2026 | K. Asare Gavor | – | Draft, sign-off pending |
| EV-1004-03 | A.8.12 | DLP guideline WMB-ISMS-GL-012 v0.9 ([file](EV-1004-03_DLP-guideline.md)) | Approved document | – | 01.12.2026 | K. Asare Gavor | – | Draft, approval pending |
| EV-1004-04 | A.8.12 | DLP alert / incident report | System report | Purview DLP alerts, Activity explorer | – | – | – | Planned (waiting for audit log) |

## Change records
| ID | Change | Reason | Requested / implemented | Date | Verified |
|---|---|---|---|---|---|
| CHG-0001 | Added incident report email (`GenerateIncidentReport` = asare@gavor.onmicrosoft.com, content Default) to rule "Vendor bank details shared externally" | Align configuration with the DLP incident runbook (email for High severity) | K. Asare Gavor | 01.12.2026 16:34 | `Get-DlpComplianceRule`: WhenChanged 01.12.2026 16:34:09 |
| CHG-0003 | Proposed: turn on processing of encrypted sensitivity-labelled files in SharePoint/OneDrive (Office for the web) | Word on the web cannot open encrypted files ("protected by IRM"); found 05.12.2026 | Open – decision pending | – | – |
| CHG-0004 | Removed `AuthenticatedUsers` from the encryption rights of label "Sensitive HR information"; only hrteam@… (Co-Author) remains | Label granted access to any Microsoft account, so the HR-only restriction had no effect (found by PowerShell export, not visible in the portal summary) | K. Asare Gavor | 05.12.2026 14:33 | `Get-Label` LabelActions → rightsdefinitions = hrteam only |

**Rules:** one ID per piece of evidence; system-generated evidence first; record date, owner and hash; redact personal data the auditor does not need.
