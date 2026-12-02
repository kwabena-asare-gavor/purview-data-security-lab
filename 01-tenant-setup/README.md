# Project 1 – Tenant Setup & Governance

**Scenario:** Weser Maschinenbau GmbH (fictional) is a mid-sized machinery manufacturer in Bremen running Microsoft Dynamics 365 Business Central and Microsoft 365. Its most sensitive data is engineering IP (CAD drawings), customer and vendor master data (including bank details) and employee data. Before any data protection controls can be built, the tenant needs licensed users, audit logging and a least-privilege admin model.

**My role:** Information Security / GRC Analyst

**Environment:** Microsoft 365 E5 trial tenant (Microsoft 365 admin center, Microsoft Purview portal)

---

## Lab 1.1 – Licences and users

Assigned Microsoft 365 E5 to the admin account and created four business users. Each user has a licence but **no administrator role**.

| User | Department | Purpose in later labs |
|---|---|---|
| Anna Weber | Finance | Handles vendor bank details and invoices (DLP tests) |
| Ben Fischer | HR | Handles employee personal data (GDPR scenarios) |
| Clara Schulz | Compliance | Compliance officer, Purview administrator |
| David Klein | Sales | Departing employee with access to customer lists and drawings (insider risk scenario) |

![Admin E5 licence](screenshots/01-admin-e5-licence.png)
![All users licensed](screenshots/06-active-users-all-e5.png)

**Note:** One username was corrected after creation (Fescher → Fischer). Microsoft 365 kept the old address as an alias, so mail sent to the old address is still delivered.

## Lab 1.2 – Audit logging

Enabled unified audit logging in Microsoft Purview so that user and admin activity is recorded from day one.

| Before | After |
|---|---|
| ![Before](screenshots/07-audit-before-enabling.png) | ![After](screenshots/08-audit-recording-enabled.png) |

**Why it matters:** DLP alert investigation, insider risk management, eDiscovery and breach investigations all depend on the audit log. Activity that was not recorded cannot be investigated later. It also supports GDPR's accountability principle and the logging requirements in NIS2 for companies in scope.

## Lab 1.3 – Least-privilege Purview roles

Added the compliance officer (Clara Schulz) to the built-in **Compliance Administrator** role group in Purview instead of giving her Global Administrator.

![Compliance Administrator role group](screenshots/09-compliance-admin-clara.png)

**Why not Global Administrator?** Global Admin can change everything in the tenant (users, security settings, billing, and other admin roles). A compliance officer only needs to manage Purview policies. Giving her only the role she needs reduces the damage if her account is compromised, supports separation of duties, and keeps access auditable (ISO/IEC 27001 Annex A 5.15 Access control, 5.18 Access rights, 8.2 Privileged access rights).

---

## Skills demonstrated
- Microsoft 365 user and licence administration
- Enabling and verifying Microsoft Purview Audit
- Role-based access control (RBAC) in Microsoft Purview
- Applying least privilege and separation of duties

## Lessons learned
- In a new tenant, the admin center user list can lag behind changes: a newly assigned licence showed as "Unlicensed" until the list was refreshed.
- Screenshots of the Purview portal URL expose the tenant ID, so crop the address bar before publishing.
