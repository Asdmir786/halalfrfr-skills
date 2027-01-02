---
name: gtm-email-waterfall-optimizer
description: >-
  Reorganize any Clay work-email waterfall for minimum credit cost and maximum
  deliverable coverage: opt-in Top-3 free corporate email permutations (with
  strict catch-all abort guardrails), cheapest-first providers <=1.0 credit,
  FullEnrich (1.5 cr) cap, and free MX-aware validation (LeadMagic default,
  ICYPEAS 1-flag swap, or Listmint 0.5 cr max-accuracy option).
---

# Reorganized Clay Work Email Waterfall Optimizer

> **Verification:** `Verified: Clay CLI v1.31.1 live action catalog & output schemas checked for LeadMagic (0 cr + MX + onlySafe), ICYPEAS (0 cr + MX enum), Listmint (0.5 cr, no MX), and FullEnrich (1.5 cr). Simulator calibrated with realistic 32% B2B catch-all & 6% churn rates.`

Clay's default email waterfall leaves massive money on the table: it puts expensive providers ahead of cheap ones, pays 0.1 credits/call for validation, and lets 2–10 credit providers burn your balance. Follow this exact architecture instead.

> **Principle-based ordering (no baked-in proprietary rankings):** Always order providers strictly from **cheapest to most expensive** based on Clay's current live credit cost (`python3 scripts/clay_fast.py search work-email` or `~/.clay-gtm-pack/scripts/clay_fast.py`), cap standard providers at **<= 1.0 credit**, and drop every provider above 1.0 credit EXCEPT **FullEnrich (1.5 credits)**.

## 1. The 4-Stage Optimized Waterfall Architecture

### Stage 0 (Opt-In): Top 3 Corporate Email Permutations (0 Data Credits)
Before paying any provider, **ask the user if they want to enable Step 0 permutation guessing.**
- **Trade-off to disclose clearly:** Each guess costs **0 Clay data credits** (with LeadMagic/ICYPEAS free validation), but uses **1 action execution** per guess.
- **Data-backed Top 3 Permutations** (87.5% combined global B2B pattern share):
  1. `first.last@domain` (35.5% global; #1 in UK/Europe)
  2. `flast@domain` (29.2% global; **#1 in the US at 39.2%**)
  3. `first@domain` (22.8% global; #1 at <50-person startups)
- **Smart dynamic ordering:**
  - US companies (50–1,000 staff): try `flast@` -> `first.last@` -> `first@`
  - Startups (<50 staff): try `first@` -> `first.last@` -> `flast@`
  - UK / Europe / Global default: try `first.last@` -> `flast@` -> `first@`

> **CRITICAL — THE CATCH-ALL PERMUTATION TRAP (Hard Guardrail):**
> Roughly 30–40% of B2B domains are catch-all. When you validate `first.last@catchall.com` with LeadMagic (`onlySafe: false`), it will return `valid_catch_all` / `catch_all` on **Guess #1 even if that person does not own that mailbox**.
> 1. **Strict Non-Catch-All Hit Rule:** ONLY accept a Stage 0 guess as a valid hit when `status == "valid"` **AND** `sub_status` is **NOT** `catch_all` / `valid_catch_all`. When strict valid, STOP immediately — skip Guesses #2, #3, and all paid providers.
> 2. **Immediate Catch-All Abort Rule:** If Guess #1 returns `catch_all` or `valid_catch_all`, **STOP Stage 0 immediately — do NOT run Guess #2 or Guess #3** (every permutation on a catch-all domain returns `catch_all`, so running 2 more guesses only wastes 2 action executions). Route the row straight to Stage 1 (to see if a provider has a confirmed candidate) and then `gtm-claygent-email-recovery` Path A.

### Stage 1: Cheapest-First Paid Providers (<= 1.0 Credit Cap)
Run only rows still missing a strict safe-valid email through providers ordered strictly cheapest-first (Clay live catalog verified Dec 2026; charge on hit only):
- **0.2 credits:** Enrow (`enrow-find-work-email`), Icypeas (`icypeas-find-email-v2`)
- **0.3 credits:** LeadMagic (`leadmagic-find-work-email`)
- **0.4 credits:** Datagma (`datagma-find-work-email-v3`), Hunter (`find-email-v2`)
- **0.5 credits:** Findymail (`findymail-find-work-email`), Prospeo (`prospeo-find-work-email-v2`), Wiza (`wiza-find-work-email`)
- **1.0 credit:** Dropcontact (`dropcontact-find-work-email`), Kitt (`kitt-find-work-email`), Enrich CRM, Lunar, Pipecorn, Snov

### Stage 2: FullEnrich (1.5 Credits) — The Only >1.0 Credit Fallback
- **Drop ALL providers > 1.0 credit** (BetterContact 1.5, Surfe 1.5, Zeliq 2.0, SMARTe 6.0, Firmable 8.0, Pubrio 10.0).
- Put **FullEnrich (`fullenrich-find-work-email`, 1.5 credits)** as the single final paid provider.

### Stage 3: Post-Waterfall Claygent Recovery (Optional)
Route remaining `catch_all` (Path A — 80% live accuracy) and `not_found` (Path B — re-validate before sending) rows to `gtm-claygent-email-recovery`.

## 2. Email Validation & MX Gateway Choice (Critical for Deliverability)

Every candidate email must be validated AND tagged with its **MX gateway** so `preflight.py` can strip Proofpoint/Mimecast/Barracuda and weight the first 500 leads 75% Google / 25% Outlook.

| Option | Clay Action | Credit Cost | Returns MX? | Best For |
| --- | --- | --- | --- | --- |
| **LeadMagic (DEFAULT)** | `leadmagic-validate-email` (`edb58209-a62d-42be-992a-e41b87eeacc2`) | **0 credits** (+1 action) | **YES** (`mx_provider`, `mx_record`) | Best all-around default. Set `onlySafe: false` so `sub_status` surfaces `valid_catch_all` / `catch_all` for Claygent recovery! Pair with MX regex for SEGs. |
| **ICYPEAS (1-Flag Swap)** | `icypeas-verify-email` (`303cd8bc-26dc-4c8c-bd5a-e94528d6c77d`) | **0 credits** (+1 action) | **YES** (`emails[0].mxProvider`, `mxRecords`) | Best when you want clean normalized SEG enum strings out of the box (`google`, `microsoft`, `proofpoint`, `mimecast`, `barracuda`). |
| **Listmint (Max Accuracy)** | `listmint-verify-emails` (`98f1b9f4-78c7-4039-943b-87b10558b2d9`) | **0.5 credits** | **NO** | Users who prioritize maximum catch-all & bounce accuracy over credit savings. **Must pair with free DNS MX lookup** (`preflight.py --dns-lookup`) or LeadMagic/ICYPEAS MX check! |

## 3. Simulate Savings Before Spending a Single Credit

Run `waterfall_sim.py` (from repo `scripts/` or installed `~/.clay-gtm-pack/scripts/`) to preview realistic credit savings on any list size (default assumes 32% B2B catch-all domains, 6% unreachable):

```bash
# Compare Clay default waterfall vs. Eric's optimized stack on 10,000 leads
# Projected: 9,203.0 cr -> 2,150.4 cr (76.6% savings) | 59.4% safe-valid + 2,727 catch-all candidates
python3 "${CLAY_GTM_SCRIPTS:-scripts}/waterfall_sim.py" --leads 10000 --compare

# Include Claygent Path A/B recovery upside
python3 "${CLAY_GTM_SCRIPTS:-scripts}/waterfall_sim.py" --leads 10000 --permutations --validator leadmagic --claygent-recovery
```
