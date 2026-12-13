---
id: P-003
title: Turn on DNSSEC at the domain registrar
category: email-and-dns
area: personal
---

# P-003: Turn on DNSSEC at the domain registrar

**Category:** email-and-dns

## The risk

Without DNSSEC, a resolver has no way to check that a DNS answer really came from your domain. Tampered or spoofed answers can send visitors, or mail, somewhere else.

## What I did

- Turned on DNSSEC in the domain registrar's settings for each domain, where the registrar also hosts the DNS.
- Let the registrar create and publish the signing keys and the matching record at the registry.

## How to verify

- The registrar shows DNSSEC as enabled.
- A public DNSSEC checker, or a validating resolver, reports the domain as secure. With `dig`, a validating answer shows the `ad` flag:

  ```sh
  dig +dnssec example.com
  ```

## Common mistakes

- Turning it on and never checking that it validates.
- Moving DNS to another host later without updating or removing DNSSEC first. A stale record at the registry can make the domain fail to resolve.
- Assuming DNSSEC protects the registrar account itself. It doesn't. Protect the login too.
