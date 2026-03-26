# OpenClaw cron delivery vs runtime behavior

## Context
Goal:
- Deliver a daily health report automatically to chat

## Symptoms
- The original cron job executed successfully
- The original cron job did not deliver to chat
- A new cron job delivered successfully
- Even after delivery was fixed, the final rendered output could still drift from the exact requested format

## Root cause
Primary cause:
- OpenClaw job shape and delivery-plan compatibility

Details:
- `main + systemEvent` executed but resulted in `lastDeliveryStatus = not-requested`
- `isolated + agentTurn + announce/last` delivered successfully

## What was not the root cause
- Not a cron scheduling failure
- Not mainly an OpenAI, Gemini, or paid API quality issue
- Not a `jobs.json` persistence failure for the working v2 prompt

## Evidence
### Old/original cron
- Job ID: `2338f301-965a-42fc-be6f-cbc1ec927349`
- `sessionTarget = main`
- `payload.kind = systemEvent`
- `lastDeliveryStatus = not-requested`

### New working cron
- Job ID: `813d1477-7e1d-4883-8c8f-68434ddad597`
- `sessionTarget = isolated`
- `payload.kind = agentTurn`
- `delivery.mode = announce`
- `delivery.channel = last`
- `lastDeliveryStatus = delivered`

## Prompt/render finding
- The working v2 prompt was persisted correctly in `jobs.json`
- Extra footer text seen in delivered output was not found in `jobs.json`
- Conclusion: persisted prompt and final delivered render are not always identical

## Telegram findings
- `enabled = true`
- `dmPolicy = pairing`
- `groupPolicy = allowlist`
- `streaming = partial`

Interpretation:
- Telegram was not broken
- The `doctor` warning matched a closed-by-design posture
- DM usage was verified
- A concrete group allowlist entry was not found in visible config files during inspection
- `security audit --deep` still reported `groups: open=0, allowlist=1`, which suggests allowlist logic exists in runtime even if not obvious in visible storage

## Health and security checks
### Doctor
Findings were non-blocking for this case:
- Telegram plugin loaded correctly
- Memory search warning was unrelated to cron delivery
- No evidence of a general runtime failure affecting the cron case

### Deep security audit
Result:
- `0 critical`
- `1 warn`
- `1 info`

Relevant findings:
- `gateway.trusted_proxies_missing` is only important if the Control UI is exposed behind a reverse proxy
- `groups: open=0, allowlist=1` confirmed a closed group posture at runtime

## Commands used
    openclaw doctor
    openclaw security audit --deep
    openclaw cron list
    openclaw cron disable 2338f301-965a-42fc-be6f-cbc1ec927349

## Lessons learned
1. Do not blame the model first
2. Separate model/API issues from orchestration/runtime issues
3. A persisted prompt is not always the same as the final delivered render
4. A paid API does not fix delivery-plan bugs, policy issues, or immature runtime behavior
5. In agent systems, architecture around the model often matters more than the model tier itself

## Current status
- Old cron disabled
- New cron active
- Delivery path validated
- Final automatic run still pending next-day observation for end-to-end confirmation
