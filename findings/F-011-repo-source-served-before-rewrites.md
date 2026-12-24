---
id: F-011
title: A private app's source files were downloadable because the host served files before applying rewrites
severity: High
category: source-exposure
stack: Vercel, a Python web framework
fixed_on: 2026-12-18
verified_on: 2026-12-23
sources: Vercel project configuration docs; OWASP Web Security Testing Guide
---

# F-011: A private app's source files were downloadable because the host served files before applying rewrites

**Severity:** High · **Category:** source-exposure · **Stack:** Vercel, a Python web framework
**Fixed:** 2026-12-18 · **Verified:** 2026-12-23, by requesting the app's source, template, and configuration paths on the live site with read-only requests and confirming each returns 404, while the app's own static files and pages still load

## What happened

A private web app I help with runs on a serverless host. Its configuration sent every request to the app with a catch-all rewrite, so I expected the app to decide what each visitor could see.

That wasn't what happened. The host checks whether a requested path matches a file in the deployment first, and only then applies rewrites. The deployment included the app's source code, templates, and configuration files, so requests for those paths were answered with the files themselves. The repository is private, but dozens of its files could be downloaded from the live site by anyone who asked for their path. Test folders and docs had been left out of the deployment, but the source code had not.

## Why it matters

Server-side source shows how sign-in, sessions, and permission checks work, which services the app talks to, and how secrets are loaded. Templates and configuration can show internal routes and settings. Even without secret values, this is a map of a private app, and it makes targeted attacks easier.

## Root cause

Two assumptions were wrong. The first was that a catch-all rewrite handles every request. On this host, static files that exist in the deployment win over rewrites. The second was that a private repository means private files. The deployment is a separate copy, and the host serves whatever is in it unless told not to.

## The fix

- I replaced the catch-all rewrite with a catch-all route in the host's older `routes` format. Unlike rewrites, these routes are applied before the filesystem check, so every request reaches the app.
- The app serves its own static files, such as stylesheets, from its static folder, and returns 404 for every path that isn't one of its routes.
- The platform's default address for the project now redirects to the app's real domain.
- Tests check the routing configuration and confirm the app returns 404 for repository paths and 200 for its static files.
- After deploying, I requested the repository paths on the live site. Hosting behavior like this can only be confirmed on a real deployment.

## Check your own project

1. List the files in your deployment that aren't meant for visitors: source code, templates, configuration, dependency lists, and workflow files.
2. With read-only requests, ask the live site for each of those paths. Anything other than 404 deserves a look.
3. If you rely on a catch-all rewrite to send requests to your app, test whether a path that matches a real file is served directly instead.
4. Check the same paths on the platform's default address and on preview deployments.
5. After a fix, confirm the app's own static files and pages still load.

## Residual risk / what this doesn't cover

If a secret was ever in a file that could be downloaded, treat it as exposed and rotate it. Leaving files out of the deployment with an ignore file is another option, but only for files the app doesn't need at runtime. Routing every request through the app means the app must keep returning 404 for unknown paths, so keep a test for that.

## References

- Vercel, Project configuration: https://vercel.com/docs/project-configuration
- OWASP, Web Security Testing Guide, Testing for Exposed Files and Directories: https://owasp.org/www-project-web-security-testing-guide/
