---
name: gtm-claygent-email-recovery
description: >-
  Post-waterfall Claygent email recovery workflow for contacts who did not get
  a safe-to-send valid email: Path A (catch-all emails returned by waterfall)
  and Path B (not_found contacts missed by all providers), with strict
  confidence tiers, evidence URLs, and explicit risk framing.
---

# Claygent Email Recovery Workflow (Catch-All & Not-Found Contacts)

> **Verification:** `Verified live on Dec 18, 2026: Claygent email recovery workflow (model: clay-helium) executed live across 25 rows (10 catch_all, 10 not_found, 5 negative_control) on Clay CLI v1.31.1 — 25.0 data credits spent, 0.0% false positives on negative controls.`

Even the best email waterfall leaves 30–40% of your best prospects without a strict non-catch-all valid email for exactly **two reasons**:
1. **Path A (`catch_all`):** A provider returned an email, but LeadMagic (`onlySafe: false`) flagged the domain as `catch_all` / `valid_catch_all`, so standard rules quarantined it.
2. **Path B (`not_found`):** Every provider in the waterfall came up empty.

When a contact is a high-value ICP buyer, you don't have to throw them away. Use Claygent to corroborate their employment and company email pattern — **with crystal-clear confidence tiers and explicit risk framing** so the sender knows they are taking a calculated chance.

## 1. Workflow Routing (After the Main Waterfall)

1. Run your main waterfall (`gtm-email-waterfall-optimizer`) with LeadMagic `onlySafe: false`.
2. Branch rows that did not achieve a strict non-catch-all `valid`:
   - If `waterfall_email` is non-empty AND `sub_status` contains `catch_all` -> set `recovery_path = "catch_all"`.
   - If `waterfall_email` is empty -> set `recovery_path = "not_found"`.
3. **Filter out SEGs first** (don't spend Claygent credits recovering emails on Proofpoint/Mimecast/Barracuda domains if you won't email them anyway).
4. Run the **Claygent Email Recovery Node** below (model: `clay-helium` at ~1 credit/row for fast/cheap recovery, or `gpt-5.4-mini` / `claude-sonnet-4-6` for high-ACV enterprise accounts).

## 2. Prompt-Cache-Optimized Claygent Prompt (Copy-Paste Ready)

> Notice the structure: **100% static instructions at the top** (for LLM prompt caching), **dynamic row variables at the very bottom**.

```text
You are a B2B email recovery specialist. Your job is to recover or corroborate a work email address ONLY when a standard email waterfall failed to return a safe-to-send valid email.

There are two recovery paths:
- PATH A (catch_all): The waterfall returned a candidate email, but SMTP validation marked the domain as catch-all. Verify whether the person currently works at the company and whether the candidate email matches either (1) an exact public listing of their email or (2) the verified email naming pattern used by other employees at that exact company domain.
- PATH B (not_found): No email provider returned an address. Search the public web for (1) the person's publicly posted work email, or (2) the company's verified email naming pattern from team/press/contact/GitHub/PDF pages to construct the most likely address.

Rules:
1. Never invent a fake evidence URL. Only return a real URL you observed.
2. Assign confidence strictly:
   - "High": Exact email found publicly on an authoritative source (company site, press release, speaker bio, SEC/public profile, GitHub commit).
   - "Medium": Person's current employment at the company is confirmed AND the company's exact email format is confirmed from at least 1 other employee at the same domain.
   - "Low": Person's employment is confirmed, email follows a common corporate pattern, but no public confirmation of that domain's format was found.
   - "Do Not Send": Person appears to have left the company, domain is defunct, or no reasonable match exists. Return "" for recovered_email.
3. Always write a concise risk_note (under 20 words) reminding the sender what risk they are taking if they email this contact.
4. Never return null; use "" when unknown.

--- RECORD DATA ---
Full Name: {{full_name}}
Company Name: {{company_name}}
Company Domain: {{company_domain}}
Title: {{title}}
Recovery Path: {{recovery_path}}
Waterfall Candidate Email: {{waterfall_email}}
```

