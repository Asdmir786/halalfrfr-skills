---
name: gtm-claygent-prompting-and-eval
description: >-
  Claygent prompting best practices, LLM prompt-caching optimization (static
  prefix / dynamic row suffix), current Claygent model selection, and the
  Ground-Truth Claygent Evaluation Loop (discover -> split train/holdout ->
  eval -> tune -> verify holdout -> scale) wired to scripts/claygent_eval.py.
---

# Claygent Prompting, Prompt Caching & Evaluation Loop

> **Verification:** `Verified: Live Claygent model list validated against Clay CLI v1.31.1 server response; scripts/claygent_eval.py smoke-tested on synthetic ground-truth dataset and live 50-row B1 prompt-tuning benchmark.`

Two mistakes burn 80% of Claygent budgets:
1. Putting `{{variables}}` at the top of the prompt (which **breaks LLM prompt caching** on every single row).
2. Launching a Claygent across 5,000 rows without testing it against **known ground-truth examples** (or overfitting your prompt to the same 10 rows you tuned on!).

## 1. Prompt-Caching Optimization (Cut Token Costs Automatically)

Modern LLM providers cache identical prompt prefixes across rows in a batch. If your first sentence is `Research {{company_name}} at {{company_domain}}...`, **cache hit rate = 0%** because row 1 and row 2 differ at token #2.

**The Golden Rule of Claygent Prompt Structure:**
- **TOP 80% (100% STATIC):** Role, context, decision rubric, source hierarchy, edge-case rules, and output definitions. **Zero `{{variables}}` here.**
- **BOTTOM 20% (DYNAMIC ROW SUFFIX):** A clean `--- RECORD DATA ---` delimiter followed by all `{{variable}}` inputs.

```text
[STATIC PREFIX — CACHED ACROSS ALL 5,000 ROWS]
You are a B2B GTM research analyst. Determine whether the company sells
directly to multi-location dental practices...
Criteria:
- "Yes": Explicitly names dental practices, DSOs, or dentists on homepage/solutions/customers page.
- "No": General healthcare without dental focus, or unrelated industry.
- "Uncertain": Site blocked or insufficient evidence. Never guess.

[DYNAMIC SUFFIX — CHANGES PER ROW]
--- RECORD DATA ---
Company Name: {{company_name}}
Domain: {{company_domain}}
LinkedIn Description: {{linkedin_description}}
```

## 2. The 7-Part Claygent Prompt Contract
1. **Context:** 1–2 lines on why the output matters downstream.
2. **Source Order:** Tell the agent where to look first (`/pricing`, `/customers`, homepage nav, then web search) and what sources to ignore.
3. **Exact Criteria:** Define vague words ("recent" = within 12 months; "enterprise" = mentions SOC2/SSO/custom pricing).
4. **No-Null Floor:** Claygent `outputSchema` does not allow nulls. Explicitly say: *"Return empty string `""` or `"Not found"` when unverified. Never fabricate."*
5. **Evidence Field:** Always include an `evidence_url` + short `reasoning` field (<20 words) so humans and eval scripts can spot-check.
6. **Pre-Enrich Cheaply:** Never ask Claygent to look up headcount, tech stack, or industry if Clay Search or a 0.1 cr scrape already has it. Feed cheap data IN.
7. **Classify First:** If you already have the scraped text and only need to sort into fixed buckets, use **Classify** (`gtm-classify-node-mastery`, 0.10 cr total incl. scrape) instead of Claygent!

## 3. Current Claygent Model Selection (Verified Dec 2026)
- **Fast & Cheap (~1 cr/row):** `clay-helium`, `gpt-5.4-mini`, `gemini-3.5-flash-lite`, `claude-haiku-4-5` — ideal for single-fact lookups, pattern verification, simple web checks.
- **Balanced / Reasoning (variable):** `clay-neon`, `clay-argon`, `gpt-5.4`, `claude-sonnet-4-6`, `gemini-3.1-pro` — multi-source synthesis, complex ICP judgment.
- **Interactive Browser (`operator-clay` / Navigator):** Use ONLY when the site requires clicking, forms, or pagination.
- **Deprecated — do NOT use:** `gpt-5-mini`, `gpt-5.4-nano` (rejected by Clay CLI validation).

