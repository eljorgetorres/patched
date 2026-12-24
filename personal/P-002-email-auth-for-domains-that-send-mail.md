---
id: P-002
title: Set up email authentication on domains that send mail
category: email-and-dns
area: personal
---

# P-002: Set up email authentication on domains that send mail

**Category:** email-and-dns

## The risk

If a domain sends mail but has no DMARC record, or its SPF doesn't list every service that sends for it, two things go wrong: others can forge mail from the domain, or real mail can fail checks and land in spam.

## What I did

1. Listed every service that sends mail as the domain: the mailbox provider, forwarding, and any site or form that sends mail.
2. Made sure there was exactly one SPF record, and that it included the mailbox provider that sends for the domain, for example:

   ```
   v=spf1 include:_spf.mailbox-provider.example -all
   ```

   (The include above is a placeholder, not a real provider.)
3. Confirmed DKIM was turned on at each service that sends as the domain, and that each one's DKIM record was published in DNS.
4. Published DMARC at monitoring only (`p=none`), as a starting point that doesn't affect delivery:

   ```
   v=DMARC1; p=none
   ```

5. Made a deliberate choice about a reporting address (`rua`). Reports show who is sending as the domain, which helps before tightening the policy. Because the address is public, use a dedicated one, never a personal address.

## How to verify

```sh
dig +short TXT example.com
dig +short TXT _dmarc.example.com
```

```sh
dig +short TXT <selector>._domainkey.example.com
```

Use the selector your sending service gives you. You should see a DKIM record with a public key.

Check that there is one SPF record, that it lists each sender, and that the DMARC record is published. Send a test message to an account you control and look at the authentication results in the message headers.

## Tightening later (general guidance)

In general, `p=none` only monitors. Once every legitimate sender passes SPF or DKIM checks that align with the From domain, a domain can move DMARC to `p=quarantine` and then `p=reject`, so forged mail is actually stopped.

## Common mistakes

- Jumping straight to `p=reject` before checking that every real sender passes.
- Adding a second SPF record instead of editing the existing one.
- Forgetting a sender, such as a website form or a forwarding service.
- Turning on DKIM at the provider but never publishing the DKIM record in DNS.
- Going past the SPF lookup limit by stacking too many includes.
