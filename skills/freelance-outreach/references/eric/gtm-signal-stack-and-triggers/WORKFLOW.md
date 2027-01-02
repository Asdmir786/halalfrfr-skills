---
name: gtm-signal-stack-and-triggers
description: >-
  Turn any static TAM into signal-triggered outbound using live-verified Clay
  signal actions (job postings, funding rounds, news events, technographics,
  G2/review spikes, and website changes) paired with 0.10-cr Classify
  signal-qualification and "blame the dead man" timing openers.
---

# Signal Stack & Trigger-Based Outbound

> **Verification:** `Verified: Clay CLI v1.31.1 live action catalog checked for TheirStack (0.2 cr), PredictLeads (0.5 cr), Google News (0.5 cr), Enrich CRM Latest Funding (1.0 cr), StoreLeads (1.0 cr), HG Insights (2.0 cr), G2 (0.5-4.0 cr), and Classify (0.0 cr default managed model).`

Static TAM lists get polite silence. **Signal-triggered micro-campaigns** hit the exact same TAM at the exact week a buyer's pain becomes urgent — so you send fewer emails and book 3–5x more meetings.

## 1. The 5 Highest-Converting B2B Signal Layers (Verified Clay Actions)

Always pick the **cheapest verified action** that captures the trigger, then qualify noisy hits with a **0.10-cr Classify judge** before spending enrichment or Claygent credits.

| Signal Layer | Best Clay Action (`actionKey`) | `actionPackageId` | Cost / Row | What It Catches |
| --- | --- | --- | --- | --- |
| **1. Hiring & Job Postings** | `theirstack-find-jobs` (fallback: `leadmagic-find-jobs`, 2.0 cr) | `d2b33e01-d047-41c1-a0ca-832becfc17da` | **0.2 cr** | Open roles mentioning a competitor tool, compliance audit (SOC 2 / HIPAA), or new department buildout |
| **2. Company News & Events** | `predict-leads-get-events-for-company-v3` or `find-google-news-results` | `aa68bb13-b114-404a-a5cf-f920e72fbc90` / `28d4ca01-42a7-4085-8b31-097d20ea420a` | **0.5 cr** | Exec hires, acquisitions, new office/facility openings, product launches |
| **3. Funding Rounds** | `enrich-crm-enrich-company-latest-funding` (or `crunchbase-enrich-company-basic-information`, 2.0 cr) | `629c6643-1766-41cf-aaf8-cdc5894c85a3` | **1.0 cr** | Fresh Seed / Series A–C capital -> 90-day hiring & tooling sprint |
| **4. Technographics & Stack Shifts** | `storeleads-enrich-company-v2` (e-comm, 1.0 cr) / `hg-insights-get-company-website-tech-stack` (B2B, 2.0 cr) | `8921d8a0-8f6e-4b35-b668-4a53e7705acc` / `b7f3454a-5095-4cb2-b91b-79cdb54e0dd2` | **1.0–2.0 cr** | Installed competitor, missing category pixel, or recent migration |
| **5. G2 / Reviews & Website Shifts** | `g2-find-vendor` (0.5 cr) + `g2-get-product-ratings` (4.0 cr) / `scrape-website` (0.1 cr) | `fdc933a3-71c0-4203-a5c3-74d6f513a7ce` / `4299091f-3cd3-4d68-b198-0143575f471d` | **0.1–4.0 cr** | Pricing page changes, new self-serve tier, or review velocity spikes |

> **Credit Guardrail:** Never run 8-credit Lusha signal actions or 10-credit Crunchbase actions across an unfiltered 10,000-row TAM. Filter to verified ICP accounts first (via `blueprints/02-wide-net-classify-icp-judge.json`), then run 0.2–1.0 cr signals.

## 2. The 2-Step "Signal + 0.10-cr Classify" Filter Loop

Raw signals are noisy (e.g., a job post mentioning "Salesforce" in a generic footer does not mean they are migrating CRMs). Always pair a raw signal with Clay's **0.0-cr default managed Classify node** (`use-ai`, `useCase: "decision"`):

1. **Pull the raw signal** (e.g., `theirstack-find-jobs` at 0.2 cr or `scrape-website` on `/pricing` or `/careers` at 0.1 cr).
2. **Run Classify** with 3 strict buckets:
   - `high_intent_signal`: Direct evidence of the exact operational pain you solve (e.g., hiring first RevOps Manager while running HubSpot + 10+ AEs).
   - `weak_or_generic_signal`: Keyword appears only in boilerplate or unrelated department.
   - `no_signal`: Empty or irrelevant.
3. **Only enrich contacts & run the email waterfall** (`blueprints/01-cheapest-first-email-waterfall.json`) on `high_intent_signal` accounts.

## 3. Timing-Anchored Opener Templates ("Blame the Dead Man" Rule)

Always cite the **exact public source** of the signal in the same sentence you mention it so you never sound creepy or automated:

### Template A — Hiring / Job Posting Signal
> **Subject:** {{Role_Title}} req
>
> {{First_Name}} — saw on {{Company}}'s careers page that you're hiring a {{Role_Title}} to own {{Specific_Responsibility}}. Usually when teams open that req, {{Operational_Pain}} is already slowing down {{Department}} before the new hire even starts.
>
> We built {{Named_Mechanism}} so teams like {{Peer_Company}} solve {{Outcome}} in 14 days without waiting 90 days for a ramp. Worth sending over a 2-minute breakdown?

### Template B — Funding + Headcount Sprint Signal
> **Subject:** post-{{Round}} {{Department}} ramp
>
> {{First_Name}} — saw the {{Round}} announcement in {{News_Source}} (congrats to the team). Most {{Title}}s we talk to right after a {{Round}} hit the same bottleneck: {{Operational_Pain}} breaks as soon as headcount doubles.
>
> Happy to share the exact {{Lead_Magnet}} we built for {{Peer_Company}} — zero pitch, want me to send it over?

### Template C — Tech Stack / Pricing Page Shift Signal
> **Subject:** {{Detected_Tool}} on {{Company_Domain}}
>
> {{First_Name}} — noticed on {{Company}}'s site that you're running {{Detected_Tool}} alongside {{Secondary_Tool}}. Teams on that stack usually lose {{Quantified_Leak}} to {{Operational_Pain}} once they pass {{Threshold}}.
>
> If I send a 1-page teardown of how {{Named_Mechanism}} fixes it without ripping out {{Detected_Tool}}, worth a quick look?

## 4. Signal Stacking Priority Rules

- **1 signal** = good opener.
- **2+ stacked signals** (e.g., *raised Series A* + *hiring first Security Engineer* + *enterprise pricing page live*) = **micro-campaign gold**. Put these accounts in their own high-priority sequence with lower daily volume and optional Claygent Path A/B email recovery (`gtm-claygent-email-recovery`).
- **Staleness cutoff:** Retire funding and hiring signals after **60 days** and news/job-change signals after **45 days** so you never reference old news.
