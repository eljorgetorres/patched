---
id: F-008
title: Static pages were shared across origins, and local addresses were allowed in production
severity: Low
category: cross-origin-policy
stack: A static site host
fixed_on: 2026-12-16
verified_on: 2026-12-16
sources: OWASP HTML5 Security Cheat Sheet
---

# F-008: Static pages were shared across origins, and local addresses were allowed in production

**Severity:** Low · **Category:** cross-origin-policy · **Stack:** A static site host
**Fixed:** 2026-12-16 (localhost part earlier) · **Verified:** 2026-12-16, by reading response headers on the live sites with read-only requests, including requests that carried local and foreign Origin headers

## What happened

Two cross-origin settings on sites I help with were looser than they needed to be.

1. **Wildcard on static files.** Pages, images, scripts, stylesheets, robots and sitemap files, and not-found responses were sent with `Access-Control-Allow-Origin: *`. That header tells browsers that any other website may read the response.
2. **Local addresses allowed in production.** The contact form's server endpoint decided which origins could read its responses from an allow-list, and that list always included local development addresses, even in production.

## Why it matters

By default, browsers stop one website from reading another website's responses unless the second one allows it. A wildcard removes that protection for anything it covers. For public pages the practical risk is small, but it means any site can pull the content directly from a visitor's browser, and it becomes a real problem as soon as a response contains something that isn't meant to be public, such as a page that varies by user. Allowing local development addresses in production means a page served from someone's own machine counts as a trusted origin.

## Root cause

- The wildcard came from the hosting platform, which added the header to static responses. It wasn't set anywhere in the site's own code or configuration, so it was easy to miss.
- The origin allow-list was written once for local development and production together, without limiting the development addresses to development.

## The fix

- I removed the local development addresses from the production allow-list. They are allowed only outside production now.
- I first tried removing the wildcard in the site's request proxy. That didn't work on every site: the proxy's own headers appeared, but the wildcard was still there, because the platform adds it later, at the edge.
- The fix that worked was a rule in the platform's routing configuration that deletes the `Access-Control-Allow-Origin` response header for every path. It runs at the platform layer, after the header is added.
- On one site, some pages kept showing the wildcard for a while after an earlier change, because they were older cached copies. After the platform-level fix, the responses were fresh and had no wildcard.

## Check your own project

1. With read-only requests, fetch your homepage, a few other pages, static files, robots and sitemap files, and a missing page, and look for `Access-Control-Allow-Origin`.
2. Repeat with an `Origin` header set to another site, and to a local development address.
3. Check your API routes separately. They may set cross-origin headers on purpose, and those should allow only the origins you intend.
4. If you remove a header in application code or middleware and it still appears, suspect that the host adds it later, and remove it in the host's own configuration.
5. After a change, look at cache headers. An older cached response can still carry the old header.

## Residual risk / what this doesn't cover

Some hosts add response headers at the edge, after your application or middleware has run. A delete in application code or middleware can silently fail there, so the delete has to happen at the platform layer, and the result has to be checked on the live site. Removing the wildcard doesn't make private content safe to serve publicly. Anything that shouldn't be readable by others needs proper access control, and cross-origin rules are only one layer.

## References

- OWASP, HTML5 Security Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/HTML5_Security_Cheat_Sheet.html
