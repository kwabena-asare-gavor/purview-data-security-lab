# Project 2 – Data Classification with Sensitive Information Types

**Scenario:** Weser Maschinenbau GmbH (fictional) runs Microsoft Dynamics 365 Business Central. ERP data does not stay in the ERP: staff export customer lists to Excel, attach CAD drawings to emails and share vendor bank details in Teams. Before this data can be protected, Microsoft Purview must be able to **recognise** it.

**Goal:** Teach Purview to detect the company's most sensitive data using built-in and custom Sensitive Information Types (SITs), and prove the detection works with test data.

**Environment:** Microsoft Purview portal → Information Protection → Classifiers → Sensitive info types

---

## My classification decision guide

When I'm shown a new kind of sensitive data, I work through four questions:

| # | Question | Decision |
|---|---|---|
| 1 | What exactly is the sensitive data? | Name the data element (e.g. vendor IBAN) |
| 2 | Does it have a fixed format? | Yes → **SIT**. No (e.g. contracts, CVs) → **trainable classifier**. Exact known values → **EDM**. Standard form → **fingerprint** |
| 3 | Is it a standard number with a checksum, or our own format? | Standard → Microsoft **function** (e.g. `Func_iban`). Own format → **regular expression** |
| 4 | What appears nearby as proof? | **Keyword list** (or a second regex) as supporting evidence |

Then: **test with sample data before using it in a policy.**

---

## Lab 2.1 – Built-in IBAN type

Reviewed Microsoft's built-in *International Banking Account Number (IBAN)* SIT.

- Primary element: `Func_iban`, a Microsoft function that validates the IBAN **checksum**, not just the format
- Confidence: High
- Character proximity: 300

![Built-in IBAN](screenshots/01-builtin-iban-details.png)

**Takeaway:** For data with a checksum (IBAN, credit cards), use Microsoft's functions. A plain regex would also accept fake numbers.

## Lab 2.2 – Custom SIT: Weser Drawing Number (engineering IP)

| Setting | Value |
|---|---|
| Primary element | Regular expression `ZN-\d{6}` (Word match) |
| Supporting element | Keyword list: Zeichnungsnummer, Zeichnung, drawing number, CAD, Konstruktion |
| Confidence | High |
| Proximity | 300 characters |

![Review](screenshots/02-custom-sit-review.jpg)

**Why Word match:** it adds boundaries around the pattern so only complete drawing numbers match, not part of a longer string. This reduces false positives.

## Lab 2.3 – Custom SIT: Weser Customer Number (Business Central)

| Setting | Value |
|---|---|
| Primary element | Regular expression `KD-\d{5}` (Word match) |
| Supporting element | Keyword list: Kundennummer, Kunde, Debitor, Customer number, Business Central |
| Confidence | High |

![Review](screenshots/04-custom-sit-customer-review.png)

## Lab 2.5 – Custom SIT: Weser Vendor Bank Details (vendor registration)

Combines a standard number with company context to detect vendor master data, which is a target for invoice fraud and fake bank-change requests.

| Setting | Value |
|---|---|
| Primary element | Function `Func_iban` (checksum-validated) |
| Supporting elements | Keyword list: Lieferant, Kreditor, Bankverbindung, Lieferantenstammdaten, vendor, supplier · Regex `HR[AB]\s?\d{3,6}` (commercial register number) |
| Confidence | High |

![All custom SITs](screenshots/05-custom-sits-list.png)

---

## Lab 2.4 – Testing with sample data

I wrote a test file ([weser-test-data.txt](test-files/weser-test-data.txt)) containing fictional values that **should** match and values that **should not**.

| SIT | Should match | Should NOT match | Result |
|---|---|---|---|
| Drawing Number | ZN-482913, ZN-100245 | ZN-12345 (5 digits) | ✅ 2 matches at High, invalid number ignored |
| Customer Number | KD-10045, KD-20871 | XKD-100456 | ✅ 2 matches at High, invalid number ignored |
| Vendor Bank Details | DE89 3704 0044 0532 0130 00 | DE00 0000 0000 0000 0000 00 (fails checksum) | ✅ 1 match at High, fake IBAN rejected |

![Drawing number test](screenshots/06-test-drawing-number.png)
![Vendor bank details test](screenshots/10-test-vendor-bank-details.png)

### Finding: a typo silently weakened detection

The first Customer Number test found both numbers, but **"Kundennummer" was not listed as supporting evidence**, even though it appears right before KD-10045 in the test file.

| Before | Investigation | After |
|---|---|---|
| ![Before](screenshots/07-test-customer-number.png) | ![Typos](screenshots/08-finding-keyword-typos.png) | ![After](screenshots/09-test-customer-number-after-fix.png) |

Opening the keyword list showed two typos: `Kundenummer` (missing an *n*) and `Customer numnber`. After correcting them and re-testing, "Kundennummer" appeared as evidence.

**Lesson:** the match still "worked", so without testing this would never have been noticed. In a real deployment, a weak keyword list means lower confidence and missed matches in DLP policies.

### Observation: proximity works across lines

For ZN-482913, Purview listed "CAD" and "drawing number" as evidence, words that are on the *next line* of the test file. The 300-character proximity window looks around the number regardless of line breaks. A wide window catches more real matches but can pick up unrelated keywords, so it should be tuned for the type of document.

### Lab 2.6 – Deliberate failure test

To practise troubleshooting, I changed the drawing number regex from `ZN-\d{6}` to `ZN-\d{7}` and re-ran the test.

| Expected | Actual | Failure type | Cause | Fix |
|---|---|---|---|---|
| 2 matches | 0 matches | False negative | Regex required 7 digits; drawing numbers have 6 | Changed back to `\d{6}`, re-tested: 2 matches at High |

| Broken | Fixed |
|---|---|
| ![Failed](screenshots/11-failed-test-regex-7-digits.png) | ![Fixed](screenshots/12-fixed-test-regex-6-digits.png) |

**Lessons:**
- If the **primary element** does not match, keywords cannot rescue the detection. Supporting elements only raise confidence for an existing match.
- In real life this happens when a numbering format changes (e.g. drawing numbers move from 6 to 7 digits). DLP then silently stops protecting new data, so custom SITs need periodic review and re-testing.

---

## Skills demonstrated
- Choosing between built-in SITs, custom SITs, functions, regular expressions and keyword lists
- Building custom SITs with primary and supporting elements, confidence levels and proximity
- Using Word match to reduce false positives
- Testing SITs with positive and negative sample data
- Troubleshooting detection results (test → investigate → fix → re-test)

## Notes
- Keyword lists can be shared between SITs; editing one updates it everywhere it is used. Check dependencies before changing a shared list.
- All data in this project is fictional.
