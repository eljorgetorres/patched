# Publishing rules

These are the rules for anything that goes into this repo: findings, personal lessons, skills, templates, and edits to existing files. They apply to the maintainer and to anyone who opens a pull request.

The short version: publish only what is already fixed, describe the kind of mistake and not the target, and strip every identifier before it is committed.

## 1. Eligibility gate

An entry can be published only when all of these are true:

- **Fixed.** The problem is fixed in production, or the personal-security change is actually in place.
- **Re-verified.** The fix was checked again on the live system after it shipped, in a read-only way.
- **Nothing open.** No related issue is still open. If a related issue is open, leave the whole topic out until it is closed.
- **Yours to share.** The system belongs to you or you have permission to write about it. Side projects only. Nothing about an employer or a job.

If any of these is not true, keep the draft outside this repo.

## 2. Never publish

Leave all of these out, including in code blocks, file names, commit messages, and image metadata:

- Exploit steps, payloads, or reproduction steps that could be replayed against a live system.
- Secrets, environment variable values, API keys, tokens, passwords, recovery codes, or private keys.
- Email addresses, phone numbers, and names of people.
- Domains, URLs of your sites or deployments, IP addresses, and hostnames.
- Admin, dashboard, or other internal paths and route names.
- Project, repository, database, or business names. Database project references and account IDs.
- Employer or work details of any kind.
- Financial or personal data.
- Screenshots, logs, or exports that show any of the above.
- Exact dates tied to a personal event, when they could help link an entry to a person.

Generic technology names used in app and project write-ups (for example a hosting platform or a database service) are fine, because they describe the kind of setup. Personal lessons are held to a stricter rule, below.

## 3. Extra rule for the personal section

Entries in `personal/` describe personal-security habits. They must not reveal which services, devices, or providers the author uses. Do not name:

- vendors, products, or apps
- devices or hardware models
- mobile carriers
- domain registrars or DNS hosts
- email providers
- password managers
- code hosts

Use generic terms instead:

| Instead of a name | Write |
|---|---|
| a specific registrar | domain registrar |
| a specific hardware key | hardware security key |
| a specific password manager | password manager |
| a specific carrier | mobile carrier |
| a specific email provider | email provider |
| a specific DNS host | DNS host |
| a specific code host | code host |

Open standards and record types (SPF, DKIM, DMARC, DNSSEC, passkeys) are fine to name, because they are not products.

## 4. Pre-publish checklist

Run this before every commit that adds or changes content:

- [ ] **Eligibility.** Fixed, re-verified live, nothing related still open.
- [ ] **Redaction scan.** Follow the steps in [templates/REDACTION-GUIDE.md](templates/REDACTION-GUIDE.md), then run the scrub check:

  ```sh
  scripts/scrub-check.sh
  scripts/scrub-check.sh --denylist /path/to/private-denylist.txt
  ```

  The private denylist holds real identifiers and stays outside this repo. Never commit it.
- [ ] **Read it as a stranger.** Read the entry once more looking for hints: a count of domains, a city, a family member, a business, a date, a product quirk that points to one vendor.
- [ ] **Live re-check.** Confirm the fix or change is still in place. Read-only. Do not load-test or attack anything.
- [ ] **Author identity.** Check the author and committer on the new commit (see section 5).
- [ ] **Maintainer approval.** Nothing is merged or pushed without the maintainer's approval.

## 5. Commit author rule

Commits are always authored as:

```
Jorge Torres <112740527+eljorgetorres@users.noreply.github.com>
```

Never use a generic no-reply address such as `noreply@users.noreply.github.com`, and never use a tool's default identity.

Why: a code host matches a commit's email address to an account. A generic no-reply address is not unique, so the host can match it to a random account and show that stranger as the author. That puts someone else's name on your work and puts your work on someone else's profile. Use the no-reply address that includes your own account ID, which the host gives you in its email settings. Check both the author and the committer after committing:

```sh
git log -1 --format='%an <%ae> | %cn <%ce>'
```

To commit with the right identity without changing global settings:

```sh
git -c user.name="Jorge Torres" -c user.email="112740527+eljorgetorres@users.noreply.github.com" commit
```

## 6. If something slipped through

If an identifier or secret was published:

1. If it is a secret, rotate it first. Deleting it from the repo does not make it secret again.
2. Tell the maintainer. Do not quietly rewrite history on your own.
3. The maintainer decides how to remove it, including from git history if needed.
