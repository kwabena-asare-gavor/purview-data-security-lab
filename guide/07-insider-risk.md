# Part 7 – Insider risk management (with the German context)

**Goal:** detect data theft by a departing employee, in a way that respects employee privacy.

## Before you click anything (Germany)
Insider risk monitors employee behaviour. In Germany:
- The **works council** has a co-determination right for systems that can monitor behaviour (**§ 87(1) No. 6 BetrVG**). Agree a works agreement: purpose, scope, data, who may see what.
- A **DPIA** with the DPO (**GDPR Art. 35**).
- **Privacy by design** (Art. 25): pseudonymisation, narrow purpose, role separation.

**Insider risk detects and scores; it doesn't block.** Blocking is DLP's job.

## Step 1 – Settings
Insider Risk Management → **Settings**
1. **Analytics:** leave **off**. It scans all users; only with works council agreement.
2. **Privacy:** **Show pseudonymized versions of usernames** (default).
3. **Policy indicators → Office indicators:** only what matches data theft:
   - Sharing SharePoint files / folders / sites with people outside the organisation
   - Downloading content from SharePoint and **OneDrive**
   - Sending email with attachments to recipients outside the organisation, **to free public domains**, **to self**
   - Teams messages containing sensitive info types
   Leave deletion indicators off (sabotage, not theft).
4. **DLP alert indicators:** add your DLP policies. ⚠️ Only **High**-severity DLP alerts raise the score.
5. Save.

⚠️ Don't click *Get started* on pay-as-you-go indicator banners.

## Step 2 – Create the policy
**Policies → Create policy** (not a quick policy: quick policies apply to everyone with preset settings).
1. Template **Data theft → Data theft by departing users**.
2. Name and description (requester, case number, purpose).
3. Users: ideally the specific user…
4. **Content to prioritize:** your SITs (customer number, vendor bank details).
5. **Triggering event:**
   - *HR data connector* (recommended: triggers on the **resignation date**, before the theft happens) – needs a connector.
   - *User account deleted from Entra ID* – available without a connector, but **requires scope = all users**.
6. Indicators and thresholds: defaults from your settings → review → Submit.

⚠️ **Traps from this lab**
- Without an HR connector, the Entra trigger forced **all users** into scope. We documented this as a **deviation** (users are only scored after account deletion, pseudonymised) and **updated the description to match the configuration**.
- Account deletion happens **after** the person has left. Connect HR as a priority.
- The policy page warned that the admin can't **view alerts**: creating policies and reviewing alerts are separate roles (*Insider Risk Management Analysts / Investigators*). That's segregation of duties.

## Done when
- [ ] Settings: analytics off, pseudonymised, minimal indicators, DLP link
- [ ] Policy healthy, deviations documented
- [ ] Open items listed: HR connector, alert roles, works council, DPIA
