---
id: F-005
title: "Small default leaks: a framework banner header and a missing .env ignore rule"
severity: Low
category: defaults-and-hygiene
stack: A static site host, a web framework
fixed_on: 2026-11-20
verified_on: 2026-12-16
sources: OWASP HTTP Headers Cheat Sheet; git documentation
---

# F-005: Small default leaks: a framework banner header and a missing .env ignore rule

**Severity:** Low · **Category:** defaults-and-hygiene · **Stack:** A static site host, a web framework
**Fixed:** 2026-11-20 · **Verified:** 2026-12-16, by checking response headers on the live sites with read-only requests and reading each repository's ignore rules on its default branch

## What happened

Two small defaults on sites I help with gave away more than they needed to.

1. **A framework banner header.** Responses from sites built with a web framework included a header that named the framework. It came from the framework's default settings, and nobody had turned it off.
2. **A missing ignore rule for environment files.** In one repository, the ignore file listed only the dependencies folder. In another, it ignored some environment file variants but not the plain `.env` file. No environment file had been committed, but nothing stopped one from being added by accident.

## Why it matters

Neither issue leaks data by itself. Together they make an attacker's job a little easier and leave room for a future mistake.

- A header that names the framework tells anyone looking which technology the site runs on, and points them at known issues for that technology and version.
- Environment files are where local secrets often sit. If the ignore rules don't cover them, a routine commit can add one to the repository, and it stays in the history even if it's deleted later.

## Root cause

Both came from defaults and from partial setup. The framework sends the banner unless you turn it off. The ignore files were started from a template or written quickly, and nobody checked that every environment file name was covered.

## The fix

- I turned off the framework banner header in the framework's configuration, so responses no longer name the framework.
- I added ignore rules for `.env` and its variants, with an exception for example files that hold only placeholders.

## Check your own project

1. Request your site's homepage and a few static files with a read-only request, and look at the response headers. Look for any header that names a framework, server, or version.
2. Open your repository's ignore file and check that it covers `.env` and common variants, not just some of them.
3. List the files tracked in your repository and confirm no environment file is among them, apart from example files with placeholders.
4. If an environment file was ever committed, assume its values are exposed and rotate them, even if it was removed later.

## Residual risk / what this doesn't cover

Removing a banner header doesn't hide the framework from someone who studies the site's markup and scripts. It's a small reduction in easy fingerprinting, not a defense. Ignore rules only help for files that aren't tracked yet. They don't remove a file that is already committed, and they don't protect secrets stored outside the repository.

## References

- OWASP, HTTP Headers Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html
- OWASP, Secrets Management Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html
