---
name: gtm-classify-node-mastery
description: >-
  Master Clay's underused Classify node (Use AI with useCase=decision) for
  ultra-cheap, high-accuracy record categorization (0.0 data cr on default
  managed model + 0.1 cr scrape = 0.10 cr/row total vs 1.0+ cr for Claygent)
  — the core engine for the Wide Net + Classify Judge TAM loop.
---

# Clay Classify Node Mastery

> **Verification:** `Verified live on Clay CLI v1.31.1 across 25 live HTTP-200 B2B SaaS companies (benchmarks/b3_classify_vs_claygent_25.csv): 25/25 (100%) accuracy, 5.2x faster and 10x cheaper than Claygent (0.10 cr/row total: 0.1 cr scrape-website + 0.0 cr Classify on default managed model).`

Most Clay users burn 1–5 credits/row running a full Claygent just to sort a company or contact into 3–6 buckets. Clay's **Classify node** solves that job at **0.0–0.1 data credits + 1 action execution** on Clay's managed key — **10x to 50x cheaper than Claygent** — making the **Wide Net + Classify Judge** TAM strategy economically unbeatable.

## 1. When to Use Classify vs. Claygent

| Task | Use Classify (0.0–0.1 cr) | Use Claygent (1–5+ cr) |
| --- | --- | --- |
| Judge a wide-net TAM pull into `ICP Fit` vs. `Junk / Agency` | **YES** | Overkill |
| Split verified TAM into 4–8 micro-niches for niche copy | **YES** | Overkill |
| Verify noisy technographic tags (e.g., Shopify DTC vs. Shopify agency) | **YES** (+ 0.1 cr `scrape-website`) | Overkill |
| Classify reply sentiment or job-title seniority/persona | **YES** | Overkill |
| Needs live multi-page web browsing / searching Google / clicking | No | **YES** |

> **Verified Billing & Truncation Note:** Classify does not appear in `clay workflows actions list`, which is why many agents miss it. On Clay CLI `v1.31.1`:
> - **Omitting `model` (recommended):** Uses Clay's workspace default managed model (`gpt-6-luna`) and bills **0.0 data credits** (+ 1 action execution) for Classify itself — so `scrape-website` (0.1 cr) + `Classify` (0.0 cr) = **0.10 data credits/row total**!
> - **Explicit paid model:** Bills **~0.1 data credits** (+ 1 action execution) for Classify alone (0.20 cr/row with scrape), and may hit `auth_forbidden` if the workspace restricts custom models.
> - **Truncation:** Truncate raw scraped homepage text to ~8,000–12,000 chars before Classify so oversized pages don't error.

## 2. Exact Clay CLI Wiring (`use-ai` with `useCase: "decision"`)

- `actionPackageId`: `67ba01e9-1898-4e7d-afe7-7ebe24819a57`
- `actionKey`: `use-ai`

```json
{
  "target": { "type": "after-node", "nodeId": "wfn_scrape_homepage" },
  "step": {
    "kind": "action",
    "actionPackageId": "67ba01e9-1898-4e7d-afe7-7ebe24819a57",
    "actionKey": "use-ai",
    "name": "Classify ICP Niche",
    "inputMappingConfig": {
      "useCase": { "type": "static", "value": "decision" },
      "prompt": { "type": "reference", "sourceNodeId": "wfn_scrape_homepage", "sourcePath": "$.result.bodyText" },
      "decisionConfig": {
        "type": "static",
        "value": "{\"instructions\":\"Classify this company strictly from its homepage text. Choose ecommerce_brand only if it sells physical consumer products directly online. Choose shopify_ecosystem_vendor if it is an agency, app, or consultancy serving Shopify stores. Otherwise choose b2b_or_other.\",\"categories\":[{\"id\":\"ecommerce_brand\",\"name\":\"E-commerce Brand\",\"description\":\"Direct-to-consumer physical goods brand\"},{\"id\":\"shopify_ecosystem_vendor\",\"name\":\"Shopify Ecosystem Vendor\",\"description\":\"Agency, app, or consultancy serving Shopify merchants\"},{\"id\":\"b2b_or_other\",\"name\":\"B2B or Other\",\"description\":\"Software, media, enterprise, or non-DTC\"}]}"
      }
    }
  }
}
```

### Critical Rules
1. **Never set `model` or `authAccountId`.** Clay picks and runs the default managed model automatically (0.0 data credits for Classify, avoids `auth_forbidden`).
2. **`prompt` must reference an upstream output** (never a static string). Omit it to pass the parent node's full output.
3. **Always guard `$.result.usedUncertain`:** Wire a rules **Conditional** child node immediately after Classify:
   - `usedUncertain == false && categoryId == "ecommerce_brand"` -> Enrich contacts
   - `usedUncertain == true` -> Escalate to Claygent (spend 1+ cr ONLY on the ~5–10% truly ambiguous rows!)

## 3. Live Verified Showdown — Classify vs. Claygent (Dec 18, 2026)

> **Verified live** on Clay CLI `v1.31.1` across the exact same 25 live HTTP-200 B2B SaaS companies (`benchmarks/b3_classify_vs_claygent_25.csv`, 4 mutually exclusive categories: `dev_tools_infra`, `sales_gtm_revops`, `fintech_payments`, `productivity_collab`).

| Metric | Classify (`scrape-website` -> `use-ai`) | Claygent (`clay-helium`) | Winner |
| --- | --- | --- | --- |
| **Exact Accuracy** | **25/25 (100.0%)** | **25/25 (100.0%)** | **TIE (100%)** |
| **Total Data Credits (25 rows)** | **2.50 cr** (0.10 cr scrape + 0.00 cr Classify) | 25.00 cr (1.00 cr/row) | **Classify (10x cheaper!)** |
| **Credits per Correct Row** | **0.10 cr** | 1.00 cr | **Classify (-90.0%)** |
| **Median Latency / Row** | **10.17s** | 53.01s | **Classify (5.2x faster!)** |
| **Scrape Failures / Uncertain** | 0 / 0 | — | — |
