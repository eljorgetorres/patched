---
name: hosting-env-headers-audit
description: Read-only audit of Vercel (or similar) environment targets, deployment protection, firewall, and response headers. Use when checking whether secrets are scoped correctly and whether previews and headers are locked down.
---

# Hosting environment and headers audit

For a project on Vercel or a similar host, with the owner's permission.

## Hard rules

- Inventory environment **names, types, and targets only**. Never decrypt, print, or rewrite secret values.
- Do not change environment targets, firewall, domains, or protection settings unless the owner already approved that exact change.
- Do not treat connector access as a reason to tighten or loosen production config on your own.

## What to check

- Which variables are present, and whether privileged ones (service role, mail API keys, recipient addresses, webhook or cache-purge secrets) are Production-only.
- Public or publishable keys may reasonably be on Preview. Say so, rather than moving them blindly.
- Deployment protection: unique preview and git aliases should require a login. Custom production domains should stay public if the site is meant to be public.
- The assigned production alias is often public even when previews are protected. Recommend a redirect to the canonical host rather than leaving a second origin.
- Firewall or WAF: note whether a custom rate-limit rule exists on form and other unauthenticated POST paths. Do not load-test a live rule.
- Response headers on the canonical host vs on platform aliases (HSTS differences are common).
- Whether `X-Powered-By` is hidden, production source maps are off, and test-only routes are closed (flags and secrets not present on the project).
- Content security policy: whether `script-src` allows `'unsafe-inline'` or `'unsafe-eval'`, whether a nonce changes on every request, and whether more than one policy header is sent.
- HSTS: lifetime, `includeSubDomains`, and whether every subdomain in use works over HTTPS.

## How to recommend a change

- Env-target changes, firewall rules, and domain redirects need the owner's yes.
- Header tidy-ups (`poweredByHeader: false`, a robots file that does not name private areas) can usually go in a reviewed pull request.
- After an approved env-target change, confirm existing Production deployments still have the same *targets*; do not re-enter values.
- After a firewall rule, do not hammer the live form. Note that you did not load-test it.
