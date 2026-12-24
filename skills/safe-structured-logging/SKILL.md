---
name: safe-structured-logging
description: Review or add structured application logging and health checks without leaking secrets, personal data, or private route names. Use when a project adds logging, request tracing, or a health endpoint. Read-only unless the owner approved a change.
---

# Safe structured logging and health checks

Logs are copied, stored, and read by more people and tools than the app itself. Treat every log line as something that could be seen later. Run this only on projects the owner asked you to check.

## Hard rules

- Read-only unless the owner approved a specific change.
- Never print, copy, or store secret values. Never paste real log lines that contain personal data into a report.
- Do not change log drains, monitoring vendors, or alerting without the owner's yes. Prefer the platform's built-in logs over adding a new vendor.

## What good looks like

- One JSON object per line. Serialization escapes line breaks, so request data can't forge extra log lines.
- A request ID on each request, echoed in a response header. Accept an incoming ID only if it matches a short, strict character set and length.
- Errors are logged as the error type and a short machine code. Raw error messages and stack traces are not logged, because they often contain input, queries, or secrets.
- Sensitive fields are redacted by key name, including nested objects, objects inside lists, and camelCase variants: passwords, tokens, secrets, cookies, authorization headers, emails, phone numbers, addresses, message bodies.
- String values are scrubbed for token and key shapes, bearer headers, emails, and IP addresses. Private route names or secret path segments are replaced explicitly, not by accident.
- Scrubbing runs on a bounded slice of each string, and every pattern runs in linear time, so a long unauthenticated path can't make logging expensive.
- Logged paths come from the route template. Unmatched paths are logged as a fixed label, never as the raw request path.
- Logging never breaks a request: the logger catches its own failures. Depth and size are capped.
- Previously silent failures, such as swallowed exceptions in background syncs, are logged with a fixed code.

## Health endpoints

- A public health check returns only status and timing. No URLs, project references, keys, or error text. Send `Cache-Control: no-store`.
- A health check that touches private integrations is limited to admins or a dedicated monitor token, compared in constant time. Everyone else gets the same bare 404 as an unknown path.
- Use a low-privilege credential for dependency probes, set a short timeout, and don't follow redirects.
- Consider a small rate limit or short cache, so repeated checks don't burn a dependency's quota.

## What to check

- Search for direct console or print logging and for log calls that pass request bodies, headers, emails, or error objects.
- Feed the scrubber long, adversarial strings in a test and confirm it stays fast.
- Trigger errors in a test environment and read the log output for leaked values.
- Call each health endpoint signed out, as a non-admin, and as an admin, and compare the responses.

## How to report

- Describe the class of problem, not the target.
- Leave out identifiers: names, domains, URLs, emails, keys, internal paths.
