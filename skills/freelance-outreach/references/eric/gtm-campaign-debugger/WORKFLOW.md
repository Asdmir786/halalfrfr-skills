---
name: gtm-campaign-debugger
description: >-
  End-to-end outbound campaign diagnostic skill with concrete numeric
  benchmarks (bounce rate, reply rate, positive reply rate, SEG %, meeting
  conversion). Isolates whether a broken campaign fails at Deliverability/SEG,
  List/TAM Fit, Awareness/Offer, or Copywriting, and routes to the exact fix.
---

# End-to-End Outbound Campaign Debugger

When a campaign gets <1% replies or high bounces, never guess and rewrite copy blindly. Diagnose strictly in **funnel order** — fixing copy when your domains are landing in Outlook spam or hitting Proofpoint is a waste of time.

## 1. Numeric Diagnostic Benchmark Table (Healthy vs. Broken)

| Metric | Healthy (Green) | Warning (Yellow) | Broken (Red) | Primary Layer |
| --- | --- | --- | --- | --- |
| **Hard Bounce Rate** | < 1.5% | 1.5% – 3.0% | > 3.0% | **Layer 1 (Deliverability / SEG)** |
| **Total Reply Rate (after 500+ sends)** | >= 2.0% | 1.0% – 1.9% | < 1.0% | **Layer 1 or Layer 2** |
| **Google vs. Outlook Reply Gap** | Outlook >= 50% of Google | Outlook 25–49% of Google | Outlook ~0% while Google >= 1.5% | **Layer 1 (Outlook Burn / 75-25)** |
| **"Wrong Person / Not Us" % of Replies** | < 15% | 15% – 30% | > 30% | **Layer 2 (List / TAM / Classify)** |
| **Positive Reply Rate (of total sends)** | >= 0.5% (1 in 200) | 0.2% – 0.49% | < 0.2% (<1 in 500) | **Layer 3 (Awareness / Offer)** |
| **Positive Reply -> Booked Meeting %** | >= 30% | 15% – 29% | < 15% | **Layer 3 (Meeting Bridge / Freebie Trap)** |

## 2. The 4-Layer Diagnostic Waterfall (Check in Exact Order)

### Layer 1: Deliverability, Bounces & SEGs (Check First!)
- **Trigger:** Hard bounce > 2%, total reply rate < 0.5% across 500+ sends, or sudden drop after Day 3.
- **Decision Tree:**
  1. Break bounces & replies by **Google vs. Outlook vs. SEG (Proofpoint/Mimecast/Barracuda)**.
  2. Bounces concentrated on `pphosted.com` / `mimecast.com` / `barracudanetworks.com`? -> **Do NOT burn healthy domains.** Strip SEGs via `preflight.py` (`gtm-bounce-seg-and-lead-loader`).
  3. Outlook replies ~0% while Google >= 1.5%? -> Domains are throttled on Outlook. Audit via `gtm-deliverability-friday-report` and enforce **75% Google / 25% Outlook** on the first 500 leads.
  4. Open/click tracking ON or HTML/images in email? -> Turn OFF immediately; switch to plain text.

### Layer 2: List Quality, TAM & Niche Fit
- **Trigger:** Deliverability is Green, hard bounces < 1.5%, but >30% of replies say *"Wrong person"*, *"We don't do that"*, or total replies sit at 0.5–1.0%.
- **Decision Tree:**
  1. Run `preflight.py` A–F List Quality Scorecard to catch seniority drift, duplicates, and catch-all bloat.
  2. Blasting a broad 15,000-company TAM with one message? -> Split into tight 500–2,500 contact micro-niches with `gtm-tam-and-niche-splitting` + Clay Classify (`gtm-classify-node-mastery`).
  3. Getting angry factual corrections (*"We have 8 locations, not 6!"*)? -> Cite the data source in the exact same sentence (**"blame the dead man"**, `gtm-copywriting-templates`).
  4. Catch-all / unverified emails inflating bounces? -> Rebuild waterfall with `gtm-email-waterfall-optimizer`.

### Layer 3: Awareness Level & Offer Fit
- **Trigger:** Right people are reading & replying politely (*"Not right now"*, *"Send info"*), total replies 1–2%, but positive reply rate < 0.3% OR positive-to-meeting conversion < 15%.
- **Decision Tree:**
  1. Run `gtm-schwartz-awareness-reviewer` — are you pitching a Level 4 product demo to a Level 1–2 Unaware/Problem-Aware buyer?
  2. Run `gtm-cold-traffic-offer-builder` — are you pitching "save time" or "10% cheaper" instead of **Make Money + Named Mechanism + Proof + Risk Reversal**?
  3. High positive replies (>1%) but **<15% book meetings**? -> Classic **Freebie-Seeker Trap** (your lead magnet gave away the whole payoff in a passive link). Tighten the meeting bridge with `gtm-lead-magnet-generator`.

### Layer 4: Copywriting & Follow-Up Execution
- **Trigger:** Deliverability, list, and offer are solid; positive replies are 0.5–1.0% and you want to push to 1.5–3.0%+.
- **Decision Tree:**
  1. Trim to <80 words; put offer in preview line; lean into #1 objection in line 2; name the mechanism.
  2. Rotate **Template 2 (Control)** + 2 distinct first-email templates and 2 standalone follow-ups from `gtm-copywriting-templates`.

## 3. Required Output Format
Always deliver a **Root-Cause Diagnosis Card** naming:
1. **Primary Bottleneck Layer (1–4)** + **Severity (Red/Yellow/Green)**
2. **Exact Evidence** from the campaign's numbers vs. the benchmark table above
3. **Top 3 Immediate Fixes** in strict execution order
4. **Next Skill / Script to Run** (exact name + command)
