# Part 5 – Retention (German AO/HGB), eDiscovery, audit search

**Goal:** keep records exactly as long as the law requires, then delete them; preserve evidence for Legal.

## Step 1 – Get the periods from Legal
| Record | Law | Period |
|---|---|---|
| Invoices, booking vouchers | § 147 AO, § 257 HGB | **8 years** (since 1.1.2025, BEG IV; before: 10) |
| Business correspondence | § 147 AO, § 257 HGB | 6 years |
| Annual financial statements, books | § 147 AO, § 257 HGB | 10 years |

⚠️ **Trap:** German periods start at the **end of the calendar year**. Purview counts from the **creation date**. An invoice from 15 March 2026 would be deleted 9½ months too early. Fix: add a **one-year buffer** (9/7/11 years) and document why, or use **event-based retention** triggered at year-end close.

## Step 2 – Create retention labels
Purview → **Data Lifecycle Management → Retention labels → Create a label**
1. Name, e.g. `Weser – Buchungsbeleg – 8 Jahre` ⚠️ **names can't be changed later**: choose carefully.
2. Description for users (what and why) and for admins (owner, legal basis, the buffer reason).
3. **Retain items for a specific period** → 9 years → *when items were created* → **delete automatically**.
4. Publishing: *Do nothing* for now. Repeat for the other two.

## Step 3 – Publish
**Publish labels** → all three → Full directory → Static → Exchange, SharePoint, OneDrive, Microsoft 365 Groups → name → Submit. Up to 7 days until users see them.

## Step 4 – Retention policy for Teams
**Policies → Retention policies → New**: Teams chats + channel messages only, **retain 7 years then delete** (chats with suppliers can be business correspondence).

| | Retention label | Retention policy |
|---|---|---|
| Applies to | Single items | Whole locations |
| Use | Specific record types | Baseline |

⚠️ Don't click *Set up billing* banners; pay-as-you-go isn't needed here.

## Step 5 – eDiscovery: departing employee
1. **Role:** Settings → Role groups → **eDiscovery Manager** (not Administrator: a manager sees only own cases).
2. **Case:** eDiscovery → Cases → Create: `WMB-2026-001 – Ausscheiden David Klein`, description with requester and reason.
3. **Hold first:** Hold policies → Create → add David's mailbox and OneDrive → **no query** → Apply.
   ⚠️ **Hold preserves, search finds.** Conditions on a hold turn it into a query-based hold that preserves only matching items.
   ⚠️ A OneDrive only exists after the user's first sign-in; check the location type.
4. **Search:** keywords **one per row** (`Kundennummer`, `Kundendaten`, `Debitor`, `vertraulich`) → run → check statistics and sample.
5. **Review set:** *Add to review set* → new set → wait (Process manager).
   ⚠️ The review set takes **whatever the query is at that moment**. An empty query = everything (data minimisation!). Reconcile counts: search hits vs review set items.
6. **Tag** items *Relevant* / *Nicht relevant* (select the row first).

## Step 6 – Audit search
Purview → **Audit → Search**
- Time range is **UTC**, and the end must be **after** the activity (end at 00:00 today misses today).
- Add a **user** filter: unfiltered searches are limited to 1 at a time, filtered to 10.
- 0 results in a new tenant? Check that auditing is really on (Part 1).

## Done when
- [ ] 3 labels with buffer, published; Teams policy
- [ ] Case, hold (no query), search, review set, tags
- [ ] Audit search returns records
