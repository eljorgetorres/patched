---
id: F-006
title: An auth callback revealed the private sign-in page to strangers
severity: Medium
category: information-disclosure
stack: A web framework, a hosted auth service
fixed_on: 2026-12-16
verified_on: 2026-12-16
sources: OWASP Authentication Cheat Sheet
---

# F-006: An auth callback revealed the private sign-in page to strangers

**Severity:** Medium · **Category:** information-disclosure · **Stack:** A web framework, a hosted auth service
**Fixed:** 2026-12-16 · **Verified:** 2026-12-16, by sending read-only requests to the live callback with no code, an empty code, and a made-up code, and checking where each one redirected

## What happened

A site I help with has a private sign-in page for its owner. The page isn't linked anywhere public, and its address was kept out of the public pages and scripts.

The sign-in flow also had a callback route, the address the auth service sends the browser back to after a sign-in step. When someone opened that callback without the expected code, or with a made-up code, the route redirected them to the private sign-in page with an error flag. So anyone who guessed or found the callback address was handed the address of the private sign-in page.

The first fix covered only requests with no code. A follow-up closed the made-up-code case.

## Why it matters

A hidden sign-in page is only hidden while nothing points to it. Once its address is known, it becomes a target for password guessing, phishing lookalikes, and probing for weaknesses in the login. The page was still protected by real authentication, so this didn't give anyone access. It removed the small benefit of not being easy to find.

## Root cause

The callback was written for the owner's own failed sign-in: send them back to the sign-in page with an error. It treated every failed or incomplete request the same way, including requests from browsers that had never started a sign-in. The error path leaked a private address.

## The fix

- A request to the callback with no code now redirects to the public home page.
- A request with a code that fails to complete the sign-in redirects to the private sign-in page only if the browser shows signs of having started a sign-in. Otherwise it redirects to the public home page.
- Successful sign-ins behave as before, and the callback still never follows a redirect target supplied by the client.
- Tests cover the no-code, failed, and successful cases.

## Check your own project

1. List your auth routes: callbacks, logout, error pages, and anything that redirects after a failed sign-in.
2. With read-only requests, open each one as a stranger would: no parameters, empty parameters, and made-up values. Look at where each redirect goes.
3. Check that no redirect, error message, or response body names a private page or route.
4. Search your public HTML, scripts, robots file, and sitemap for private route names.
5. If the owner needs to land on the private sign-in page after a real failure, make sure only a browser that started the flow gets sent there.

## Residual risk / what this doesn't cover

The check for "this browser started a sign-in" relies on a cookie the browser sends, and a stranger can set a cookie with that name. That only affects discoverability, because the sign-in page still requires real credentials. Hiding a page is not access control. The private area still needs strong authentication, a second factor, rate limiting, and closed signups. Other places can leak private routes too, such as client scripts, source maps, sitemaps, and error pages.

## References

- OWASP, Authentication Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html
