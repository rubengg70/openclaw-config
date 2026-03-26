# OpenClaw 2026-03-26 investigation log

## Purpose
This file is a fuller technical case log for personal reference.
It complements the shorter postmortem at:

- `docs/postmortems/openclaw-cron-delivery-vs-runtime-behavior.md`

This note is intentionally more detailed and keeps investigation context that would be too noisy for the shorter postmortem.

---

## Scope of this investigation
Main goals during this session:
- verify why the daily health report cron behavior was inconsistent
- separate execution, delivery, and final rendered output problems
- verify what was really persisted versus what was only claimed by the bot
- validate Telegram security posture and warnings from `doctor`
- validate the local GitHub repo state and preserve findings in the repository

---

## High-level conclusion
The main issue investigated was primarily an OpenClaw runtime/orchestration issue, not a paid model/API issue.

More specifically:
- the old cron job executed but did not request chat delivery
- the working v2 cron job did deliver
- final rendered output could still drift from the persisted prompt
- Telegram warnings were mostly consistent with a closed-by-design security posture
- visible disk inspection did not prove a concrete Telegram group allowlist entry, but runtime audit strongly suggested allowlist logic exists

---

## Investigation timeline

### 1) Delivery problem separated from formatting problem
A key step was recognizing that the case had two different layers:

1. execution and delivery
2. final output formatting / render obedience

This mattered because the system could:
- run a cron successfully
- fail to request delivery
- or deliver successfully but still render extra text or drift from the requested structure

This distinction became central to the whole case.

---

### 2) Old/original cron job identified as non-delivery-compatible
The original cron job was:

- Job ID: `2338f301-965a-42fc-be6f-cbc1ec927349`

Verified shape:
- `sessionTarget = main`
- `payload.kind = systemEvent`

Verified state:
- it executed successfully
- `lastDeliveryStatus = not-requested`

Interpretation:
- this job was not the correct shape for chat delivery in this OpenClaw runtime
- it was not a generic cron failure
- it was a delivery-plan compatibility problem

This was one of the most important findings of the case.

---

### 3) New v2 cron job identified as working delivery path
The working cron job was:

- Job ID: `813d1477-7e1d-4883-8c8f-68434ddad597`

Verified shape:
- `sessionTarget = isolated`
- `payload.kind = agentTurn`
- `delivery.mode = announce`
- `delivery.channel = last`

Verified state:
- enqueue succeeded
- delivery happened
- `lastDeliveryStatus = delivered`

Interpretation:
- the delivery pipeline itself was working
- scheduling was not the root issue
- the main root cause was job shape / delivery-plan compatibility

---

### 4) Checksum and persistence claims were verified by terminal
At one point, the bot referenced checksum-related confirmation.
This needed terminal validation.

What was verified:
- real cron storage file: `/home/node/.openclaw/cron/jobs.json`
- real SHA256 existed for the file
- there was no `checksum` field stored inside `jobs.json`

Interpretation:
- the checksum existed as a real file hash
- but it was not a persisted field inside the cron JSON structure
- part of the bot narrative was therefore broader than what was literally stored in the file

This was important because it separated:
- real persistence
- versus narrative claims around persistence

---

### 5) Prompt persistence versus delivered output was separated
The v2 cron prompt was searched directly inside `jobs.json`.

Verified:
- the core prompt and final lines such as `Output only the report body.` were persisted in the file
- extra footer text seen in one delivered report was not found in `jobs.json`

Interpretation:
- the prompt was stored correctly
- the final delivered output was not a perfect mirror of the persisted prompt
- therefore, persisted prompt and final render must be treated as separate layers

This is another key lesson from the case.

---

### 6) The unwanted extra footer was treated as render/runtime behavior
One report included extra text that was not wanted, such as an automatic-style footer/explanation.

That text was not found in `jobs.json`.

Interpretation:
- the extra footer did not come from persisted cron text
- it came later in the generation/render path
- this reinforced the conclusion that final output drift can happen above or around persistence

---

### 7) Old cron was disabled to reduce ambiguity
Once the old cron was confirmed as not useful for chat delivery, it was disabled.

Verified:
- old cron `2338f301-965a-42fc-be6f-cbc1ec927349` was disabled successfully
- `openclaw cron list` then showed only the working v2 cron active

Why this mattered:
- it removed future ambiguity
- it prevented confusion between a working and a non-working job
- it cleaned the runtime for the next-day observation

This was an important operational cleanup step.

---

## Telegram investigation

### 8) `doctor` warning created confusion
`openclaw doctor` reported Telegram plugin health as OK, but also warned in a way that sounded like first-time setup behavior.

That initially raised doubt because Telegram had already been configured intentionally with a restricted posture.

This led to a focused Telegram review.

---

### 9) Telegram policy was read from config
`openclaw.json` showed:

- `enabled = true`
- `dmPolicy = pairing`
- `groupPolicy = allowlist`
- `streaming = partial`

Interpretation:
- DMs are intentionally restricted through pairing
- groups are intentionally restricted through allowlist
- the warning from `doctor` was therefore consistent with the actual security posture

This changed the reading from:
- "Telegram may be broken"
to:
- "Telegram warning is probably expected by design"

