# patched

Notes on security problems I found and fixed on small side-project sites, plus lessons from tightening my own personal security.

I build and help with small sites on Vercel, Supabase, and Next.js. Now and then I check them for leaks and bad defaults. When something gets fixed and I've confirmed the fix, I write it up here: what I found, why it mattered, what I changed, and how you can check your own project.

I only write up things that are already fixed. I describe the kind of mistake, not the target, so there are no site names, no values, and nothing you could replay against someone else's site. Personal lessons go a step further and name no vendors or products at all.

## Map

| Path | What's there |
|---|---|
| [findings/](findings/) | App and project findings, numbered `F-NNN` |
| [personal/](personal/) | Personal-security lessons, numbered `P-NNN` |
| [skills/](skills/) | Small read-only skills for AI coding agents |
| [templates/](templates/README.md) | Reusable templates for findings, personal lessons, and skills |
| [templates/REDACTION-GUIDE.md](templates/REDACTION-GUIDE.md) | Step-by-step guide for stripping identifiers before publishing, for people and agents |
| [PUBLISHING-RULES.md](PUBLISHING-RULES.md) | What may be posted here, and the pre-publish checklist |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to add an entry, and how outside contributions work |
| [scripts/scrub-check.sh](scripts/scrub-check.sh) | Scans files for identifiers before publishing |

## Findings

| ID | Title | Severity | Category |
|---|---|---|---|
| [F-001](findings/F-001-privileged-keys-on-preview.md) | Privileged keys were also available to preview deployments | Medium | secrets-scoping |
| [F-002](findings/F-002-public-bucket-listing-and-limits.md) | A public storage bucket could be listed, and table security didn't cover it | Medium | storage-access |
| [F-003](findings/F-003-in-memory-rate-limit-on-serverless.md) | A rate limit kept in memory didn't limit anything on serverless | Medium | rate-limiting |
| [F-004](findings/F-004-internal-source-folders-downloadable.md) | Internal source folders were downloadable because the host served the whole project | High | source-exposure |
| [F-005](findings/F-005-small-default-leaks.md) | Small default leaks: a framework banner header and a missing .env ignore rule | Low | defaults-and-hygiene |
| [F-006](findings/F-006-auth-callback-revealed-private-sign-in.md) | An auth callback revealed the private sign-in page to strangers | Medium | information-disclosure |
| [F-007](findings/F-007-platform-default-address-served-site.md) | The platform's default address kept serving the site beside the real domain | Medium | host-canonicalization |
| [F-008](findings/F-008-wildcard-cors-on-static-files.md) | Static pages were shared across origins, and local addresses were allowed in production | Low | cross-origin-policy |
| [F-009](findings/F-009-script-policy-allowed-inline-scripts.md) | The script policy allowed inline scripts, so it gave little protection against injected scripts | Medium | content-security-policy |
| [F-010](findings/F-010-hsts-did-not-cover-subdomains.md) | HTTPS enforcement didn't cover subdomains, and one site used a shorter lifetime | Low | transport-security |
| [F-011](findings/F-011-repo-source-served-before-rewrites.md) | A private app's source files were downloadable because the host served files before applying rewrites | High | source-exposure |
| [F-012](findings/F-012-other-public-write-routes-unlimited-probe-paths.md) | Other public write routes had no platform rate limit, and probe paths reached the app | Medium | rate-limiting |

Each write-up has the same parts: what happened, why it matters, root cause, the fix, how to check your own project, and references.

## Personal security

Short lessons from hardening my own accounts, domains, and repositories. Each one covers the risk, what I did, how to verify, and common mistakes. No vendors, products, or personal details.

| ID | Title | Category |
|---|---|---|
| [P-001](personal/P-001-email-auth-for-domains-that-send-no-mail.md) | Lock down email authentication on domains that never send mail | email-and-dns |
| [P-002](personal/P-002-email-auth-for-domains-that-send-mail.md) | Set up email authentication on domains that send mail | email-and-dns |
| [P-003](personal/P-003-turn-on-dnssec.md) | Turn on DNSSEC at the domain registrar | email-and-dns |
| [P-004](personal/P-004-passkey-for-registrar-login.md) | Protect the domain registrar login with a passkey | accounts |
| [P-005](personal/P-005-protect-default-branch-and-outside-contributions.md) | Protect the default branch and require approval for outside contributions | code-hosting |
| [P-006](personal/P-006-commit-author-identity.md) | Check who your commits are credited to | code-hosting |
| [P-007](personal/P-007-lock-phone-number-at-carrier.md) | Lock your phone number at the mobile carrier against SIM swaps | sim-swap |
| [P-008](personal/P-008-restrict-certificate-issuers-with-caa.md) | Limit which certificate authorities can issue certificates for your domains | email-and-dns |

## Skills

Small, read-only skills for AI coding agents. They run the same kind of check on a site you own. Copy or adapt them.

- [live-site-leak-probe](skills/live-site-leak-probe/SKILL.md): look at a live site for exposed files, keys, and weak headers
- [hosting-env-headers-audit](skills/hosting-env-headers-audit/SKILL.md): check environment scoping, preview protection, and headers
- [supabase-rls-storage-audit](skills/supabase-rls-storage-audit/SKILL.md): check row security, grants, and storage buckets
- [contact-form-hardening](skills/contact-form-hardening/SKILL.md): review a public form that sends mail
- [fix-verify-ship-loop](skills/fix-verify-ship-loop/SKILL.md): ship approved fixes and verify each one
- [safe-structured-logging](skills/safe-structured-logging/SKILL.md): add or review structured logs and health checks without leaking secrets or personal data

## Templates

The [templates](templates/README.md) are free to copy into your own repository: [finding](templates/finding.md), [personal lesson](templates/personal-lesson.md), and [skill](templates/skill-SKILL.md). Before publishing, follow the [redaction guide](templates/REDACTION-GUIDE.md), which walks through removing identifiers step by step.

## What this isn't

- Not a formal penetration test.
- Not a disclosure about any named product or site.
- Not exploit code or reproduction steps.
- Not permission to scan systems you don't own.

## License

MIT. See [LICENSE](LICENSE).
