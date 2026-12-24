---
id: F-010
title: HTTPS enforcement didn't cover subdomains, and one site used a shorter lifetime
severity: Low
category: transport-security
stack: Next.js, a static site host, Vercel
fixed_on: 2026-12-19
verified_on: 2026-12-23
sources: MDN Strict-Transport-Security; RFC 6797
---

# F-010: HTTPS enforcement didn't cover subdomains, and one site used a shorter lifetime

**Severity:** Low · **Category:** transport-security · **Stack:** Next.js, a static site host, Vercel
**Fixed:** 2026-12-19 · **Verified:** 2026-12-23, by reading the `Strict-Transport-Security` header on the live sites, including static files, with read-only requests

## What happened

Sites I help with sent the `Strict-Transport-Security` header, which tells browsers to use HTTPS for the site from then on. None of them included `includeSubDomains`, so the instruction covered only the exact host that sent it. One site also used a lifetime of one year, while the others used two.

## Why it matters

Without this header, a browser's first visit can start on plain HTTP, where the connection can be read or changed before it is redirected to HTTPS. The header closes that gap for later visits. Without `includeSubDomains`, a subdomain that is added later, or one a visitor types by hand, doesn't get the same protection. A short lifetime means the protection lapses sooner if the visitor doesn't come back.

## Root cause

The header came from defaults and from settings copied between projects. Nobody had decided on one policy for lifetime and subdomain coverage and checked every host against it.

## The fix

- I set `Strict-Transport-Security: max-age=63072000; includeSubDomains` on each site, a two-year lifetime that also covers subdomains.
- On the framework sites, the header is set where it reaches every response, including static files.
- On the static site, the header is set in the hosting configuration, with a test that checks the exact value.
- I left out `preload` on purpose. Preloading asks browsers to require HTTPS before the first visit, and getting off the preload list takes time, so it should only be added once every subdomain is known to work over HTTPS.
- Before adding `includeSubDomains`, I checked that each subdomain in use already redirects plain HTTP to HTTPS.

## Check your own project

1. With a read-only request, read the `Strict-Transport-Security` header on your main host, on a static file, and on a missing page.
2. Confirm the lifetime is long (a year or more) and that `includeSubDomains` is present if you want subdomains covered.
3. Confirm each response has exactly one such header.
4. List your subdomains and confirm each one works over HTTPS before relying on `includeSubDomains`.
5. Check plain HTTP: it should redirect to HTTPS.

## Residual risk / what this doesn't cover

The header only protects visits after the first one, unless the domain is preloaded. `includeSubDomains` makes browsers refuse plain HTTP on every subdomain, so a future subdomain that only works over HTTP would break. Some platform redirect responses can carry a different header value from the site's own responses, so check each host you serve. This header doesn't replace valid certificates or redirects from HTTP to HTTPS.

## References

- MDN, `Strict-Transport-Security`: https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Strict-Transport-Security
- RFC 6797, HTTP Strict Transport Security: https://www.rfc-editor.org/rfc/rfc6797
