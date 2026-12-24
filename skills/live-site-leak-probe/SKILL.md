---
name: live-site-leak-probe
description: Read-only probe of a site you own for public leaks and missing hardening. Use when asked to check a live site for exposed files, keys, previews, headers, or data leaks. No exploits, no load tests, no form posts.
---

# Live site leak probe (read-only)

Run this only against sites the owner asked you to check.

## Hard rules

- Read-only. Plain GET, HEAD, and OPTIONS only.
- No attacks, fuzzing, brute force, load tests, or form submissions.
- Never print or copy secret values. If you find an exposed secret, record the file, line, or URL — not the value.
- Do not change production, DNS, environment, keys, or database state.
- Do not probe signed-in areas. Confirm they exist from public hints only, then stop.
- Write findings even if the window is short. Rank Critical, High, Medium, and Low. Each finding gets evidence, a fix, and either "ready as a pull request" or "needs the owner to approve a production change."

## What to check

- Public HTML and JavaScript bundles for environment keys, service-role material, mail keys, tokens, and private identifiers that should not ship to the client.
- Common leak paths: `.env`, `.git`, `package.json`, config files, swagger/openapi, directory listings, `*.map` source maps.
- Whether internal source directories, tests, and docs are downloadable on a static-file deploy.
- Preview, git, and unique deployment aliases: they should require a login. Note if the assigned production alias is a second public origin.
- Security headers: CSP, HSTS, frame policy, `X-Content-Type-Options`, Referrer-Policy, Permissions-Policy, `X-Powered-By`.
- `robots.txt` and sitemap: they must not advertise private areas; they must point at a hostname the project actually serves.
- CORS on documents vs on form or API endpoints.
- Verbose errors, stack traces, and debug or playground routes in production.
- Public APIs: method allow-lists, generic errors, presence of a rate limit (do not POST to test it).
- Source and configuration files of server apps on hosts that serve deployment files before rewrites. Request repository paths directly, not only linked paths.

## How to report

- Start with what already looks solid so the owner is not left guessing.
- Do not include reproduction payloads or word-for-word copies of internal source. Describe the class of file or header and why it matters.
- Call out anything you could not check (blocked DNS, dashboard-only settings, HTTP-only probes that failed in your environment).