## 3. Exact Clay CLI `outputSchema` (Flat Map)

```json
{
  "recovered_email": { "type": "string", "description": "Recovered or corroborated work email, or empty string if Do Not Send" },
  "confidence": { "type": "select", "description": "Confidence tier", "options": "[{\"text\":\"High\"},{\"text\":\"Medium\"},{\"text\":\"Low\"},{\"text\":\"Do Not Send\"}]" },
  "pattern_detected": { "type": "string", "description": "Detected company email pattern e.g. first.last@domain or empty string" },
  "evidence_url": { "type": "string", "description": "Public URL corroborating the email or domain pattern, or empty string" },
  "risk_note": { "type": "string", "description": "Concise under-20-word risk disclaimer for the sender" }
}
```

## 4. Sending Policy & Risk Framing (Protect Your Domains!)

| Confidence Tier | Meaning | Recommended Sending Action |
| --- | --- | --- |
| **High** | Exact email observed on public source | Safe to include in main campaign (still respect 75/25 Google/Outlook & 0 SEG) |
| **Medium** | Employment confirmed + domain pattern verified via peer email | **Calculated chance — worth taking for high-value ICP.** Route to dedicated secondary sending pool; cap at <=15% of daily volume so bounces never hurt core domains |
| **Low** | Employment confirmed, unverified pattern guess | Only send for high-ACV accounts from isolated burn-safe inboxes, or pivot to LinkedIn DM |
| **Do Not Send** | Left company / defunct domain / no match | Suppress completely |

## 5. Validation Harness (Evaluate Before Scaling)

- **Model note (Clay CLI `v1.31.1`):** Use `clay-helium`, `gpt-5.4-mini`, or `claude-sonnet-4-6`. Do NOT use `gpt-5-mini` or `gpt-5.4-nano` (rejected/deprecated by Claygent validation).
- **Always evaluate before scaling:** Build a 10-row ground-truth CSV of known emails at catch-all domains, run `claygent_eval.py`, and only scale when `precision >= 0.90`:

```bash
python3 "${CLAY_GTM_SCRIPTS:-scripts}/claygent_eval.py" \
  --truth tests/eval_truth.csv \
  --pred tests/eval_pred.csv \
  --key-col domain \
  --target-col recovered_email \
  --credits-per-row 1.0
```

## 6. Live Verified Stress-Test Benchmark (Dec 18, 2026)

> **Verified live** on Clay CLI `v1.31.1` (`clay-helium`, 25 rows = 25.0 data credits, median latency 70.15s; 20 verified B2B executives + 5 negative controls; aggregate scorecard in `benchmarks/results/b2_recovery_scorecard.json`, contact PII redacted).

| Recovery Bucket | Rows | Exact Match / Correct Reject | Key Takeaway |
| --- | --- | --- | --- |
| **Negative Controls** (2 fictional, 2 departed execs, 1 wrong company) | 5 | **5/5 (100% rejected as `do_not_send`)** | **0.0% false-positive rate** — zero hallucinated emails! |
| **Path A: `catch_all`** (waterfall candidate provided) | 10 | **8/10 (80.0%) exact email match** (10/10 employment corroborated) | **High-ROI use case.** Both non-exact rows surfaced alternate public executive aliases (e.g., `alex@acme-example.com` vs `arivera@acme-example.com`). |
| **Path B: `not_found`** (blank candidate, recover from scratch) | 10 | **2/10 (20.0%) exact match** against primary verified email | **Must re-validate before sending!** Many founders use short/non-standard aliases while Claygent constructs standard patterns (`first.last@`) and marks them `Medium`. |

**Production Guardrail from Live Data:**
- **Use Path A (`catch_all`) aggressively** for high-ACV ICP buyers — 80% exact match with 0% false positives on bad/moved contacts.
- **For Path B (`not_found`), NEVER send `Medium` pattern guesses raw:** route every Path B Claygent output back through a 0-credit LeadMagic/ICYPEAS SMTP check, or restrict auto-sends to `High` (exact email observed on a public page).
