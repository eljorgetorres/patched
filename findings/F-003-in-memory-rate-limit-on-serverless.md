---
id: F-003
title: A rate limit kept in memory didn't limit anything on serverless
severity: Medium
category: rate-limiting
stack: Vercel, Next.js
fixed_on: 2026-11-20
verified_on: 2026-11-20
sources: Vercel WAF rate limiting docs; OWASP Input Validation cheat sheet
---

# F-003: A rate limit kept in memory didn't limit anything on serverless

**Severity:** Medium · **Category:** rate-limiting · **Stack:** Vercel, Next.js
**Fixed:** 2026-11-20 · **Verified:** 2026-11-20, by reading the active firewall configuration (I didn't load-test the live form)

## What happened

A site I help with has a contact form that sends an email. I had protected it with a counter held in the function's memory. On a serverless platform, requests can land on different short-lived instances that don't share memory. The counter often starts from zero, so in practice the form had no effective limit.

## Why it matters

A public form that sends email can be used to flood an inbox, burn through sending quota, or hurt the sending domain's reputation. Nobody has to sign in to do it.

## Root cause

I wrote a limiter for a long-running server and ran it on a platform where instances come and go and don't share state.

## The fix

I added a rate-limit rule in the platform's firewall for the form's route. The platform enforces it before the function runs, so it doesn't depend on which instance picks up the request. I kept the in-app checks as a second layer: size caps, a honeypot field, and generic error messages. I picked the threshold to be comfortable for a real visitor and tight for a script.

## Check your own project

1. List every public POST route, especially ones that send mail or write data.
2. Search your code for counters in module-level variables or in-memory maps.
3. Open your host's firewall or WAF settings and confirm a rate-limit rule covers each route.
4. Don't load-test a live form. Read the rule instead.
5. Keep the app-level checks too. Stack the layers.

## Residual risk / what this doesn't cover

A per-IP limit doesn't stop a distributed flood or a determined attacker with many addresses. It cuts casual abuse. Routes that aren't covered by a rule still need their own limit. Validation and bot checks matter as well.

## References

- Vercel, WAF rate limiting: https://vercel.com/docs/vercel-firewall/vercel-waf/rate-limiting
- OWASP, Input Validation Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html
- OWASP, Error Handling Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Error_Handling_Cheat_Sheet.html
