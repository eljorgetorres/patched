---
id: F-007
title: The platform's default address kept serving the site beside the real domain
severity: Medium
category: host-canonicalization
stack: A static site host
fixed_on: 2026-12-16
verified_on: 2026-12-16
sources: OWASP Web Security Testing Guide
---

# F-007: The platform's default address kept serving the site beside the real domain

**Severity:** Medium · **Category:** host-canonicalization · **Stack:** A static site host
**Fixed:** 2026-12-16 · **Verified:** 2026-12-16, by requesting the default platform address and the real domain with read-only requests and checking the status and redirect target

## What happened

Sites I help with are served on a static site host under their own domains. The host also gives every project a default address of its own, and that address kept serving the full production site with a normal 200 response. On one site, the contact form's server function answered there too.

Earlier, one site's metadata had a related problem: its share tags, robots file, and sitemap pointed at the wrong host, a domain the project doesn't serve. That was fixed before this entry.

## Why it matters

A second public address for the same site is easy to forget. It can be left out of checks, monitoring, and header reviews, yet it serves the same pages and the same server functions. It also splits traffic and search signals between two addresses, and links or previews can point people at the platform address instead of the real domain.

## Root cause

Connecting a custom domain doesn't turn off the platform's default address. Nothing redirected it, so it behaved like a second copy of production. The earlier metadata mistake came from the same gap: nobody had written down which host is the one real address and checked every place that names a host.

## The fix

- I added permanent redirects that match only the exact default platform address of each production project and send visitors to the real www domain, keeping the path and query string.
- The match is on the exact host, not a wildcard, so preview deployments on their own addresses keep working.
- The bare root path needed its own rule on some sites, because a catch-all path rule didn't match it.
- The metadata, robots file, and sitemap name the real www domain.

## Check your own project

1. Find your project's default platform address in your hosting dashboard.
2. With read-only requests, open its root and a few other paths, including one with a query string. Each should redirect to your real domain, keeping the path and query.
3. Confirm your real domain still returns 200 and isn't caught by the redirect.
4. Confirm preview deployments still load.
5. Check that canonical tags, share tags, the robots file, and the sitemap all name the same real host.

## Residual risk / what this doesn't cover

A redirect doesn't remove anything that was already indexed or linked under the platform address; it just sends visitors on. Other hosts attached to the project, such as extra custom domains, need their own decision about whether to redirect. Server functions should still enforce their own protections no matter which host a request arrives on.

## References

- OWASP, Web Security Testing Guide: https://owasp.org/www-project-web-security-testing-guide/