---

### 10) Visible group allowlist entry was not found in obvious files
Searches were performed across visible files under `.openclaw` for:
- group allowlist references
- chat IDs
- group IDs
- obvious Telegram group storage

Findings:
- visible sessions proved DM interaction with `telegram:8785299566`
- no visible `telegram:-...` group entry was found in inspected sessions
- no obvious allowlist JSON/DB/store file for Telegram groups was found in visible storage

Interpretation:
- DM usage was clearly proven
- group allowlist persistence was not proven in visible files
- either the allowlist is stored elsewhere or the specific group had not been visibly persisted in the inspected storage

---

### 11) Runtime security audit suggested allowlist logic exists
`openclaw security audit --deep` produced an attack surface summary showing:

- `groups: open=0, allowlist=1`

Interpretation:
- runtime behavior strongly suggested that group allowlist logic was active
- even though a concrete visible allowlist entry was not found in the files inspected

This was one of the reasons the final Telegram conclusion stayed nuanced rather than absolute.

---

## Health and security validation

### 12) `doctor` findings
`openclaw doctor` did not indicate a broad runtime collapse.

Important takeaways:
- Telegram plugin loaded correctly
- agent `main` existed
- the warning about memory search / embeddings was unrelated to this cron case
- the doctor output was useful, but some warnings had to be interpreted carefully in context

Interpretation:
- no evidence of a general runtime failure that would invalidate the cron findings

---

### 13) `security audit --deep` findings
The deep security audit returned:

- `0 critical`
- `1 warn`
- `1 info`

The main warning was:
- `gateway.trusted_proxies_missing`

Interpretation:
- important only if the Control UI is exposed behind a reverse proxy
- not a blocker for the cron case if the UI remains local-only

The info section confirmed:
- closed group posture
- personal assistant trust model
- browser control enabled
- hooks disabled

Overall reading:
- no major security surprise was uncovered during this audit

---

## Git and GitHub follow-through

### 14) Local repo path had to be rediscovered first
At one point, Git commands were run from `/root`, which was not a Git repo.

A search was then performed to locate the correct repo path.

Verified local repo path:
- `/root/git-hub/openclaw-config`

This mattered because documentation needed to be preserved in the correct repository.

---

### 15) GitHub remote and branch were verified
Once inside the correct repo, Git showed:

- `origin = git@github.com:rubengg70/openclaw-config.git`
- current branch = `main`
- branch tracking `origin/main`

This confirmed the Pi repo was connected to the expected GitHub project.

---

### 16) The shorter postmortem was added first
A short technical postmortem was created at:

- `docs/postmortems/openclaw-cron-delivery-vs-runtime-behavior.md`

It was then:
- committed
- pushed
- verified against `origin/main`

This provided a clean summary of the case.

---

### 17) Need for a fuller reference note was identified
After review, it became clear that the short postmortem was good as a clean summary, but too short to preserve the full working memory of the session.

This led to the decision to also keep a longer case note for personal later review.

That is the role of the current file.

---

## Commands that mattered most
Below are the commands that mattered most conceptually during the case.

### Cron and runtime inspection
    openclaw cron list
    openclaw cron disable 2338f301-965a-42fc-be6f-cbc1ec927349

### Direct file verification
    sha256sum /home/node/.openclaw/cron/jobs.json
    grep -nE "2338f301|813d1477|Daily Instant Health Report" /home/node/.openclaw/cron/jobs.json

### Telegram and config inspection
    sed -n '/"telegram"[[:space:]]*:[[:space:]]*{/,/^[[:space:]]*}/p' /home/node/.openclaw/openclaw.json
    grep -nE '"from": "telegram:|"to": "telegram:' /home/node/.openclaw/agents/main/sessions/sessions.json

### Runtime health and security
    openclaw doctor
    openclaw security audit --deep

### Git verification
    git remote -v
    git status -sb
    git branch -vv
    git fetch origin
    git rev-parse HEAD
    git rev-parse origin/main

---

## Architectural lessons
This investigation reinforced several system-level lessons.

### 1) Do not blame the model first
A premium API or stronger model does not automatically fix:
- cron delivery shape
- runtime policies
- session routing
- wrapper/render behavior
- immature orchestration

### 2) Separate execution from delivery
A job can execute successfully and still fail to request delivery.

### 3) Separate delivery from final render
A delivered message can still drift from the exact persisted prompt.

### 4) Separate visible config from runtime behavior
A security policy may be obvious in config, while the exact runtime storage of its allowlist may remain non-obvious.

### 5) Preserve both short and long documentation
A clean postmortem is useful.
A fuller investigation log is also useful when the session is long and has many branches.

---

## What remains open
As of this note, the following point remained open:

- next-day observation of the automatic cron run, to confirm end-to-end behavior in normal scheduled conditions

Everything else was sufficiently clarified for a temporary close.

---

## Current working state at close
At the end of this session:

- old non-delivery cron was disabled
- new delivery-compatible cron remained active
- core root cause had been isolated to runtime/orchestration behavior
- Telegram posture was understood as closed-by-design
- no visible file-based proof of a specific Telegram group allowlist entry had been found
- GitHub documentation had been updated successfully
