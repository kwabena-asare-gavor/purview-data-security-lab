# EV-1004-03 – Guideline: Handling of Vendor Bank Details and Engineering Drawings (DLP)

| | |
|---|---|
| **Document ID** | WMB-ISMS-GL-012 |
| **Version** | 0.9 (draft for approval) |
| **Owner** | Data Security Analyst |
| **Approved by** | (Head of IT Security / CISO), pending |
| **Applies to** | All employees, contractors and systems of Weser Maschinenbau GmbH using Microsoft 365 |
| **Related** | ISO/IEC 27001:2022 A.5.12, A.5.13, A.8.12; GDPR Art. 5(1)(f), Art. 32; DLP incident runbook |
| **Review** | Annually, or after a High-severity incident |

## 1. Purpose
Prevent leakage of vendor bank details (invoice-fraud risk) and engineering drawings (intellectual property) while allowing legitimate collaboration with suppliers.

## 2. Classification
| Information | Identified by | Sensitivity label |
|---|---|---|
| Vendor bank details | Custom SIT "Weser Vendor Bank Details" (IBAN with checksum + supporting keywords) | Confidential or higher |
| Engineering drawings | Custom SIT "Weser Drawing Number" (ZN-xxxxxx) | Confidential |

## 3. Rules
1. **Vendor bank details must not be sent or shared outside Weser** by email, OneDrive, SharePoint or Teams. Changes to vendor bank details are submitted only through the ERP vendor master process.
2. **Engineering drawings may be shared with suppliers** if there is a business need. Users must give a business justification when the policy tip asks for it.
3. Users must not try to bypass controls (e.g. images of documents, private email, renaming numbers).

## 4. Technical enforcement
| Policy | Locations | Action | Exception |
|---|---|---|---|
| DLP – Vendor Bank Details – External Sharing | Exchange, SharePoint, OneDrive, Teams | Block external sharing, severity High, alert + incident email | None |
| DLP – Drawing Numbers – External Sharing | Exchange, SharePoint, OneDrive, Teams | Block external sharing with override, severity Medium, alert | Override with business justification |

## 5. Exception process
- Permanent exceptions (e.g. a supplier portal) are requested in writing, approved by the data owner and IT Security, time-limited (max. 12 months) and recorded in the exception register.
- Overrides with justification are reviewed monthly by the Data Security Analyst; implausible justifications are escalated to the line manager.

## 6. Incident handling
DLP alerts are handled according to the DLP incident runbook (triage, containment, escalation to SOC, HR, DPO and Legal). Possible personal data breaches are reported to the DPO immediately (GDPR Art. 33: 72 hours).

## 7. Monitoring and KPIs
Monthly report: number of matches, blocks, overrides, false positives, time to resolve alerts.

## 8. Employee rights and co-determination
Monitoring of user activity is performed only for the purposes in this guideline, with pseudonymisation where possible, and subject to the works council agreement (§ 87(1) No. 6 BetrVG) and a DPIA (GDPR Art. 35).

## 9. Version history
| Version | Date | Change | Author |
|---|---|---|---|
| 0.9 | 01.12.2026 | Initial draft after DLP rollout and CHG-0001 | K. Asare Gavor |
