---
name: redact-before-publish
description: Step-by-step instructions for removing identifying details from a security write-up, lesson, or skill before it is published. Use before committing or sharing any security content publicly.
---

# Redaction guide: strip identifiers before publishing

For people and AI agents. Follow the steps in order. If any step fails, fix the draft and start that step again. When unsure whether something identifies someone, remove it.

## Step 0: Check the entry is eligible

- The problem is fixed, or the change is in place.
- The fix was re-checked after it shipped.
- No related issue is still open.
- You own the system or have permission to write about it.
- It is not about an employer or work.

If any answer is no, stop. Keep the draft private.

## Step 1: Remove these categories

Search the draft, including front matter, code blocks, file names, and the commit message, for:

| Category | Examples |
|---|---|
| Secrets | keys, tokens, passwords, recovery codes, environment values, connection strings |
| Contact details | email addresses, phone numbers |
| People | names, usernames, handles, initials that point to someone |
| Locations on the internet | domains, URLs of your sites or deployments, IP addresses, hostnames |
| Internal structure | admin or dashboard paths, internal route names, private bucket or table names |
| Projects and organizations | project, repo, database, or business names; project references; account or team IDs |
| Work | employer, team, clients, internal tools |
| Personal and financial data | addresses, account numbers, purchases, family details |
| Images and files | screenshots, logs, exports, and metadata that show any of the above |
| Vendors in personal content | names of registrars, carriers, email providers, password managers, hardware keys, apps |
| Time | exact dates tied to a personal event |
| Attack detail | exploit steps, payloads, or reproduction steps usable against a live system |

## Step 2: Replace with generic terms

| Remove | Replace with |
|---|---|
| A site or project name | "a site I help with", "a small project" |
| A domain or URL of yours | "the domain", "the site", or `example.com` |
| An email address | "the recipient address", "a report address" |
| A phone number | "the phone number" |
| A person's name | "the owner", "a family member", or leave it out |
| A secret value | the name of the kind of secret, for example "the database service key" |
| An admin path | "an internal route" |
| A registrar | "domain registrar" |
| A hardware key brand | "hardware security key" |
| A password manager brand | "password manager" |
| A carrier | "mobile carrier" |
| An email provider | "email provider" or "mailbox provider" |
| A code host | "code host" |

Keep generic technology names in app write-ups when they explain the setup, such as a framework or hosting platform. In personal lessons, avoid vendor and product names entirely. Open standards such as SPF, DMARC, DNSSEC, and passkeys are fine.

## Step 3: Run a scrub check

1. Search for generic patterns: email addresses, URLs, IP addresses, phone numbers, and key- or token-shaped strings.
2. Search for a private list of your own identifiers: your names, family names, domains, project names, account IDs, and the vendors you use. Keep that list outside the repository and never commit it.
3. If this repository's `scripts/scrub-check.sh` is available:

   ```sh
   scripts/scrub-check.sh
   scripts/scrub-check.sh --denylist /path/outside/the/repo/private-denylist.txt
   ```

4. Review every match by hand. A public documentation link can be fine. A link to your own site is not.

## Step 4: Read it as a stranger

Read the entry once as someone trying to work out who wrote it. Look for hints that slip past a text search: how many domains or accounts you have, a city, a business type, a family project, a product-specific quirk, a screenshot, or a date.

## Step 5: Re-check live

Confirm the fix or change is still in place, using read-only checks. Do not load-test, attack, or submit forms on a live system.

## Step 6: Check author identity

After committing, check the author and committer:

```sh
git log -1 --format='%an <%ae> | %cn <%ce>'
```

Both should be the repository owner's own identity, ideally the no-reply address that includes their account ID. Never use a generic no-reply address or a tool's default identity, because the host can match it to a random account.

## Step 7: Get approval

Do not push or merge until the repository owner has reviewed and approved the change.
