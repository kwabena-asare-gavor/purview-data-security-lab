# DLP Incident Runbook – Weser Maschinenbau GmbH

**Owner:** Data Security Analyst (Microsoft Purview)
**Applies to:** alerts from the DLP policies *Vendor Bank Details – External Sharing* and *Drawing Numbers – External Sharing*
**Review:** every 6 months, or after any High-severity incident

---

## 1. Detect
Alerts arrive from:
- Microsoft Purview → Data Loss Prevention → **Alerts** (primary queue)
- Microsoft Defender XDR → **Incidents** (same alert, visible to the SOC)
- Email notification to the DLP admin group (High severity only)

Target: every alert is picked up within **1 business day**; High severity within **4 hours**.

## 2. Triage – true positive or false positive?
Collect the facts first:
- **Who:** user, department, role
- **When:** timestamp of the event
- **Where to:** destination address or domain, location (email, SharePoint, OneDrive, Teams)
- **What:** policy, rule, sensitive information type, confidence level, number of matches

Then decide:
- **Is the content really sensitive?** Open the matched content (Activity explorer / alert details). A real IBAN with vendor master data → true positive. Test data or a number that only looks similar → false positive.
- **Is there a business reason?** Is the recipient a known supplier or bank? Ask the user's line manager or Finance, not only the user.
- **Mistake or intent?** First event and plausible explanation → likely a mistake. Repeated events, personal addresses (gmail, yahoo), or an employee who is leaving → possible insider risk.
- **Was an override used?** Read the business justification and check whether it is plausible.

> Note: triage of an alert decides **true positive vs false positive**. A **false negative** is data that left *without* an alert, so it is found through testing, Activity explorer reviews or reported incidents, not through the alert queue.

## 3. Classify severity
| Severity | Example |
|---|---|
| Low | False positive, or blocked with no data leaving |
| Medium | Drawing shared externally with a weak or missing justification |
| High | Vendor bank details or personal data left the company, repeated events, or a departing employee |

## 4. Contain
- Confirm the block worked (enforce mode) or recall the message if possible
- If a file was shared: remove the sharing link, revoke access
- If the account may be compromised: hand over to the SOC immediately (reset password, revoke sessions)

## 5. Investigate
- Activity explorer and Audit log: other events by the same user in the last 30 days
- Defender XDR: suspicious sign-ins or endpoint alerts for the same user
- For departing employees: check with HR and consider Insider Risk Management

## 6. Escalate
| Situation | Escalate to |
|---|---|
| Compromised account or attack indicators | SOC |
| Intentional misuse by an employee | Line manager, HR |
| Personal data may have left the company | Data Protection Officer (GDPR Art. 33: authority notified within **72 hours** of becoming aware) |
| Vendor bank details changed or sent externally | Finance (check for invoice fraud before any payment) |
| Legal hold or evidence needed | Legal (eDiscovery case) |

## 7. Close and learn
- Set alert status to **Resolved** with a short note: classification, actions, outcome
- False positive → tune the sensitive information type or rule, then re-test
- True positive by mistake → short user coaching, consider more training
- Record the case in the monthly KPI report (alerts, true/false positives, overrides, time to resolve)
