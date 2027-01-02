---
name: gtm-router-and-setup
description: >-
  Start-Here onboarding & routing hub for Eric Nowoslawski's Clay GTM Skill Pack.
  Scrapes your website, builds a persistent gtm-profile.yaml (separating hard ICP
  filters from soft preferences), verifies Clay MCP vs. Clay CLI + CLAY_API_KEY,
  runs 30-second "Roast My Cold Email" teardowns, and routes to all 16 skills.
---

# Start Here — GTM Router, Guided Setup & 30-Second Roast Mode

> **Verification:** `Verified: Clay CLI v1.31.1 & ChatGPT Native Clay MCP paths tested. Supports all 16 modular skills, 4 deployable workflow blueprints, and 5 stdlib Python tools.`

Run this skill first on any new workspace, client, or campaign.

---

## 0. 30-Second Viral Mode — "Roast My Cold Email"

Want an instant win before touching Clay? Trigger **Roast My Cold Email** mode by pasting any cold email + target persona:

> **Copy-Paste Prompt:**
> *"Roast my cold email using Eric Nowoslawski's 2027 Cold Email rubric. Target persona: [Title at Company Type]. Email: [Paste Subject + Body]."*

**Mandatory 4-Part Roast Protocol (always output all 4):**
1. **100-Point Scorecard (5 Copy Rules + Awareness + Offer):**
   - **Objection Lean-In (20 pts):** Does it defuse the buyer's #1 skeptical reaction immediately, or hide behind hype?
   - **"Blame the Dead Man" Data Citation (20 pts):** Does it cite the exact public source of any observation in the same sentence?
   - **Named Mechanism (15 pts):** Does it name *how* the result happens instead of generic claims?
   - **Operational Pain over Price (15 pts):** Does it lead with painful workflow friction rather than "save 10%"?
   - **Zero Prospect Homework (10 pts):** Is the CTA effortless (no "let me know who handles this" or "pick a 30-min slot")?
   - **Eugene Schwartz Awareness Match (10 pts):** Does the opener match the buyer's true awareness level (1–5)?
   - **Cold Traffic Offer Hierarchy (10 pts):** Make more money > Save 90% money > Save 90% time?
2. **The Buyer's #1 Instant Internal Objection:** Quote the exact skeptical thought the prospect thinks in 2 seconds before hitting delete.
3. **3 Ready-to-Send Rewrites:** Rewrite the email 3 distinct ways using Eric's templates in `skills/gtm-copywriting-templates/references/templates.md` (e.g., *Pattern Interrupt / Mechanism*, *Signal-Anchored "Blame the Dead Man"*, and *Value-First Lead Magnet Offer*).
4. **Next Skill Recommendation:** Point the user to the exact next skill (`gtm-cold-traffic-offer-builder`, `gtm-schwartz-awareness-reviewer`, or `gtm-signal-stack-and-triggers`).

---

## 1. 3-Minute Guided Workspace Kickoff

1. **Scrape the user's website first** (don't interrogate them from a blank page) to draft:
   - What they sell, who buys it, proof/case studies, and current offer.
2. **Ask 3 sharp clarifying questions** to lock `gtm-profile.yaml` (template in `references/gtm-profile.yaml`):
   - **Hard ICP Filters** (must-haves: geo, headcount band, business model, exclusions) vs. **Soft Preferences** (nice-to-haves: funding stage, tech stack).
   - **Top 3–10 best closed-won customer domains** (for the Customer-Seed TAM loop).
   - **Primary sequencer & monthly send volume** (Smartlead, Instantly, EmailBison, or Clay Sequencer).
3. **Verify Clay Connection:**
   - **ChatGPT Native Clay MCP:** Connect Clay in ChatGPT Settings -> Connectors / MCP, then upload `adapters/chatgpt-mcp/CHATGPT_SKILL.md`.
   - **Clay CLI (Claude Code / Codex / Cursor / Windsurf / Grok Bot):** Check `clay --version`. If missing, install via `https://developers.clay.com/quickstart`. Strongly recommend minting a permanent key (`clay login --device` -> `clay api-keys create --name agent-cli-key` -> `export CLAY_API_KEY=...`) to avoid the 8-hour OAuth timeout.
   - Remember: `clay tables` is **read-only**; `clay workflows` is **read/write**.

---

## 2. Master Routing Table (All 16 Skills)

| User Need | Route To |
| --- | --- |
| New workspace, ICP profile, or "Roast my cold email" | `gtm-router-and-setup` (this skill) |
| Build/clean TAM, Customer-Seed lookalikes, micro-niches | `gtm-tam-and-niche-splitting` + `blueprints/04-customer-seed-lookalike-enrichment.json` |
| Turn static TAM into signal-triggered outbound | `gtm-signal-stack-and-triggers` |
| Rebuild email waterfall for 76.6% credit savings + 0-cr MX | `gtm-email-waterfall-optimizer` + `blueprints/01-cheapest-first-email-waterfall.json` |
| Recover `catch_all` or `not_found` emails with 0% FP | `gtm-claygent-email-recovery` + `blueprints/03-claygent-email-recovery.json` |
| Write prompt-cached Claygents & run Train/Holdout evals | `gtm-claygent-prompting-and-eval` + `scripts/claygent_eval.py` |
| Replace 1–5 cr Claygent sorting with 0.10 cr Classify | `gtm-classify-node-mastery` + `blueprints/02-wide-net-classify-icp-judge.json` |
| Look up live Clay `packageId`, `actionKey`, credit costs | `gtm-clay-enrichments-catalog` + `scripts/clay_fast.py` |
| Pre-flight CSV audit, HTML scorecard, SEG strip, 75/25 loader | `gtm-bounce-seg-and-lead-loader` + `scripts/preflight.py --html` |
| Weekly Friday Domain Fleet deliverability loop | `gtm-deliverability-friday-report` |
| Upgrade weak cold offer before writing copy | `gtm-cold-traffic-offer-builder` |
| Invent AI/Clay-fulfillable lead magnets | `gtm-lead-magnet-generator` |
| Match copy to Eugene Schwartz's 5 awareness levels | `gtm-schwartz-awareness-reviewer` |
| Write first emails, follow-ups, & unsubscribes | `gtm-copywriting-templates` (`references/templates.md`) |
| Triage prospect replies & handle objections to book meetings | `gtm-reply-triage-and-objection-handler` |
| Diagnose underperforming campaigns in strict funnel order | `gtm-campaign-debugger` |
