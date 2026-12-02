# Project 3 – Sensitivity Labels

**Scenario:** Weser Maschinenbau GmbH (fictional) needs a simple way for staff to see and control how sensitive a document or email is, and to protect engineering IP even when files leave the company.

**Goal:** Design a label taxonomy, configure content marking and encryption, and publish the labels to all employees.

**Environment:** Microsoft Purview portal → Information Protection → Sensitivity labels

---

## Label design

| Priority | Label | Used for | Protection |
|---|---|---|---|
| 0 | Public | Brochures, website text | None |
| 1 | Internal | Normal internal work (default label) | Footer: "Weser Maschinenbau – Internal" |
| 2 | Confidential | Customer lists, vendor bank details | Footer + diagonal watermark |
| 3 | Highly Confidential | CAD drawings, engineering IP | Footer + watermark + **encryption** (all employees: co-author rights) |

**Design principles:**
- Four labels only, so users can choose correctly without training on a long list.
- Priority increases with sensitivity. Purview uses priority to detect a "downgrade" and to decide which label wins when several auto-labelling rules match.
- Content marking makes the classification visible on the document itself; a watermark survives screenshots, a footer can be cropped.
- Encryption protects the file, not the location: a drawing emailed outside the company cannot be opened by anyone outside the organisation.

![All labels with priority](screenshots/05-all-labels-priority.png)

## Lab 3.2–3.5 – Creating the labels

| Label | Review page |
|---|---|
| Public | ![Public](screenshots/01-label-public-review.png) |
| Internal | ![Internal](screenshots/02-label-internal-review.png) |
| Confidential | ![Confidential](screenshots/03-label-confidential-review.png) |
| Highly Confidential | ![Highly Confidential](screenshots/04-label-highly-confidential-review.png) |

### Encryption permissions: a design decision

| Preset | Rights | Fit for Weser |
|---|---|---|
| Viewer | View only | Final drawings sent for review |
| Reviewer | View, edit, reply; no print or copy | Sensitive drafts |
| Co-Author / Editor | All except changing protection | **Chosen**: engineers need to edit and print |
| Co-Owner | Full control incl. removing protection | Owners / IT admins only |

Co-author rights balance security and usability. A stricter option (Reviewer) would block printing and copying, and should be agreed with the business.

### Tenant setting for encrypted labels

Purview showed that processing of encrypted files in SharePoint and OneDrive was not turned on. Without it, encrypted files cannot be co-authored in Office for the web and are not searchable. I turned it on as part of introducing an encryption label.

## Lab 3.6 – Label publishing policy

| Setting | Value |
|---|---|
| Name | Weser Label Policy – All Employees |
| Labels | Public, Internal, Confidential, Highly Confidential |
| Published to | All accounts |
| Default label (documents and emails) | Internal |
| Downgrade or removal | Requires a justification (recorded in the audit log) |

![Label policy](screenshots/06-label-policy-all-accounts.jpg)

**Why a default label:** nothing stays unlabelled, so DLP and reporting always have a classification to work with. Requiring justification for downgrades discourages users from removing protection and creates an audit trail.

---

## Quality checks during the build
- **Footer typo caught on the review page:** "Wser machinenbau -Internal" would have been printed on every internal document. Corrected to "Weser Maschinenbau – Internal". Lesson: prepare marking text in advance and paste it.
- **Encryption missing:** the first version of Highly Confidential showed *Access control: None*. Caught on the review page and corrected before use.
- **Scope check:** the wizard review page showed "Exchange email – 1 account", which looked like a single user. The saved policy details confirm **All accounts**. Lesson: verify the saved policy, not only the wizard summary.

## Skills demonstrated
- Designing a sensitivity label taxonomy and priority order
- Configuring content marking (footer, watermark) and encryption permissions
- Publishing labels with default labels and downgrade justification
- Reviewing configuration before and after saving

## Next
Labels can take up to 24 hours to appear in Office apps. Next steps: test the labels in Word and Outlook as a business user, then configure auto-labelling using the custom sensitive info types from Project 2.
