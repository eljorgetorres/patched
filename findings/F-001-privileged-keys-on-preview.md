---
id: F-001
title: Privileged keys were also available to preview deployments
severity: Medium
category: secrets-scoping
stack: Vercel, Supabase, Next.js
fixed_on: 2026-11-20
verified_on: 2026-11-20
sources: Vercel environment variables docs; OWASP Secrets Management cheat sheet
---

# F-001: Privileged keys were also available to preview deployments

**Severity:** Medium · **Category:** secrets-scoping · **Stack:** Vercel, Supabase, Next.js
**Fixed:** 2026-11-20 · **Verified:** 2026-11-20, by re-reading the project's environment variable names and targets (values untouched)

## What happened

On a site I help with, a few privileged variables were set for every environment, not just Production. That included the database's service-level key, the key for the email API, and the address that receives form mail. So every preview deployment of the project could read them.

Preview deployments were already behind a login, which limited the risk. But the setting was wider than it needed to be.

## Why it matters

Preview deployments run whatever code is on a branch, including half-finished code and code from pull requests. The more places a powerful key lives, the more ways it can leak: a debug log, a test route, a dependency change, or a collaborator's branch. A service-level database key skips row security, and an email key can send mail as your domain. Neither belongs anywhere you don't need it.

## Root cause

Vercel's default when you add a variable is to tick every environment. I added the variables quickly, left the defaults, and never went back to narrow them.

## The fix

I changed the targets of the privileged variables so they apply to Production only. I didn't read or re-enter any values, just changed where each variable applies. The public, publishable values that the browser needs stayed on Production and Preview.

The trade-off is that preview deployments can no longer send mail or use the privileged database key. That is the point. If a preview needs one of these, give it a separate, low-privilege test credential instead.

## Check your own project

1. List your project's environment variables with their targets. Names and targets only, never values.
2. Mark each as public (safe to ship to a browser) or privileged (server-only).
3. Confirm every privileged variable is Production only.
4. Check that no privileged variable has a public prefix that would bundle it into client code.
5. After changing targets, confirm the existing Production deployment still shows the same variables.

## Residual risk / what this doesn't cover

Narrowing targets doesn't protect a key that has already been exposed somewhere else. If a privileged key ever sat in a place you don't trust, rotate it. Production-only also doesn't help if the Production code itself leaks the value.

## References

- Vercel, Environment variables: https://vercel.com/docs/environment-variables
- Vercel, Sensitive environment variables: https://vercel.com/docs/environment-variables/sensitive-environment-variables
- OWASP, Secrets Management Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html
