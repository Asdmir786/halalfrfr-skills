---
name: gtm-tam-and-niche-splitting
description: >-
  Customer-Seed "Wide Net + Classify Judge" TAM mapping in Clay Audiences and
  Clay Search (with copy-pasteable clay searches query-mode CLI examples),
  followed by micro-niche splitting so every outbound campaign targets a tight,
  homogeneous buyer segment.
---

# Holistic TAM Mapping & Niche Audience Splitting

> **Verification:** `Verified: Clay Search query-mode syntax & Classify judge pattern verified live on Clay CLI v1.31.1 (Classify caught 9/18 false positives on noisy Shopify technographic tags at 0.10 cr/row total).`

Database filters fail in two directions at once: **they miss real fits** (because LinkedIn industry labels are self-reported or auto-generated — real banks show up under *Construction*, real SaaS companies hide under *Internet*) and **they pull in junk** (noisy technographic or broad industry tags). The fix is NOT a narrower filter — it is **Customer Seeds -> Wide Net -> Cheap Classify Judge -> Micro-Niche Split.**

## 1. Phase A — The Customer-Seed "Wide Net + Classify Judge" Loop

Read `seed_customer_domains` and `hard_filters` vs. `soft_preferences` from `gtm-profile.yaml`, then run this 5-step loop:

1. **Ingest 10–50 Real Customer Domains:** Look them up in Clay Search / Audiences (0 data credits) and inspect the **actual** LinkedIn industry tags, keywords, descriptions, and technographics your real buyers use — not what you *assume* they use.
2. **Pull Wide in Clay Search & Audiences (0 Data Credits):**
   - Check Clay Audiences first (free), or use `clay searches query-mode` (examples below).
   - Keep **hard filters** tight (geography, employee band) and leave **soft preferences** out of the initial pull so you don't accidentally shrink a 10,000-company TAM to 300 rows.
   - Batch domains 50 at a time with `clay_fast.py batch-domains` and run parallel searches via `clay_fast.py pool --workers 4`.
3. **Deduplicate by Root Domain** before spending a single enrichment credit.
4. **Judge Every Row Cheaply with Clay's Classify Node (0.10 cr/row incl. scrape):**
   - Feed company description (or 0.1 cr `scrape-website` homepage snippet) into **Classify** (`gtm-classify-node-mastery`).
   - Sort every row into `Exact ICP Fit` vs. `Wrong Business Model / Agency / Vendor` vs. `Uncertain` (only escalate `usedUncertain == true` rows to Claygent!).
5. **Optional Lookalike Expansion:** For tight niche TAMs, feed verified winners into a Claygent lookalike loop, dedupe against the master table, and run the exact same Classify judge until marginal yield flattens.

## 2. Copy-Pasteable Clay CLI `searches query-mode` Examples

```bash
# 0. Inspect Clay's live search grammar & field names (always verify field names first!)
clay searches query-mode reference --sections grammar,rules,company-fields | jq -r '.reference'

# 1. Look up your seed customer domains to see their REAL industries & descriptions
clay searches query-mode create --query 'select from companies where domain in ("stripe.com", "linear.app", "vercel.com")' \
  | jq -r '.searchId' | xargs clay searches query-mode run

# 2. Wide-net company pull (hard filters ONLY: country + headcount + broad industry/tech)
clay searches query-mode create --query 'select from companies where country = "United States" and size >= 20 and size <= 250 and industry in ("Software Development", "IT Services and IT Consulting", "Financial Services")' \
  | jq -r '.searchId' | xargs clay searches query-mode run

# 3. People pull at verified winner accounts (batch domains 50 at a time via clay_fast.py)
clay searches query-mode create --query 'select from people where company_domain in ("acme.com", "globex.com") and job_title contains "VP"' \
  | jq -r '.searchId' | xargs clay searches query-mode run

# 4. Auto-batch a 500-domain CSV into 50-domain chunks & run with 4 parallel workers + 429 retry
python3 "${CLAY_GTM_SCRIPTS:-scripts}/clay_fast.py" batch-domains accounts.csv --chunk-size 50 -o domain_chunks.json
```

## 3. Phase B — Split Verified TAM Into Micro-Niche Sub-Lists

Never blast one generic message across a 15,000-company TAM. Split verified winners into **500–2,500 contact micro-niches** where every buyer shares the same pain, vocabulary, and proof point:
- **Sub-vertical / Business Model** (e.g., *Shopify DTC Apparel* vs. *B2B SaaS DevTools* vs. *Multi-Location Dental DSOs*)
- **Company Size / Buying Motion:** SMB (<50 emp -> Founder/CEO, `first@domain`) vs. Mid-Market (51–250 -> VP/Head, `flast@domain`) vs. Enterprise (251+ -> multi-thread, watch for SEGs!)
- **Observable Trigger** (hiring, funding, tech install, new locations)
- **Eugene Schwartz Awareness Level** (competitor users = Level 4–5; greenfield = Level 1–2)

## 4. Contacts-Per-Account & Suppression Rules
- **Cap per account:** 1–2 contacts (SMB), 2–4 (Mid-Market), 4–6 across 2 departments (Enterprise).
- **Suppress BEFORE email enrichment:** Remove customers, open opps, competitors, and prior unsubscribes so you never spend waterfall credits on un-emailable rows.