## 4. The Claygent Evaluation Loop (Discover -> Train/Holdout Split -> Tune -> Verify Holdout -> Scale)

Never eyeball 2 rows and hit "Run on 10,000" — AND never tune a prompt by memorizing the exact companies you score on. Follow this 5-step loop:

1. **Discover Ground Truth & Split Train vs. Holdout (20–30 rows total):**
   - Manually verify 20–30 real records representing **positives, negatives, and tricky edge cases** (true ICP fits, look-alike non-fits, ambiguous/thin websites).
   - Split cleanly into **`train_truth.csv` (10–15 rows)** for iterative tuning and **`holdout_truth.csv` (10–15 untouched rows)** that you **NEVER look at or quote in few-shot examples** until the prompt is locked.
2. **Run Eval Batch on `train_truth.csv`:**
   - Run your Claygent node on those exact 10–15 training rows (in Clay UI or via `claygent_eval.py --mode clay-cli`).
3. **Score & Inspect Miss Diffs:**
   ```bash
   python3 "${CLAY_GTM_SCRIPTS:-scripts}/claygent_eval.py" \
     --truth train_truth.csv \
     --pred train_pred.csv \
     --key-col domain \
     --target-col icp_fit \
     --positive-values Yes \
     --credits-per-row 1.0
   ```
4. **Tune on Generalizable Rules (Not Row Memorization):**
   - Read every row in `miss_diffs`. Fix the underlying rubric boundary (e.g., *"Self-serve PLG tools with an Enterprise 'Contact Sales' tier are `plg`, not `hybrid`"*) rather than naming specific test companies in your prompt.
5. **Final Gate on Untouched `holdout_truth.csv`:**
   - Run your locked v2 prompt **once** against `holdout_truth.csv`.
   - **`READY_TO_SCALE`:** Holdout Precision >= 90% AND Recall >= 80% AND acceptable empty rate.

## 5. Live Verified Benchmark — v1 Naive -> v2 Tuned Proof (Dec 18, 2026)

> **Verified live** on Clay CLI `v1.31.1` (model `clay-helium`, 25 live-verified B2B SaaS companies x 2 passes = 50 live rows, 50.0 data credits total). Ground truth: `benchmarks/b1_research_25.csv`.

| Metric | v1 Naive Prompt | v2 Tuned Prompt (Static Rubric + Boundary Rules) | Delta |
| --- | --- | --- | --- |
| **Joint All-3-Fields Accuracy** | 17/25 (**68.0%**) | 24/25 (**96.0%**) | **+28.0 pts** |
| `has_public_pricing` Exact | 25/25 (100.0%) | 25/25 (100.0%) | — |
| `has_soc2` Exact | 24/25 (96.0%) | 24/25 (96.0%) | — |
| `gtm_motion` Exact | 18/25 (72.0% — `TUNE_PROMPT_BEFORE_SCALING`) | 25/25 (**100.0%** — `READY_TO_SCALE`) | **+28.0 pts** |
| **Credits per Joint Hit** | 1.47 cr | **1.04 cr** | **-29.2% cost/hit** |
| **Median Latency** | 94.76s | 102.02s | +7.3s |

**Honest Methodology Caveat:**
- **Why v1 failed:** The naive prompt misclassified 5 focused self-serve PLG tools (`linear.app`, `resend.com`, `cal.com`, `plausible.io`, `simpleanalytics.com`) as `hybrid` simply because they have a "Contact Sales" enterprise column on their pricing page. Tightening the `gtm_motion` rubric eliminated all 7 misses.
- **In-sample note:** Because B1 tuned and re-scored on the same 25-company set (and included taxonomy anchors), treat **+28 pts** as an in-sample tuning proof rather than an out-of-sample guarantee — always run Step 5 against an **untouched holdout set** before scaling to 10,000 rows!
- **CLI parser note:** Live Claygent `agent` nodes return structured fields under `nodes[].outputs.structuredOutputs` (unlike tool nodes which use `nodes[].outputs.result`). `claygent_eval.py` handles both automatically.
