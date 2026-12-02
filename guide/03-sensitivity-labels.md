# Part 3 – Sensitivity labels

**Goal:** a label hierarchy that marks content and encrypts the most sensitive information.

## Step 1 – Design first
| Label | Marking | Encryption | Typical content |
|---|---|---|---|
| Public | – | – | Brochures |
| Internal (default) | Footer "Weser Maschinenbau – Internal" | – | Everyday work |
| Confidential | Footer | – | Customer and vendor data |
| Highly Confidential | Footer + watermark | **Yes** | Board, M&A, drawings for tenders |

Labels are ordered by **priority**: lower in the list = more sensitive.

## Step 2 – Create each label
Purview → **Information Protection → Sensitivity labels → Create a label**
1. Name, display name, **description for users** (tell them *when* to use it).
2. Scope: **Files & other data assets** and **Emails**.
3. **Content marking:** footer text. Paste the exact text; typos end up on every document.
4. For Highly Confidential: **Control access** → assign permissions, e.g. all users in the organisation as **Co-Author**.
5. Create.

⚠️ **Trap:** we first saved Highly Confidential **without** encryption. Check the summary page before creating; you can add it later via **Edit label**.

## Step 3 – Publish the labels
**Publish labels** → choose the labels → users: all → settings:
- **Default label** for documents and emails: *Internal*
- **Require justification** to remove or downgrade a label
Name the policy and submit. It can take up to 24 hours to appear in apps.

## Step 4 – Tenant setting for encrypted files
Enable processing of labelled/encrypted files in SharePoint and OneDrive (Information Protection settings), so search, eDiscovery and DLP can read them.

## Step 5 – Check in Outlook
New email as a test user: the label **Internal** is preselected and the footer is added.

## Key lesson
**A label marks content; it does not stop sharing.** In Part 4, an email labelled *Internal* still went to an external address until DLP was enforced. Labels, DLP and classification each cover a different gap.

## Done when
- [ ] 4 labels, priorities correct, encryption on the highest
- [ ] Label policy published with a default label
- [ ] Label visible in Outlook
