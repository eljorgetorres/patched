---
id: P-004
title: Protect the domain registrar login with a passkey
category: accounts
area: personal
---

# P-004: Protect the domain registrar login with a passkey

**Category:** accounts

## The risk

Whoever controls the registrar account controls the domains: DNS, email routing, and transfers to another registrar. A password alone, or a second factor sent by text, can be phished or taken over.

## What I did

- Added a passkey stored in the password manager to the registrar account.
- Made the passkey the way I sign in, instead of relying on a password and a code.

## How to verify

- The account's security settings list the passkey.
- Signing out and back in works with the passkey.
- A recovery path still exists and is stored safely, so losing the passkey doesn't lock you out.

## Common mistakes

- Adding a passkey but leaving weaker sign-in or recovery options, such as text-message codes, turned on.
- Keeping the passkey on only one device with no backup.
- Not checking that account recovery can't bypass the passkey.
