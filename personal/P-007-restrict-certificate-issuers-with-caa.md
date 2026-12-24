---
id: P-007
title: Limit which certificate authorities can issue certificates for your domains
category: email-and-dns
area: personal
---

# P-007: Limit which certificate authorities can issue certificates for your domains

**Category:** email-and-dns

## The risk

Any public certificate authority can issue a certificate for a domain unless the domain says otherwise. If one authority is tricked or makes a mistake, someone could get a certificate for your domain and impersonate your site over HTTPS.

## What I did

- Listed which certificate authorities actually issue the certificates for my sites, through the hosting platform.
- Published CAA records on each domain that allow only those authorities to issue certificates, for the domain and for wildcard certificates:

  ```
  example.com.  CAA  0 issue "ca-one.example"
  example.com.  CAA  0 issuewild "ca-one.example"
  ```

  (The authority names above are placeholders.)
- Made sure the list covered every authority the platform might use, including for renewals, so renewals wouldn't be blocked.
- Checked that every site still served a valid certificate afterwards.

## How to verify

```sh
dig +short CAA example.com
```

You should see only the authorities you meant to allow. Then open each site and confirm the certificate is valid and renews normally.

## Common mistakes

- Allowing only the authority you saw on today's certificate, when the platform can switch to another one at renewal.
- Forgetting `issuewild`, which controls wildcard certificates separately.
- Adding CAA records and never checking the site after the next renewal.
- Assuming CAA stops someone who already controls your DNS or hosting. It doesn't.
