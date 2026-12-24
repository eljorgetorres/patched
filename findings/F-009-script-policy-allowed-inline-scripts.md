---
id: F-009
title: The script policy allowed inline scripts, so it gave little protection against injected scripts
severity: Medium
category: content-security-policy
stack: Next.js, Vercel
fixed_on: 2026-12-19
verified_on: 2026-12-23
sources: MDN Content-Security-Policy script-src; W3C Content Security Policy Level 3
---

# F-009: The script policy allowed inline scripts, so it gave little protection against injected scripts

**Severity:** Medium · **Category:** content-security-policy · **Stack:** Next.js, Vercel
**Fixed:** 2026-12-19 · **Verified:** 2026-12-23, by reading the `Content-Security-Policy` header on the live sites with read-only requests, checking that the nonce changed between requests, and checking that every `<script>` tag in the served HTML carried the response nonce

## What happened

Sites I help with sent a Content Security Policy, which tells the browser which scripts it may run. On two of them, the `script-src` directive allowed inline scripts with `'unsafe-inline'`, and on one it also allowed `'unsafe-eval'`. The policy was set once, in the site's static configuration, so it was the same on every response.

## Why it matters

A content security policy is a second line of defense against cross-site scripting. If a bug ever lets someone get their own script into a page, the policy is what stops the browser from running it. `'unsafe-inline'` switches that protection off for inline scripts, which is exactly where injected scripts usually land. `'unsafe-eval'` lets strings be run as code. With both allowed, the policy mostly recorded what the site loaded, instead of limiting it.

## Root cause

The framework adds its own inline scripts to each page, for loading and hydration. The simplest policy that doesn't break those scripts is one that allows all inline scripts, and that was the setting the sites started with. A static policy also can't carry a value that changes on every request, which is what a stricter policy needs.

## The fix

- I moved the policy out of the static configuration and into the request proxy, which runs on every request.
- On each request, the proxy creates a fresh random nonce and puts it in `script-src` as `'nonce-...'`, together with `'strict-dynamic'`. Inline scripts run only if they carry that nonce, and scripts loaded by a trusted script are allowed too.
- The proxy passes the policy to the framework on the request headers, so the framework puts the same nonce on the scripts it adds. The layouts and structured-data scripts read the nonce and set it on their inline scripts.
- The proxy overwrites any nonce header a client sends, so a visitor can't choose the nonce.
- `'unsafe-inline'` and `'unsafe-eval'` are gone from `script-src` in production. `'unsafe-eval'` is added back only in development, where the framework's tooling needs it. `'wasm-unsafe-eval'` stays where a feature needs WebAssembly; it allows compiling WebAssembly only, not running JavaScript from strings.
- Pages that carry a nonce are rendered for each request and sent with `no-store`, so a cached page can never be served with a nonce that no longer matches its policy.
- The old static policy was removed, so each response carries exactly one policy.
- One static site kept a hash-based policy instead, which lists the hashes of its own inline scripts. That also avoids `'unsafe-inline'` for scripts, and it suits a site whose scripts don't change between requests.

## Check your own project

1. With a read-only request, read the `Content-Security-Policy` header on your homepage, a few other pages, and a missing page. Look for `'unsafe-inline'` or `'unsafe-eval'` in `script-src`.
2. If you use nonces, request the same page twice and confirm the nonce changes.
3. View the served HTML and confirm every `<script>` tag carries the nonce from that response's header.
4. Confirm each response has exactly one policy header. A second policy from static configuration can quietly loosen the first.
5. Check the cache headers on pages that carry a nonce. They should not be served from a shared cache.
6. Open the pages in a browser and look for content security policy violations in the console.

## Residual risk / what this doesn't cover

`style-src` still allows `'unsafe-inline'` on these sites, because inline styles are widely used and injected styles are a smaller risk than injected scripts. A nonce policy depends on every page being rendered per request, which costs some caching. `'strict-dynamic'` trusts scripts loaded by an already trusted script, so a trusted script that loads code from an attacker-controlled address would still be a problem. A content security policy limits the damage of an injection bug. It doesn't fix the bug.

## References

- MDN, CSP `script-src`: https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/script-src
- W3C, Content Security Policy Level 3: https://www.w3.org/TR/CSP3/
