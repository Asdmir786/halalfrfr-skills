---
name: gtm-clay-enrichments-catalog
description: >-
  Complete guide to Clay's 805 live enrichments and actions: how to look up
  exact packageIds, actionKeys, credit costs, and input/output schemas without
  hallucinating, plus key category maps and billing gotchas.
---

# Full Clay Enrichments Catalog (805 Live Actions)

> **Verification:** `Verified: Clay CLI v1.31.1 — 805 live actions cached in 0.59s via scripts/clay_fast.py; exact schemas pulled for LeadMagic, ICYPEAS, Listmint, FullEnrich, and Classify.`
> **CLI Surface Boundary:** `clay tables` is **read-only** (`list`, `get`, `columns`, `rows`, `query`). All create/edit/publish automation via CLI must use `clay workflows`.

Never guess a Clay `packageId`, `actionKey`, or `creditCost` from memory — Clay updates provider pricing and adds integrations constantly. Use `scripts/clay_fast.py` to query the live 805-action catalog cached locally for 24 hours.

## 1. Zero-Hallucination Lookup Commands

```bash
# 1. Warm or refresh the 24h local cache (805 live actions, takes <1s)
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" actions-cache

# 2. Search by keyword + optional credit cap (sorted cheapest-first!)
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" search work-email --max-credits 1.5
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" search validate
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" search linkedin --max-credits 2
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" search technographics

# 3. Inspect exact input & output fields before wiring any node
clay workflows actions schema <packageId> <actionKey>
```

## 2. Core Enrichment Categories & Credit Benchmarks

| Category | Go-To Cheap / Free Actions | Typical Credit Cost |
| --- | --- | --- |
| **Company & People Sourcing** | Clay Search (`clay searches query-mode`), Clay Audiences | **0 credits** (uses search quota) |
| **Email Validation + MX** | `leadmagic-validate-email` (default), `icypeas-verify-email` (1-flag swap) | **0 credits** (+1 action) |
| **Max-Accuracy Validation** | `listmint-verify-emails` | **0.5 credits** (no MX — pair w/ DNS) |
| **Work Email Finders (<=1 cr)** | Enrow (0.2), Icypeas (0.2), LeadMagic (0.3), Datagma (0.4), Hunter (0.4), Findymail (0.5), Prospeo (0.5), Wiza (0.5), Dropcontact (1.0), Kitt (1.0) | **0.2 – 1.0 credits** (hit only) |
| **Work Email Final Cap** | `fullenrich-find-work-email` | **1.5 credits** |
| **Website Scraping** | `scrape-website` | **0.1 credits** |
| **AI Categorization** | Classify (`use-ai`, `useCase=decision`) | **0.1 credits** |
| **Web Research / Reasoning** | Claygent (`clay-helium`, `gpt-5.4-mini`, `claude-sonnet-4-6`) | **1.0+ credits** (or BYOK = 0 data cr) |
| **Mobile Phone Finders** | LeadMagic (2.0), Prospeo, FullEnrich (25.0 — use last!) | **2.0 – 25.0 credits** |
| **Deep Firmographics / Intent** | CB Insights (3–16 cr), HG Insights, BuiltWith | **2.0 – 16.0 credits** |

## 3. High-Impact Billing Gotchas (Save Thousands of Credits)

1. **`find-emails-for-company` (Hunter domain search) bills PER ADDRESS RETURNED, not per call.** Setting `limit: 100` on a big enterprise domain can burn **40 credits on a single row**. Always set `limit` strictly to what you will read, or use person-level finders instead.
2. **Never leave SMARTe (6 cr), Firmable (8 cr), or Pubrio (10 cr) in a work-email waterfall.** Drop everything >1.0 cr and cap with FullEnrich (1.5 cr).
3. **FullEnrich mobile phone is 25 credits/hit** — never mix it accidentally into a work-email workflow.
4. **Action executions vs. Data credits:** Free validators (LeadMagic, ICYPEAS) and BYOK AI nodes cost **0 data credits** but still consume **1 action execution per run**. Monitor both balances with `clay credits balance`.
5. **Hidden actions not in `actions list`:** Classify (`67ba01e9-1898-4e7d-afe7-7ebe24819a57` / `use-ai`) does not appear in `workflows actions list`. Reference `gtm-classify-node-mastery` for its exact schema.
