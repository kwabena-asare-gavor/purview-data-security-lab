# Part 2 – Custom sensitive information types (SITs)

**Goal:** Purview recognises Weser's own sensitive data: vendor bank details, customer numbers, drawing numbers.

## The decision guide: which classifier?
Ask four questions before you build anything:
1. **What data?** (e.g. IBAN of a vendor)
2. **Fixed format?** Yes → SIT. Free text (contracts, CVs) → trainable classifier. A known list of exact values → exact data match. A standard form → document fingerprint.
3. **Standard format with a checksum?** (IBAN, credit card) → use a **Function** (e.g. `Func_iban`). Your own format (KD-12345) → **Regex**.
4. **What nearby words confirm it?** → **Keyword list** as supporting element (e.g. *Kreditor, Bankverbindung*).

Then **test**.

## Step 1 – Prepare test data
Create a text file with **positive** and **negative** samples:
```
Should match:   ZN-482913 | Kundennummer: KD-10045 | Lieferant … IBAN: DE89 3704 0044 0532 0130 00
Should NOT match: XKD-100456 | ZN-12345 | DE00 0000 0000 0000 0000 00
```

## Step 2 – Create a SIT with a regex (customer number)
Purview → **Information Protection → Classifiers → Sensitive info types → Create sensitive info type**
1. Name: `Weser Customer Number`
2. **Create pattern** → confidence **High** → primary element **Regular expression**: `KD-\d{5}`
3. Supporting element **Keyword list**: `Kundennummer, Debitor, Kunde, customer number` (check the spelling!)
4. Character proximity: **300**
5. Create.

**Word match vs string match:** use *word match* for whole words. Purview wraps regexes in boundaries like `(?:^|[\s,;:\(\)\[\]"'])(...)(?:$|[\s,;:\(\)\[\]"']|\.\s|\.$)`. You don't need to memorise it; it just means "not part of a longer word", which is why `XKD-100456` does not match.

## Step 3 – SIT with a function (vendor bank details)
Same wizard, name `Weser Vendor Bank Details`:
- Primary element: **Function** → `Func_iban` (validates the IBAN checksum, so `DE00 0000…` is rejected)
- Supporting keywords: `Lieferant, Kreditor, Bankverbindung, Lieferantenstammdaten`
- Confidence **High** when primary + supporting are found

## Step 4 – Drawing number
`ZN-\d{6}` with keywords `Zeichnung, drawing, CAD`.

## Step 5 – Test every SIT
Open the SIT → **Test** → upload the test file. Compare with your expected list.

⚠️ **Traps from this lab**
- **Typos in keywords** (*Kundenummer*, *numnber*) made the test miss matches: a **false negative**. Found only because we tested.
- **Proximity:** supporting keywords more than 300 characters away don't count.
- **Do a deliberate failure test:** change a regex to something wrong (e.g. `\d{7}`) and confirm the test fails. If it still "passes", your test isn't testing anything.

## Done when
- [ ] 3 SITs, each tested with positive and negative samples
- [ ] Test results documented (expected vs actual)
