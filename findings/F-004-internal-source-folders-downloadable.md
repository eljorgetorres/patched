---
id: F-004
title: Internal source folders were downloadable because the host served the whole project
severity: High
category: source-exposure
stack: A static site host
fixed_on: 2026-11-20
verified_on: 2026-12-16
sources: OWASP Web Security Testing Guide
---

# F-004: Internal source folders were downloadable because the host served the whole project

**Severity:** High · **Category:** source-exposure · **Stack:** A static site host
**Fixed:** 2026-11-20 · **Verified:** 2026-12-16, by requesting the internal paths again on the live site with read-only requests and confirming each one returns 404

## What happened

A site I help with is mostly static files, with a small server function for its contact form. The server function shared helper code that lived in a folder next to the public pages, and the tests lived in another folder.

When the site was deployed, the host served the whole project folder as static files. Files that no page ever linked to, including the server helper code and the test files, could be downloaded by anyone who asked for their path. Other project files, such as the package files and notes written in markdown, were already not served, but the code folders were.

## Why it matters

Server-side code shows how the site works behind the scenes: how input is checked, what protections exist and how they behave, and which services the server talks to. Tests can reveal the same details, plus cases the code handles in special ways. None of that was meant to be public. Even when the files hold no secrets, they give someone a map of the server logic and make it easier to look for weak spots.

## Root cause

I thought of the project as "the public site plus some files". The host thought of it as "a folder of files to serve". Anything in that folder that wasn't excluded was public, whether or not a page linked to it. I had only checked the paths the site itself used, not the paths that existed on disk.

## The fix

- I added rules on the host that return 404 for the internal code and test folders and for the other project files that shouldn't be public.
- I checked that the contact form's server function still works, because it depends on the helper code at runtime. The fix only stops those files from being served to visitors. It doesn't remove them from the deployment.
- I didn't exclude the helper folder from the deployment itself. The server function needs it, and removing it would break the form.

## Check your own project

1. List the folders and files in your project that aren't meant for visitors: server helpers, tests, build scripts, package files, config, and notes.
2. With read-only requests, ask your live site for each of those paths, with and without a trailing slash. Anything other than 404 (or a redirect that ends in 404) deserves a look.
3. Check that a 404 response is really a not-found page, not the file itself under a different status.
4. Look for source maps of your client code too, and confirm they aren't served.
5. After adding a block, confirm the pages and server functions that depend on those files still work.

## Residual risk / what this doesn't cover

Blocking paths only hides the files. If a secret was ever in a file that was downloadable, treat it as exposed and rotate it. A block list covers the paths you thought of, so keep server-only code out of folders the host serves by default where your setup allows it. One source map for a framework polyfill is still downloadable on a site I help with. It contains only framework code, no app source and no secrets, and is tracked separately.

## References

- OWASP, Web Security Testing Guide, Testing for Exposed Files and Directories: https://owasp.org/www-project-web-security-testing-guide/
