# Hands-on guide: Microsoft Purview data security, step by step

This guide lets you rebuild the whole lab yourself. Each part has the steps, the settings to use, what you should see, and **the traps** we ran into, because the traps teach more than the happy path.

**Scenario:** Weser Maschinenbau GmbH, a fictional German manufacturer. Risks: invoice fraud through leaked vendor bank details, loss of engineering drawings, a departing salesperson taking customer data.

| Part | Topic | Time |
|---|---|---|
| [1](01-tenant-setup.md) | Tenant, users, roles, audit | 1 h |
| [2](02-data-classification.md) | Custom sensitive information types (SITs) | 2 h |
| [3](03-sensitivity-labels.md) | Sensitivity labels | 1.5 h |
| [4](04-dlp.md) | Data loss prevention: simulate, test, enforce | 3 h + waiting |
| [5](05-retention-ediscovery.md) | Retention (AO/HGB), eDiscovery, audit search | 2.5 h |
| [6](06-compliance-manager.md) | Compliance Manager, evidence, gap analysis | 3 h |
| [7](07-insider-risk.md) | Insider risk management (German context) | 1 h |
| [8](../07-powershell-automation/README.md) | PowerShell: department labels, evidence export, offboarding | 2 h |

## Before you start
- A **Microsoft 365 E5 trial** (Admin center → Marketplace). It is free for one month. **Set a reminder to turn off recurring billing** before it ends.
- Use **fictional test data only**. Never put real IBANs, customer data or passwords into a test tenant, a screenshot or a chat.
- Expect **waiting times**: policy sync (up to 1 h), file indexing (minutes to hours), audit log (up to 24 h), Compliance Manager (up to 24 h). Plan other work for these gaps.
- Keep a **findings log** from day 1. Every surprise is a finding.

## Five principles you will see in every part
1. **Verify, don't assume.** A green banner is not proof. Reload, export, test.
2. **Right tool for the job.** SITs classify, labels mark and encrypt, DLP prevents, insider risk detects, retention keeps or deletes.
3. **Test both ways.** Positive samples (should match) and negative samples (should not), and test with the right identity.
4. **Simulate, then enforce in stages.** Highest risk first.
5. **Evidence like an auditor.** System-generated first, screenshots last; documentation must match configuration.
