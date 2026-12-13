---
name: fix-verify-ship-loop
description: Ship approved security fixes without breaking login or contact forms. Use after an audit, when the owner has approved a defined set of changes. Verify each fix and stop on anything that still needs the owner.
---

# Fix, verify, and ship (without breaking login or forms)

## Before you change anything

- Re-read the owner's approval. Do only the items they approved. MFA enrollment, DNS, key rotation, and similar operator-only steps stay on their list.
- Snapshot the behavior you must keep: sign-in still works; public pages still load; contact forms still accept a valid submission; previews still require a login.
- Do not print secret values when you retarget environment variables. Prefer "change targets, leave values alone."

## Order of work

1. Code fixes that can go in a reviewed pull request (headers, robots, gitignore, path 404s, origin allow-lists, keeping internal route names out of client bundles).
2. Approved platform config (environment targets, firewall rate limits, storage caps and list policies).
3. Approved database migrations (default-privilege revokes first; schema moves only with a plan).
4. Leave DNS and MFA for the owner unless they have already made the change and asked you to verify it.

## Verification

- For a path-block: the internal URL returns 404, and the function it supported still answers as before (for example, GET on a POST-only form route still returns 405).
- For storage: a known published public object still returns 200 with the same type; do not list a bucket just to prove listing is denied if that would expose private file names.
- For environment targets: re-read names and targets only (`decrypt` off) and confirm privileged variables are Production-only.
- For firewall rules: confirm the rule is on the active config. Do not load-test the live form.
- For metadata and redirects: robots, sitemap, and Open Graph point at the canonical host; platform aliases redirect if that was in scope.
- Run the project's existing tests and lint. Add a focused test when you change origins or path blocks.

## Merge and deploy rules

- Follow the owner's merge policy. A small site may allow self-merge after green checks and a reviewed diff; others need an explicit go-ahead.
- Do not merge or deploy a change that would lock you out of your own login, disable a live form, or advertise a private area in `robots.txt`.
- If a fix and a risky experiment are bundled, ship the fix only.
- Write down what shipped, what is still open, and what only the owner can do. One status note is enough; do not send surprises.

## Stop conditions

- Stop if a change would require a new secret value, a DNS edit you were not given, or a production data rewrite.
- Stop if verification shows the form or login is broken, and roll back or revert rather than pushing onward.
- Leave residual risks visible (for example, a default setting you chose not to change yet) instead of quietly expanding scope.
