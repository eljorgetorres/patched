---
id: F-012
title: Other public write routes had no platform rate limit, and probe paths reached the app
severity: Medium
category: rate-limiting
stack: Vercel Firewall
fixed_on: 2026-12-19
verified_on: 2026-12-23
sources: Vercel WAF custom rules docs; Vercel WAF rate limiting docs
---

# F-012: Other public write routes had no platform rate limit, and probe paths reached the app

**Severity:** Medium · **Category:** rate-limiting · **Stack:** Vercel Firewall
**Fixed:** 2026-12-19 · **Verified:** 2026-12-23, by requesting common probe paths on the live sites with read-only requests and confirming each is refused with 403 while the homepage still loads; the rate-limit rules were verified by re-reading the active firewall configuration when they were applied, without load-testing

## What happened

A site I help with had a platform rate limit on its contact form, added earlier. Other public routes that accept writes, such as an anonymous telemetry endpoint and a signup endpoint, had no platform limit. Some of them relied only on a counter kept in memory, which doesn't hold across serverless instances.

Separately, requests for paths that only automated scanners ask for, such as environment files, repository metadata, and admin pages from other platforms, reached the app and got its normal not-found response.

## Why it matters

A limit on one public write route doesn't protect the others. Any public route that writes data or sends mail can be flooded, fill storage, or use up a quota. Scanner traffic isn't an attack by itself, but it adds load and noise, and if a sensitive file is ever exposed by mistake, scanners are the first to find it.

## Root cause

The earlier fix was scoped to the form that had been reported. Nobody listed every public route that accepts writes and checked each one for a limit. Probe paths were left to the app because they returned 404 anyway.

## The fix

- I listed every public route that accepts writes and added a platform rate-limit rule for each one that didn't have a limit, matched by method and path prefix.
- I kept the checks inside the app as a second layer.
- I added a firewall rule on each active project that refuses requests for common probe paths before they reach the app.
- I turned on the platform's bot protection in log-only mode, so it records what it would flag without challenging visitors or search crawlers. Whether to tighten it is a later decision, based on the logs.
- I re-read the active firewall configuration after each change, and requested the probe paths on the live sites to confirm they are refused while normal pages still load.

## Check your own project

1. List every public route that accepts POST or writes data, not just the contact form.
2. For each one, check whether a platform rate-limit rule covers it, including its subpaths.
3. With read-only requests, ask for a few common probe paths and see whether the platform or the app answers.
4. Re-read the active firewall configuration after changes. Don't load-test live routes.
5. If you turn on bot protection, start in log-only mode and review the logs before blocking anything.

## Residual risk / what this doesn't cover

Per-address limits don't stop a distributed flood. A path-based deny list covers only the probes you listed. Log-only bot protection records traffic but doesn't block it. New public routes need the same check when they are added.

## References

- Vercel, WAF custom rules: https://vercel.com/docs/vercel-firewall/vercel-waf/custom-rules
- Vercel, WAF rate limiting: https://vercel.com/docs/vercel-firewall/vercel-waf/rate-limiting
