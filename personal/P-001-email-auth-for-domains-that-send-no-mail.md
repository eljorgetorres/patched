---
id: P-001
title: Lock down email authentication on domains that never send mail
category: email-and-dns
area: personal
---

# P-001: Lock down email authentication on domains that never send mail

**Category:** email-and-dns

## The risk

A domain that doesn't send mail can still be used to send mail. If it has no SPF or DMARC record, a receiver has no published rule saying "this domain sends nothing", and someone can forge mail that looks like it came from you.

## What I did

- Published an SPF record that authorizes no senders of its own. On a domain that sends and forwards nothing, that is:

  ```
  v=spf1 -all
  ```

  On a domain that only forwards incoming mail through the DNS host's forwarding service, I kept that service's include and did not add any other sender:

  ```
  v=spf1 include:_spf.forwarding.example ~all
  ```

  (The include above is a placeholder, not a real provider.)

- Published a DMARC record that tells receivers to reject mail that fails:

  ```
  v=DMARC1; p=reject
  ```

- Made a deliberate choice about a reporting address (`rua`). DMARC records are public DNS, so any address in them can be seen by anyone. Use a dedicated address, never a personal one, if you add it.
- Checked that nothing really sends as the domain first, including forwarding, forms, and newsletters.

## How to verify

Look up the records with public DNS:

```sh
dig +short TXT example.com
dig +short TXT _dmarc.example.com
```

You should see exactly one SPF record that lists no sender except, at most, a forwarding service, and a DMARC record with `p=reject`. The DMARC policy is what tells receivers to reject forged mail.

## Common mistakes

- Publishing two SPF records. Receivers treat that as an error. Keep exactly one.
- Locking down a domain that quietly sends mail, such as through forwarding or a contact form. Confirm first.
- Adding a personal address as `rua`, which publishes it to anyone who looks up your DNS.
- Forgetting subdomains. A subdomain can be forged too if nothing covers it.
- Replacing a forwarding service's SPF include with `-all` without checking whether forwarded mail depends on it.
