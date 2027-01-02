---
name: gtm-deliverability-friday-report
description: >-
  Email deliverability diagnostics and Weekly Friday Domain Fleet Loop
  (Keep / Throttle / Promote Standby / Buy Replacement) with concrete CSV
  export mappings for Smartlead, Instantly, EmailBison, and Clay Sequencer,
  whole-domain statistical floors (200+ sends AND 30+ days age), and human
  approval gates.
---

# Email Deliverability & Weekly Friday Domain Fleet Loop

Diagnosis tells you a domain is sick. This skill decides — **every Friday** — whether a domain stays active, gets throttled, gets retired, or gets replaced by a pre-warmed standby domain, using **hard statistical floors instead of gut feel**.

## 1. How to Get Your Data Into the Friday Report (Concrete Exports)

Export your 7-day and 30-day **sender/mailbox performance CSV** every Friday morning from whichever sequencer you use, then drop it into your agent chat (or pass it alongside your DNS/Google Postmaster snapshot):

| Sending Platform | Where to Export (30 Seconds) | Columns to Map -> Standard Schema |
| --- | --- | --- |
| **Smartlead** | Email Accounts -> Export CSV + Campaign Analytics (last 7d) | `from_email` (extract root domain), `sent_count`, `bounced_count`, `reply_count`, `warmup_reputation`, `created_at` |
| **Instantly** | Accounts -> Analytics -> Export CSV (7d & 30d windows) | `email` (extract root domain), `sent`, `bounced`, `replied`, `warmup_score`, `domain_age_days` |
| **EmailBison** | Sender Emails -> Performance -> Export CSV | `sender_email` (extract root domain), `emails_sent`, `bounces`, `replies`, `warmup_inbox_pct`, `added_date` |
| **Clay Sequencer** | Sequencer -> Mailboxes -> Export Activity CSV | `mailbox_address` (extract root domain), `total_sent`, `hard_bounces`, `replies`, `provider` |

**Required Minimum Columns per Domain (Roll up all inboxes sharing the same root domain!):**
`domain, domain_age_days, sends_7d, sends_total, hard_bounces_7d, replies_7d, google_warmup_pct, outlook_warmup_pct, spf_dkim_dmarc_pass, blacklist_hits`

> If a user only has a raw mailbox export without Google vs. Outlook warmup split, ask for their **Google Postmaster spam rate** + **warmup inbox %** and explicitly flag any missing fields as `UNKNOWN — verify before retiring`.

## 2. Non-Negotiable Fleet Governance Rules

1. **Whole-Domain Level Only:** Never cherry-pick or cancel 1 inbox on a burned domain while keeping the other 2 inboxes on that same domain. Domain reputation is shared — **Keep, Throttle, or Retire applies to the entire domain.**
2. **Hard Statistical Floors Before Retiring a Domain:** Never retire/cancel a domain on a fluke day. A domain can only be marked **RED (Retire/Replace)** on reply/bounce performance once it clears BOTH floors:
   - **>= 200 cold sends** over its evaluation window, **AND**
   - **>= 30 days of domain age** (including 14–21 days warmup).
   - *(Exception: Confirmed Spamhaus DBL/ZEN listing or permanent Microsoft/Google domain ban triggers immediate pause regardless of age.)*
3. **Human Approval Gate:** The Friday report is **read-only by default**. Never cancel domain subscriptions or delete inboxes automatically — present the Keep / Throttle / Promote / Buy plan and wait for explicit human confirmation.
4. **Always Maintain a 20–30% Standby Pool:** Keep reserve domains warming for 14+ days so retiring a Red domain never drops your Monday send capacity.

## 3. Domain Fleet Traffic-Light Rubric

| Metric | Green (KEEP) | Yellow (THROTTLE) | Red (RETIRE & REPLACE*) |
| --- | --- | --- | --- |
| **Hard Bounce Rate (7-day)** | < 1.5% | 1.5% – 3.0% | > 3.0% (after verifying SEGs aren't the sole cause!) |
| **Cold Reply Rate (after 200+ sends & 30d+)** | >= 1.5% | 1.0% – 1.49% | < 1.0% (fails the 1% rule) |
| **Warmup Placement (Google)** | >= 95% | 88% – 94% | < 88% |
| **Warmup Placement (Outlook)** | >= 85% | 70% – 84% | < 70% |
| **Spam Complaints (Postmaster)** | < 0.10% | 0.10% – 0.25% | >= 0.30% |
| **DNS Auth & Blacklists** | SPF/DKIM/DMARC PASS; clean | Minor RBL / missing DMARC | SPF/DKIM FAIL or Spamhaus/Barracuda listed |

**Must verify bounce codes by MX (`gtm-bounce-seg-and-lead-loader`) before retiring — if bounces are 80% Proofpoint/Mimecast while Google/Outlook are clean, strip SEGs instead of burning the domain.*

## 4. Fleet Capacity & Replacement Math

Calculate every Friday:
- `Domains_To_Retire` = count of Red domains clearing the 200-send / 30-day floor (or Spamhaus-banned)
- `Standby_To_Promote` = `min(Domains_To_Retire, Warmed_Standby_Domains_14d_Plus)`
- `New_Domains_To_Buy` = `max(0, Target_Standby_Pool - (Remaining_Standby - Standby_To_Promote))`
  *(Target Standby Pool = 25% of Active Fleet; assume 2–3 inboxes/domain at 25–30 cold sends/inbox/day.)*

## 5. Weekly Friday Domain Health Report Template

```markdown
# Weekly Friday Domain Fleet Report — [YYYY-MM-DD]

## Fleet Summary
- **Active Domains:** [N] ([G] Keep | [Y] Throttle | [R] Retire)
- **Warmed Standby Pool (14d+):** [S] | **New Domains to Buy Today:** [B]
- **7-Day Totals:** [Sends] sends | [Bounce%] hard bounce | [Reply%] reply rate

## 1. RETIRE & REPLACE (Approval Required Before Cancelling)
| Domain | Age (d) | Sends | Bounce % | Reply % | Google / Outlook Place | Root Cause | Action |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| example-mail.com | 48 | 620 | 3.9% | 0.4% | 82% / 51% | Outlook junk + <1% rule | Pause cold; approve cancel |

## 2. THROTTLE TO WARMUP-ONLY (7-Day Watch)
| Domain | Age (d) | Sends | Bounce % | Reply % | Watch Signal | Action |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| outreach-example.com | 34 | 260 | 1.9% | 1.2% | Outlook dipping (76%) | Drop to 15/day + warmup |

## 3. KEEP (Healthy) & STANDBY PROMOTIONS
- **Keep:** [G] domains averaging [X]% reply rate and [Y]% hard bounce.
- **Promote Monday:** Move [Standby_To_Promote] warmed domains (>14d) into active rotation.
- **Buy Today:** Order [New_Domains_To_Buy] fresh domains (configure SPF/DKIM/DMARC + 14–21d warmup).
```
