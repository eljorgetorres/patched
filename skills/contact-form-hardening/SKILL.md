---
name: contact-form-hardening
description: Review and harden public contact or quote forms without breaking mail delivery. Use when a site has a public POST endpoint that sends mail or accepts inquiries. Prefer durable rate limits and fail-closed config.
---

# Contact form hardening

The form must keep working for a real visitor. Do not submit live test mail unless the owner asked for one labeled test.

## What good looks like

- Recipient and "from" addresses come only from the environment, never from the request body.
- Mail API keys are send-only, restricted to the sending domain, and Production-only.
- Validation, size caps, a honeypot, and generic error messages (no stack traces, no inbox addresses).
- Origin checks in production that do **not** include localhost or loopback.
- A rate limit that holds across serverless instances (platform firewall or a shared store), not only a process-local map.
- Open and click tracking off unless there is a reason. No extra webhooks you do not use.

## What to inspect (read-only first)

- GET/HEAD/OPTIONS on the endpoint: expected methods, CORS (the form should not be freely callable from any origin), no verbose errors.
- Source and config: limiter implementation, allow-list, env targets, and whether secrets appear in the client.
- Whether a platform firewall rule already covers the path. Do not load-test the live form.
- If the site has other public POST endpoints, check those too. A database-backed cap plus a memory limiter is stronger than memory alone.

## Shipping a fix

- Keep application checks in place when you add a firewall rule. Stack them.
- Do not combine a behavior change (validation, recipient, honeypot) with a header or firewall change in a way that makes failures hard to diagnose.
- After deploy: OPTIONS/GET still behave as before; a real approved test (if the owner asked) still sends; unauthenticated noise is limited.
- If internal source files for the handler were publicly downloadable, block those paths in the same pass — without ignoring the function directory itself.
