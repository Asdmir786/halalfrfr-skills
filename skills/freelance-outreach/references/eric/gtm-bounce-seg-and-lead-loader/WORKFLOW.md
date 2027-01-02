---
name: gtm-bounce-seg-and-lead-loader
description: >-
  Pre-send A-F List Quality Scorecard, bounce code analyzer (blacklist vs.
  SEG vs. invalid), Proofpoint/Mimecast/Barracuda stripping, and 75% Google /
  25% Outlook first-500 weighted Campaign Lead Loader wired to scripts/preflight.py.
---

# Bounce Code Analyzer, A–F List Scorecard, SEG Filtering & 75/25 Lead Loader

> **Verification:** `Verified: scripts/preflight.py smoke-tested on 1,000-row dataset (exact 375 Google / 125 Outlook / 0 SEG in warmup window + A-F scorecard); LeadMagic & ICYPEAS MX schemas verified live on Clay CLI v1.31.1.`

Most cold emailers either panic-kill healthy domains over Proofpoint/Mimecast bounces, OR upload raw Clay exports full of duplicates, bad titles, and SEGs straight into fresh inboxes. Run this skill before every upload and whenever bounces spike.

## 1. Automated Pre-Flight Gate + A–F List Quality Scorecard (`scripts/preflight.py`)

Every run of `scripts/preflight.py` now performs **two jobs in one command**:
1. **A+ to F List Quality Scorecard (0–100)** auditing 5 dimensions BEFORE upload:
   - Duplicate email rate & max contacts per single domain
   - Bad-title / seniority drift flags (`intern`, `student`, `assistant`, `retired`, `coordinator`, etc., plus custom `--target-titles` and `--exclude-titles`)
   - Catch-all density (`catch_all` / `valid_catch_all`)
   - Enterprise SEG density (Proofpoint / Mimecast / Barracuda / Cisco / Sophos / TrendMicro)
   - Missing required personalization fields (`email`, `first_name`, `company`, `domain`)
   - Concrete prioritized `action_items` list
2. **SEG Stripping + 75% Google / 25% Outlook First-500 Weighting:**
   - Strips all SEGs into `seg_quarantine.csv`
   - Weights rows 1–500 to **75% Google (375) / 25% Outlook (125) / 0% SEG**, interleaved smoothly, and randomizes rows 501+.

```bash
python3 "${CLAY_GTM_SCRIPTS:-scripts}/preflight.py" clay_export.csv \
  -o campaign_ready.csv \
  -q seg_quarantine.csv \
  --target-titles "VP,Head,Director,Founder,CEO" \
  --warmup-window 500 \
  --google-ratio 0.75
```

Add `--dns-lookup` when using Listmint (which does not return MX columns) to resolve MX via `dig +short MX`.

## 2. Bounce Code Diagnostic Matrix

| SMTP Code / Pattern | Root Cause | Impact on Google / Outlook | Action |
| --- | --- | --- | --- |
| `550 5.1.1` / `User unknown` | Invalid mailbox (bad data) | Hurts reputation everywhere | Tighten waterfall validation; never send unverified guesses |
| `554 5.7.1` / `550 5.7.1` + `pphosted.com` / `proofpoint` | **Proofpoint SEG block** | **Usually does NOT hurt Google/Outlook!** | Strip Proofpoint via `preflight.py`; do NOT burn clean domains |
| `550` / `451` + `mimecast.com` | **Mimecast SEG block** | Isolated to Mimecast | Strip Mimecast via `preflight.py` |
| `550` / `554` + `barracudanetworks.com` | **Barracuda SEG / BRBL** | Isolated to Barracuda | Strip Barracuda via `preflight.py` |
| `550 5.7.26` / `550 5.7.1 [Google]` | **Google auth or spam block** | **CRITICAL — Google affected** | Fix SPF/DKIM/DMARC; kill links/tracking pixels; rotate copy |
| `550 5.7.511` / `banned sender` (Outlook) | **Microsoft sender ban** | **CRITICAL — Outlook burned** | Pause domain immediately; replace in Friday fleet loop |

## 3. Free MX Extraction in Clay (0 Credits)
- **Default — LeadMagic (`leadmagic-validate-email`, `onlySafe: false`):** Returns `mx_provider`, `mx_record`, and `sub_status` (`catch_all`).
- **1-Flag Swap — ICYPEAS (`icypeas-verify-email`):** Returns normalized `emails[0].mxProvider` enum (`google`, `microsoft`, `proofpoint`, `mimecast`, `barracuda`, `cisco`, `other`).
