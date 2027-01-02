---
name: gtm-reply-triage-and-objection-handler
description: >-
  Close the post-send cold email loop: classify every prospect reply into 7
  actionable buckets and draft concise, human, sub-3-sentence follow-ups
  grounded in Eric Nowoslawski's copy principles — with mandatory human
  approval before any outbound reply is sent.
---

# Reply Triage & Objection Handler

Generating replies is only half the game. Most outbound teams lose 30–50% of their booked meetings *inside the inbox* by sending wall-of-text pitches to "send me more info" replies or giving up on soft timing objections.

> **Hard Safety Rule (Mandatory Human Approval):** Draft every reply cleanly for review, and **NEVER auto-send an outbound email reply without explicit human approval** on the recipient, thread, and exact wording.

## 1. The 7-Bucket Reply Classification Matrix

Classify every incoming reply into exactly one bucket before drafting:

| # | Bucket | Signals / Examples | Primary Goal | SLA |
| --- | --- | --- | --- | --- |
| **1** | **Positive / Interested** | "Sure, let's chat", "Looks interesting, how does it work?" | Lock a specific time + 1-line agenda; zero extra pitching | < 15 min |
| **2** | **"Send Me More Info"** | "Send over a deck / pricing / case study" | Send a 2-sentence proof + 1-link asset (never a 20-slide PDF) + binary micro-CTA | < 1 hour |
| **3** | **Soft Timing / "Check Back Later"** | "Not a priority right now", "Hit me up in Q3" | Confirm the exact month + ask 1 clarifying question so you earn the follow-up | Same day |
| **4** | **Referral / Wrong Person** | "Talk to Sarah, she owns this", "Not my department" | Thank them in 1 sentence + ask permission to name-drop when emailing the referral | Same day |
| **5** | **Price / Incumbent Objection** | "We already use X", "No budget right now" | Lean into the objection (never argue) + pivot to operational pain / free side-by-side proof | Same day |
| **6** | **OOO / Auto-Reply** | Out-of-office with return date or backup contact | Pause sequence until return date + 2 business days; log backup contact if ICP | Automated tag |
| **7** | **Hard Unsubscribe / Hostile** | "Remove me", "Stop emailing", profanity | **Immediate global suppression** across all sequencers + CRM. Reply only if polite 1-line confirmation is appropriate; never pitch. | Immediate |

## 2. Eric's Sub-3-Sentence Reply Frameworks

Every reply must follow three rules: **under 60 words**, **plain text (no HTML banners or calendar-link spam)**, and **zero defensiveness**.

### Bucket 1 — Positive / Interested
> Appreciate it, {{First_Name}}. Do either **{{Day_1}} at {{Time_1}}** or **{{Day_2}} at {{Time_2}} {{TZ}}** work for a quick 15-min walkthrough of {{Named_Mechanism}}? Happy to work around your calendar too — here's my link if easier: {{Calendar_Link}}.

### Bucket 2 — "Send Me More Info"
> Totally fair — here's the 90-second breakdown (no fluff): {{Short_Link_Or_Loom}}.
>
> The short version: we help {{Peer_Type}} fix {{Operational_Pain}} via {{Named_Mechanism}} — {{Peer_Company}} saw {{Concrete_Result}} in {{Timeframe}}. Worth a 10-minute look if that lines up with what you're tackling this quarter?

### Bucket 3 — Soft Timing / "Check Back Later"
> Makes total sense — I'll circle back in **{{Target_Month}}** so I'm not cluttering your inbox before then. Quick question so I send something actually useful when I do: is {{Operational_Pain}} blocked by bandwidth right now, or just locked behind another project?

### Bucket 4 — Referral / Wrong Person
> Thanks for pointing me in the right direction, {{First_Name}} — appreciate it. Mind if I mention you suggested I reach out when I drop {{Referral_Name}} a quick note?

*(Then email the referral with subject `{{First_Name}} suggested I reach out` and cite the referral in sentence 1.)*

### Bucket 5 — Incumbent Vendor ("We already use X")
> Totally get it — most of our best customers were already on {{Incumbent}} when we first talked. We usually don't replace {{Incumbent}}; teams bring us in specifically for {{Specific_Gap_Incumbent_Misses}}.
>
> If I send a 1-page side-by-side showing where {{Named_Mechanism}} catches what {{Incumbent}} misses, worth a quick glance?

### Bucket 5b — Budget / Price Objection
> Fair enough — definitely not trying to force a new line item mid-quarter. If we run the free {{Lead_Magnet}} on {{Sample_Scope}} so you have the numbers ready for next budget cycle, want me to send that over?

### Bucket 6 — OOO / Auto-Reply
- Extract `return_date` -> reschedule next touch to `return_date + 2 business days`.
- If OOO names a backup who matches ICP titles, note them as a secondary contact (do NOT email both on the same day).

### Bucket 7 — Hard Unsubscribe / Hostile
- Add email + domain (if requested) to **global blocklist** immediately.
- Optional 1-line reply (only if not hostile): *"Done — removed you from our list and won't reach out again. Appreciate the note."*

## 3. Inbox-to-Meeting Conversion Audit

Track these weekly alongside `gtm-campaign-debugger`:
- **Positive Reply -> Meeting Booked:** Target **>= 45%**. If below 30%, your Bucket 1 & Bucket 2 replies are too slow (>2 hours) or too long (>75 words).
- **"Send More Info" -> Reply Back:** Target **>= 25%**. If below 15%, replace your generic PDF with a 90-second Loom or interactive asset (`gtm-lead-magnet-generator`).
